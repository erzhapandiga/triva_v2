import 'package:material_ui/material_ui.dart';
import '../../config/app_config.dart';
import '../../models/shipping.dart';
import '../../services/backend_client.dart';
import '../../services/shipping_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../../widgets/pill_button.dart';

/// Waybill tracking through RajaOngkir (via the backend).
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({
    super.key,
    this.initialAwb,
    this.initialCourier,
    this.service,
  });

  final String? initialAwb;
  final String? initialCourier;
  final ShippingService? service;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late final ShippingService _service = widget.service ?? ShippingService();
  late final _awbController = TextEditingController(text: widget.initialAwb);
  late String _courier =
      AppConfig.trackingCouriers.containsKey(widget.initialCourier)
          ? widget.initialCourier!
          : AppConfig.trackingCouriers.keys.first;

  bool _loading = false;
  String? _error;
  TrackingResult? _result;

  @override
  void initState() {
    super.initState();
    if ((widget.initialAwb ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _track());
    }
  }

  @override
  void dispose() {
    _awbController.dispose();
    super.dispose();
  }

  Future<void> _track() async {
    final awb = _awbController.text.trim();
    if (awb.isEmpty) {
      setState(() => _error = 'Masukkan nomor resi.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.track(awb: awb, courier: _courier);
      if (mounted) setState(() => _result = result);
    } on BackendException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _result = null;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const TopoPageHeader(
            title: 'Lacak Paket',
            subtitle: 'Data pengiriman dari RajaOngkir',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                if (_service.isDemo) ...[
                  const DemoModeBanner(
                    text:
                        'Mode Demo: BACKEND_URL belum diatur, hasil pelacakan di bawah adalah contoh.',
                  ),
                  const SizedBox(height: 12),
                ],
                SectionCard(
                  icon: Icons.qr_code_scanner_rounded,
                  title: 'Nomor Resi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: AppConfig.trackingCouriers.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 6),
                          itemBuilder: (_, i) {
                            final code =
                                AppConfig.trackingCouriers.keys.elementAt(i);
                            final selected = code == _courier;
                            return PressableScale(
                              onTap: () => setState(() => _courier = code),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryBlack
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  AppConfig.trackingCouriers[code]!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _awbController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _track(),
                        decoration: softInputDecoration(
                          'Contoh: JNE0123456789',
                          icon: Icons.confirmation_number_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PillButton(
                        label: 'Lacak Sekarang',
                        icon: Icons.near_me_rounded,
                        isLoading: _loading,
                        onPressed: _track,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (_error != null)
                  FadeSlideIn(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.logoutBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: AppColors.logoutText,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                if (_result != null)
                  _TrackingResultView(
                    key: ValueKey('${_result!.awb}-${_result!.events.length}'),
                    result: _result!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingResultView extends StatelessWidget {
  const _TrackingResultView({super.key, required this.result});

  final TrackingResult result;

  @override
  Widget build(BuildContext context) {
    final delivered = result.delivered;
    return Column(
      children: [
        FadeSlideIn(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.headerDarkEnd, AppColors.primaryBlack],
              ),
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
                        '${result.courierName} ${result.service}'.trim(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: delivered
                            ? AppColors.successGreen
                            : Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        delivered ? 'TERKIRIM' : result.status.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  result.awb,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _place('Dari', result.origin, result.shipper)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white54,
                      ),
                    ),
                    Expanded(
                      child: _place(
                        'Ke',
                        result.destination,
                        result.receiver,
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
                if (delivered && (result.podReceiver ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Diterima oleh ${result.podReceiver}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          icon: Icons.timeline_rounded,
          title: 'Riwayat Perjalanan',
          child: result.events.isEmpty
              ? const Text(
                  'Belum ada riwayat dari kurir.',
                  style: TextStyle(color: AppColors.textSecondary),
                )
              : Column(
                  children: [
                    for (var i = 0; i < result.events.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 120 + 80 * i.clamp(0, 8)),
                        offset: const Offset(0.06, 0),
                        child: _TimelineTile(
                          event: result.events[i],
                          isFirst: i == 0,
                          isLast: i == result.events.length - 1,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _place(String label, String city, String who, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        Text(
          city.isEmpty ? '-' : city,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (who.isNotEmpty)
          Text(
            who,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.event,
    required this.isFirst,
    required this.isLast,
  });

  final TrackingEvent event;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: isFirst ? 14 : 10,
                  height: isFirst ? 14 : 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFirst ? AppColors.primaryBlack : AppColors.silverMid,
                    border: isFirst
                        ? Border.all(color: AppColors.silverLight, width: 3)
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: AppColors.borderLight,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.description,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: isFirst ? FontWeight.w800 : FontWeight.w600,
                      color: isFirst
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [event.dateTime, event.location]
                        .where((s) => s.isNotEmpty)
                        .join(' • '),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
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
}
