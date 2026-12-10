import 'package:material_ui/material_ui.dart';
import '../../models/order.dart';
import '../../services/backend_client.dart';
import '../../services/payment_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/pill_button.dart';
import 'midtrans_payment_screen.dart';
import 'payment_result_screen.dart';

/// Runs the whole Midtrans payment for [order]: create (or reuse) the Snap
/// transaction, show the Snap page, ask the backend for the final status,
/// update the order and show the animated result page.
Future<void> startMidtransPayment(
  BuildContext context,
  TrivaStoreState appState,
  StoreOrder order, {
  PaymentService? service,
}) async {
  final payment = service ?? PaymentService();
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _ProcessingDialog(label: 'Menyiapkan pembayaran...'),
  );

  String? redirectUrl = order.snapRedirectUrl;
  bool isDemo = payment.isDemo;
  try {
    if (redirectUrl == null && !isDemo) {
      final tx = await payment.createTransaction(
        order,
        email: appState.userEmail,
      );
      redirectUrl = tx.redirectUrl;
      appState.setOrderSnapUrl(order.id, tx.redirectUrl);
    } else if (isDemo) {
      await payment.createTransaction(order, email: appState.userEmail);
    }
  } on BackendException catch (e) {
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
    return;
  }
  navigator.pop(); // processing dialog

  if (isDemo) {
    if (!context.mounted) return;
    final paid = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DemoPaymentSheet(order: order),
    );
    if (paid == null) return;
    appState.updateOrderPayment(
      order.id,
      paid ? PaymentStatus.paid : PaymentStatus.failed,
      paymentType: paid ? 'demo' : null,
    );
  } else {
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => MidtransPaymentScreen(
          redirectUrl: redirectUrl!,
          orderId: order.id,
        ),
      ),
    );
    if (!context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const _ProcessingDialog(label: 'Memeriksa status pembayaran...'),
    );
    try {
      final result = await payment.checkStatus(order.id);
      appState.updateOrderPayment(
        order.id,
        result.status,
        paymentType: result.paymentType,
      );
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      navigator.pop();
    }
  }

  await navigator.push(
    FadeScaleRoute<void>(
      builder: (_) => PaymentResultScreen(appState: appState, order: order),
    ),
  );
}

class _ProcessingDialog extends StatelessWidget {
  const _ProcessingDialog({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primaryBlack,
              ),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stand-in for the Snap page when no backend is configured.
class _DemoPaymentSheet extends StatelessWidget {
  const _DemoPaymentSheet({required this.order});

  final StoreOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Simulasi Pembayaran (Mode Demo)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Backend Midtrans belum dikonfigurasi (BACKEND_URL kosong), jadi tidak ada uang yang ditagih. Pilih hasil pembayaran yang ingin disimulasikan.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.id,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    formatRupiah(order.total),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PillButton(
              label: 'Simulasikan Berhasil',
              icon: Icons.check_circle_outline_rounded,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            PillButton(
              label: 'Simulasikan Gagal',
              isOutlined: true,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
