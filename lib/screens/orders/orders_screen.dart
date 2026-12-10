import 'package:material_ui/material_ui.dart';
import '../../models/order.dart';
import '../../services/backend_client.dart';
import '../../services/payment_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../../widgets/pill_button.dart';
import '../payment/payment_flow.dart';
import '../tracking/tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.appState});

  final TrivaStoreState appState;

  Future<void> _refreshStatus(BuildContext context, StoreOrder order) async {
    final messenger = ScaffoldMessenger.of(context);
    final service = PaymentService();
    if (service.isDemo) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Mode Demo: status tidak berubah.')),
      );
      return;
    }
    try {
      final result = await service.checkStatus(order.id);
      appState.updateOrderPayment(
        order.id,
        result.status,
        paymentType: result.paymentType,
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Status diperbarui: ${_paymentLabel(order)}')),
      );
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  static String _paymentLabel(StoreOrder o) => switch (o.paymentStatus) {
        PaymentStatus.paid => 'Lunas',
        PaymentStatus.pending => 'Menunggu pembayaran',
        PaymentStatus.failed => 'Gagal',
        PaymentStatus.expired => 'Kedaluwarsa',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final orders = appState.orders;
          return Column(
            children: [
              TopoPageHeader(
                title: 'Pesanan Saya',
                subtitle: '${orders.length} pesanan',
                trailing: IconButton(
                  tooltip: 'Lacak Paket',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TrackingScreen(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.local_shipping_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? const _EmptyOrders()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemCount: orders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => FadeSlideIn(
                          delay: Duration(milliseconds: 70 * i.clamp(0, 6)),
                          child: _OrderCard(
                            order: orders[i],
                            onPay: () => startMidtransPayment(
                              context,
                              appState,
                              orders[i],
                            ),
                            onRefresh: () =>
                                _refreshStatus(context, orders[i]),
                            onTrack: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TrackingScreen(
                                  initialAwb: orders[i].awb,
                                  initialCourier:
                                      orders[i].shipping.courierCode,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onPay,
    required this.onRefresh,
    required this.onTrack,
  });

  final StoreOrder order;
  final VoidCallback onPay;
  final VoidCallback onRefresh;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final first = order.items.first;
    final d = order.createdAt;
    final date =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    final awaiting = order.stage == OrderStage.awaitingPayment;
    final canTrack = order.stage == OrderStage.shipped ||
        order.stage == OrderStage.delivered ||
        order.stage == OrderStage.processing;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              StatusPill.forOrder(order),
            ],
          ),
          Text(
            date,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const Divider(height: 20, color: AppColors.borderLight),
          Row(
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
                    bodyColor: first.selectedColor,
                    isPro: first.product.isProModel,
                    hasDynamicIsland: first.product.hasDynamicIsland,
                    height: 44,
                    showDualView: false,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${first.product.series} ${first.selectedStorage}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      order.items.length > 1
                          ? '+${order.items.length - 1} produk lainnya'
                          : '${first.selectedColorName} • x${first.quantity}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            order.awb == null
                                ? order.shipping.displayName
                                : '${order.shipping.displayName} • ${order.awb}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 6),
              Text(
                formatRupiah(order.total),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              if (awaiting) ...[
                IconButton(
                  tooltip: 'Cek status pembayaran',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
                SizedBox(
                  width: 110,
                  child: PillButton(label: 'Bayar', height: 38, onPressed: onPay),
                ),
              ] else if (canTrack)
                SizedBox(
                  width: 130,
                  child: PillButton(
                    label: 'Lacak',
                    icon: Icons.near_me_rounded,
                    height: 38,
                    onPressed: onTrack,
                  ),
                ),
            ],
          ),
          if (canTrack && order.awb == null)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Nomor resi akan muncul setelah paket diserahkan ke kurir.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              'Pesanan yang kamu buat akan muncul di sini lengkap dengan status pembayaran dan pengiriman.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
