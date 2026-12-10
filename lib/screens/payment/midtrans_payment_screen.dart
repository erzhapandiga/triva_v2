import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../services/payment_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/page_scaffold_parts.dart';
import '../../widgets/pill_button.dart';

bool get _canEmbedWebView =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Hosts the Midtrans Snap payment page. On Android/iOS it is embedded in a
/// WebView that closes itself when Snap redirects to the finish URL; on other
/// platforms the page opens in the browser and the user returns manually.
/// Pops when the user is done; the caller then asks the backend for status.
class MidtransPaymentScreen extends StatefulWidget {
  const MidtransPaymentScreen({
    super.key,
    required this.redirectUrl,
    required this.orderId,
  });

  final String redirectUrl;
  final String orderId;

  @override
  State<MidtransPaymentScreen> createState() => _MidtransPaymentScreenState();
}

class _MidtransPaymentScreenState extends State<MidtransPaymentScreen> {
  WebViewController? _controller;
  int _progress = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    if (_canEmbedWebView) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
            onNavigationRequest: _onNavigation,
          ),
        )
        ..loadRequest(Uri.parse(widget.redirectUrl));
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openExternally());
    }
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;

    if (request.url.contains(PaymentService.finishPathMarker)) {
      _finish();
      return NavigationDecision.prevent;
    }

    // E-wallet apps (GoPay, ShopeePay, bank apps) use custom schemes.
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Aplikasi pembayaran tidak ditemukan di perangkat.'),
            ),
          );
        }
        return false;
      });
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  Future<void> _openExternally() async {
    final ok = await launchUrl(
      Uri.parse(widget.redirectUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka halaman pembayaran.')),
      );
    }
  }

  void _finish() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TopoPageHeader(
            title: 'Pembayaran',
            subtitle: 'Midtrans • ${widget.orderId}',
            trailing: TextButton(
              onPressed: _finish,
              child: const Text(
                'Selesai',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          if (_controller != null) ...[
            if (_progress < 100)
              LinearProgressIndicator(
                value: _progress / 100,
                minHeight: 2.5,
                color: AppColors.primaryBlack,
                backgroundColor: AppColors.inputFill,
              ),
            Expanded(child: WebViewWidget(controller: _controller!)),
          ] else
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.open_in_browser_rounded,
                      size: 56,
                      color: AppColors.primaryBlack,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Halaman pembayaran Midtrans dibuka di browser.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Selesaikan pembayaran di sana, lalu kembali ke sini dan tekan tombol di bawah untuk memeriksa status.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    PillButton(
                      label: 'Saya Sudah Bayar, Cek Status',
                      icon: Icons.verified_outlined,
                      onPressed: _finish,
                    ),
                    const SizedBox(height: 10),
                    PillButton(
                      label: 'Buka Lagi Halaman Pembayaran',
                      isOutlined: true,
                      onPressed: _openExternally,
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
