import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../models/cart_item.dart';
import '../../models/order.dart';
import '../../models/shipping.dart';
import '../../services/backend_client.dart';
import '../../services/shipping_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../../widgets/pill_button.dart';
import '../payment/payment_flow.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.appState,
    this.shippingService,
  });

  final TrivaStoreState appState;
  final ShippingService? shippingService;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final ShippingService _shipping =
      widget.shippingService ?? ShippingService();

  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.appState.userName);
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();

  ShippingDestination? _destination;
  List<ShippingOption> _options = const [];
  ShippingOption? _selected;
  bool _loadingCost = false;
  String? _costError;
  bool _submitting = false;

  TrivaStoreState get _state => widget.appState;

  // Snapshot of the selection: createOrder() empties these cart items, and
  // this page must keep showing them while the payment runs on top.
  late final List<CartItem> _items = _state.selectedCartItems;
  late final int _subtotal = _state.selectedCartSubtotal;
  late final int _discount = _state.selectedCartVoucherDiscount;
  late final String? _voucherCode = _state.appliedVoucherCode;
  late final int _tax = _state.selectedCartTax;
  late final int _serviceFee = _state.selectedCartServiceFee;
  late final int _units = _state.selectedCartUnitCount;
  late final int _weightGram = _state.selectedCartWeightGram;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final picked = await showModalBottomSheet<ShippingDestination>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DestinationSearchSheet(service: _shipping),
    );
    if (picked == null) return;
    setState(() {
      _destination = picked;
      _selected = null;
      _options = const [];
    });
    _loadCosts();
  }

  Future<void> _loadCosts() async {
    final dest = _destination;
    if (dest == null) return;
    setState(() {
      _loadingCost = true;
      _costError = null;
    });
    try {
      final options = await _shipping.calculateCost(
        destinationId: dest.id,
        weightGram: _weightGram,
        itemValue: _subtotal,
      );
      if (!mounted) return;
      setState(() {
        _options = options;
        _selected = options.isNotEmpty ? options.first : null;
        if (options.isEmpty) {
          _costError = 'Tidak ada kurir yang melayani rute ini.';
        }
      });
    } on BackendException catch (e) {
      if (mounted) setState(() => _costError = e.message);
    } finally {
      if (mounted) setState(() => _loadingCost = false);
    }
  }

  int get _shippingCost => _selected?.cost ?? 0;

  int get _grandTotal =>
      _subtotal - _discount + _tax + _serviceFee + _shippingCost;

  Future<void> _submit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) return;
    if (_destination == null || _selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kecamatan tujuan dan kurir pengiriman dulu.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final order = _state.createOrder(
      address: ShippingAddress(
        recipient: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        street: _streetController.text.trim(),
        destination: _destination!,
      ),
      shipping: _selected!,
    );
    if (!mounted) return;
    await startMidtransPayment(context, _state, order);
    if (!mounted) return;
    // The order now lives in "Pesanan Saya"; drop this page from the stack.
    final route = ModalRoute.of(context);
    if (route != null && route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TopoPageHeader(
            title: 'Checkout',
            subtitle: '$_units unit • '
                '${(_weightGram / 1000).toStringAsFixed(1)} kg',
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                children: [
                  if (_shipping.isDemo) ...[
                    const DemoModeBanner(
                      text:
                          'Mode Demo: BACKEND_URL belum diatur, jadi ongkir RajaOngkir dan pembayaran Midtrans disimulasikan.',
                    ),
                    const SizedBox(height: 12),
                  ],
                  FadeSlideIn(
                    child: SectionCard(
                      icon: Icons.phone_iphone_rounded,
                      title: 'Produk (${items.length})',
                      child: Column(
                        children: [
                          for (final item in items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: IPhoneDeviceGraphic(
                                        bodyColor: item.selectedColor,
                                        isPro: item.product.isProModel,
                                        hasDynamicIsland:
                                            item.product.hasDynamicIsland,
                                        height: 44,
                                        showDualView: false,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.product.series} ${item.selectedStorage}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          '${item.selectedColorName} • ${item.product.grade} • x${item.quantity}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(item.lineTotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: SectionCard(
                      icon: Icons.location_on_rounded,
                      title: 'Alamat Pengiriman',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: softInputDecoration(
                              'Nama penerima',
                              icon: Icons.person_outline_rounded,
                            ),
                            validator: (v) => (v ?? '').trim().length < 3
                                ? 'Nama penerima wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: softInputDecoration(
                              'No. HP (08xxxxxxxxxx)',
                              icon: Icons.phone_outlined,
                            ),
                            validator: (v) {
                              final digits =
                                  (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                              return digits.length < 10
                                  ? 'Nomor HP tidak valid'
                                  : null;
                            },
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _streetController,
                            maxLines: 2,
                            minLines: 1,
                            decoration: softInputDecoration(
                              'Nama jalan, nomor rumah, RT/RW',
                              icon: Icons.home_outlined,
                            ),
                            validator: (v) => (v ?? '').trim().length < 8
                                ? 'Alamat lengkap wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          PressableScale(
                            onTap: _pickDestination,
                            scale: 0.98,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: _destination == null
                                    ? AppColors.inputFill.withValues(alpha: 0.7)
                                    : AppColors.primaryBlack,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.map_outlined,
                                    size: 20,
                                    color: _destination == null
                                        ? AppColors.textSecondary
                                        : Colors.white,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _destination?.label ??
                                          'Pilih kecamatan / kelurahan tujuan',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: _destination == null
                                            ? FontWeight.w500
                                            : FontWeight.w700,
                                        color: _destination == null
                                            ? AppColors.textSecondary
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: _destination == null
                                        ? AppColors.textSecondary
                                        : Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 160),
                    child: SectionCard(
                      icon: Icons.local_shipping_rounded,
                      title: 'Kurir Pengiriman',
                      action: const Text(
                        'RajaOngkir',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      child: _buildCourierSection(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
                    child: SectionCard(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Metode Pembayaran',
                      action: const Text(
                        'Midtrans',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      child: const Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _MethodChip(Icons.account_balance_rounded,
                              'Virtual Account'),
                          _MethodChip(Icons.qr_code_2_rounded, 'QRIS'),
                          _MethodChip(Icons.wallet_rounded, 'GoPay'),
                          _MethodChip(Icons.wallet_rounded, 'ShopeePay'),
                          _MethodChip(Icons.credit_card_rounded, 'Kartu Kredit'),
                          _MethodChip(Icons.storefront_rounded, 'Indomaret/Alfamart'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 320),
                    child: SectionCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'Ringkasan Pembayaran',
                      child: Column(
                        children: [
                          _SummaryRow('Subtotal Produk',
                              formatRupiah(_subtotal)),
                          if (_discount > 0)
                            _SummaryRow(
                              'Voucher ${_voucherCode ?? ''}',
                              '- ${formatRupiah(_discount)}',
                            ),
                          _SummaryRow(
                            'Ongkos Kirim',
                            _selected == null
                                ? '-'
                                : formatRupiah(_shippingCost),
                          ),
                          _SummaryRow('PPN 11%',
                              formatRupiah(_tax)),
                          _SummaryRow('Biaya Layanan',
                              formatRupiah(_serviceFee)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Bayar',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: _grandTotal.toDouble()),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Text(
                            formatRupiah(v.round()),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: PillButton(
                      label: 'Bayar Sekarang',
                      isLoading: _submitting,
                      onPressed: items.isEmpty ? null : _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourierSection() {
    if (_destination == null) {
      return const Text(
        'Pilih kecamatan tujuan untuk melihat tarif kurir.',
        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
      );
    }
    if (_loadingCost) {
      return Column(
        children: List.generate(
          3,
          (i) => Container(
            height: 56,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppColors.inputFill.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      );
    }
    if (_costError != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              _costError!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.logoutText,
              ),
            ),
          ),
          TextButton(onPressed: _loadCosts, child: const Text('Coba lagi')),
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < _options.length; i++)
          FadeSlideIn(
            delay: Duration(milliseconds: 60 * i),
            offset: const Offset(0.08, 0),
            child: _CourierTile(
              option: _options[i],
              selected: _selected?.key == _options[i].key,
              onTap: () => setState(() => _selected = _options[i]),
            ),
          ),
      ],
    );
  }
}

class _CourierTile extends StatelessWidget {
  const _CourierTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ShippingOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlack : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryBlack : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.14)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                option.courierCode.toUpperCase(),
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${option.service} • ${option.description}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Estimasi ${option.etd}',
                    style: TextStyle(
                      fontSize: 11,
                      color: selected ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatRupiah(option.cost),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textPrimary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Debounced RajaOngkir destination search.
class _DestinationSearchSheet extends StatefulWidget {
  const _DestinationSearchSheet({required this.service});

  final ShippingService service;

  @override
  State<_DestinationSearchSheet> createState() =>
      _DestinationSearchSheetState();
}

class _DestinationSearchSheetState extends State<_DestinationSearchSheet> {
  Timer? _debounce;
  List<ShippingDestination> _results = const [];
  bool _loading = false;
  String? _error;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(value));
  }

  Future<void> _search(String value) async {
    if (value.trim().length < 3) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await widget.service.searchDestinations(value);
      if (!mounted || value != _query) return;
      setState(() => _results = results);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.8;
    return Container(
      height: height,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cari Lokasi Tujuan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                TextField(
                  autofocus: true,
                  onChanged: _onChanged,
                  decoration: softInputDecoration(
                    'Ketik kecamatan / kelurahan / kode pos',
                    icon: Icons.search_rounded,
                  ),
                ),
              ],
            ),
          ),
          if (_loading)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primaryBlack,
              backgroundColor: Colors.transparent,
            ),
          Expanded(
            child: _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.logoutText),
                      ),
                    ),
                  )
                : _results.isEmpty
                    ? Center(
                        child: Text(
                          _query.trim().length < 3
                              ? 'Minimal 3 huruf untuk mencari.'
                              : (_loading ? '' : 'Lokasi tidak ditemukan.'),
                          style:
                              const TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 20),
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: AppColors.borderLight,
                        ),
                        itemBuilder: (_, i) {
                          final d = _results[i];
                          return ListTile(
                            leading: const Icon(
                              Icons.place_outlined,
                              color: AppColors.primaryBlack,
                            ),
                            title: Text(
                              d.label,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () => Navigator.pop(context, d),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
