import 'package:material_ui/material_ui.dart';
import '../../models/order.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/pill_button.dart';
import '../orders/orders_screen.dart';

class PaymentResultScreen extends StatefulWidget {
  const PaymentResultScreen({
    super.key,
    required this.appState,
    required this.order,
  });

  final TrivaStoreState appState;
  final StoreOrder order;

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  ({IconData icon, Color color, String title, String body}) get _content {
    final order = widget.order;
    switch (order.paymentStatus) {
      case PaymentStatus.paid:
        return (
          icon: Icons.check_rounded,
          color: AppColors.successGreen,
          title: 'Pembayaran Berhasil!',
          body:
              'Unit kamu sedang menjalani Quality Control dan akan dikirim via ${order.shipping.displayName}. Nomor resi muncul di halaman Pesanan Saya.',
        );
      case PaymentStatus.pending:
        return (
          icon: Icons.schedule_rounded,
          color: const Color(0xFFB26A00),
          title: 'Menunggu Pembayaran',
          body:
              'Pembayaran belum kami terima. Jika memakai Virtual Account / QRIS, selesaikan sesuai instruksi lalu cek status di Pesanan Saya.',
        );
      case PaymentStatus.failed:
      case PaymentStatus.expired:
        return (
          icon: Icons.close_rounded,
          color: AppColors.logoutText,
          title: 'Pembayaran Gagal',
          body:
              'Transaksi dibatalkan atau kedaluwarsa. Kamu bisa berbelanja lagi kapan saja.',
        );
    }
  }

  void _goToOrders() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrdersScreen(appState: widget.appState),
      ),
    );
  }

  void _backToShop() {
    widget.appState.setTabIndex(0);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = _content;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              AnimatedBuilder(
                animation: _pop,
                builder: (_, _) {
                  final scale = Curves.elasticOut.transform(
                    (_pop.value * 1.2).clamp(0.0, 1.0),
                  );
                  final ring = Curves.easeOut.transform(_pop.value);
                  return SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 90 + 60 * ring,
                          height: 90 + 60 * ring,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.color.withValues(alpha: 0.12 * (1 - ring) + 0.05),
                          ),
                        ),
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.color,
                              boxShadow: [
                                BoxShadow(
                                  color: c.color.withValues(alpha: 0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(c.icon, color: Colors.white, size: 48),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              FadeSlideIn(
                delay: const Duration(milliseconds: 250),
                child: Text(
                  c.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                delay: const Duration(milliseconds: 350),
                child: Text(
                  c.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 450),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      _row('Nomor Pesanan', widget.order.id),
                      const SizedBox(height: 8),
                      _row('Total', formatRupiah(widget.order.total),
                          bold: true),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 3),
              PillButton(
                label: 'Lihat Pesanan Saya',
                icon: Icons.receipt_long_rounded,
                onPressed: _goToOrders,
              ),
              const SizedBox(height: 10),
              PillButton(
                label: 'Kembali Belanja',
                isOutlined: true,
                onPressed: _backToShop,
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
