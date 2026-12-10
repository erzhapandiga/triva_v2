import '../config/app_config.dart';
import '../models/order.dart';
import 'backend_client.dart';

class SnapTransaction {
  const SnapTransaction({
    required this.token,
    required this.redirectUrl,
    this.isDemo = false,
  });

  final String token;
  final String redirectUrl;
  final bool isDemo;
}

class PaymentStatusResult {
  const PaymentStatusResult({required this.status, this.paymentType});

  final PaymentStatus status;
  final String? paymentType;
}

/// Midtrans Snap through the TRIVASTORE backend. The backend creates the
/// Snap transaction with the server key and reports the payment status.
class PaymentService {
  PaymentService({BackendClient? client})
      : _client = client ?? BackendClient();

  final BackendClient _client;

  bool get isDemo => !AppConfig.hasBackend;

  /// Marker in the Snap "finish" redirect URL the backend configures.
  /// The payment WebView closes when it navigates to a URL containing it.
  static const String finishPathMarker = '/payment/finish';

  Future<SnapTransaction> createTransaction(
    StoreOrder order, {
    required String email,
  }) async {
    if (isDemo) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return const SnapTransaction(token: 'demo', redirectUrl: '', isDemo: true);
    }

    // Midtrans requires gross_amount == sum(price * quantity) of item_details.
    final items = <Map<String, dynamic>>[
      for (final item in order.items)
        {
          'id': item.product.id,
          'name': _clip('${item.product.series} ${item.selectedStorage} '
              '${item.selectedColorName}'),
          'price': item.unitPrice,
          'quantity': item.quantity,
        },
      if (order.tax > 0)
        {'id': 'tax', 'name': 'PPN 11%', 'price': order.tax, 'quantity': 1},
      if (order.serviceFee > 0)
        {
          'id': 'service-fee',
          'name': 'Biaya Layanan',
          'price': order.serviceFee,
          'quantity': 1,
        },
      {
        'id': 'shipping',
        'name': _clip('Ongkir ${order.shipping.displayName}'),
        'price': order.shipping.cost,
        'quantity': 1,
      },
    ];

    final json = await _client.post('/api/payment/create', {
      'order_id': order.id,
      'gross_amount': order.total,
      'items': items,
      'customer': {
        'first_name': order.address.recipient,
        'phone': order.address.phone,
        'email': email,
        'address': order.address.fullText,
      },
    });

    final token = json['token'] as String?;
    final redirectUrl = json['redirect_url'] as String?;
    if (token == null || redirectUrl == null) {
      throw BackendException('Gagal membuat transaksi Midtrans.');
    }
    return SnapTransaction(token: token, redirectUrl: redirectUrl);
  }

  Future<PaymentStatusResult> checkStatus(String orderId) async {
    if (isDemo) {
      return const PaymentStatusResult(status: PaymentStatus.pending);
    }
    final json = await _client.get('/api/payment/status/$orderId');
    return PaymentStatusResult(
      status: mapMidtransStatus(
        json['transaction_status'] as String?,
        json['fraud_status'] as String?,
      ),
      paymentType: json['payment_type'] as String?,
    );
  }

  /// Maps Midtrans transaction_status (+ fraud_status) to our status.
  static PaymentStatus mapMidtransStatus(String? status, String? fraud) {
    switch (status) {
      case 'capture':
        return fraud == 'challenge' ? PaymentStatus.pending : PaymentStatus.paid;
      case 'settlement':
        return PaymentStatus.paid;
      case 'expire':
        return PaymentStatus.expired;
      case 'deny':
      case 'cancel':
      case 'failure':
        return PaymentStatus.failed;
      default:
        return PaymentStatus.pending;
    }
  }

  // Midtrans rejects item names longer than 50 characters.
  static String _clip(String s) => s.length <= 50 ? s : s.substring(0, 50);
}
