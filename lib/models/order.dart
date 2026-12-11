import 'cart_item.dart';
import 'shipping.dart';

enum PaymentStatus { pending, paid, failed, expired }

enum OrderStage { awaitingPayment, processing, shipped, delivered, cancelled }

class ShippingAddress {
  const ShippingAddress({
    required this.recipient,
    required this.phone,
    required this.street,
    required this.destination,
  });

  final String recipient;
  final String phone;
  final String street;
  final ShippingDestination destination;

  String get fullText => '$street, ${destination.label}';
}

class StoreOrder {
  StoreOrder({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.serviceFee,
    required this.shipping,
    required this.address,
    required this.createdAt,
    this.discountAmount = 0,
    this.voucherCode,
    this.paymentStatus = PaymentStatus.pending,
    this.stage = OrderStage.awaitingPayment,
    this.paymentType,
    this.awb,
    this.snapRedirectUrl,
  });

  final String id;
  final List<CartItem> items;
  final int subtotal;
  final int tax;
  final int serviceFee;
  final ShippingOption shipping;
  final ShippingAddress address;
  final DateTime createdAt;
  final int discountAmount;
  final String? voucherCode;

  PaymentStatus paymentStatus;
  OrderStage stage;
  String? paymentType;

  /// Waybill number, filled in once the seller hands the parcel to the courier.
  String? awb;

  /// Cached Snap page so an unpaid order can be reopened without a new token.
  String? snapRedirectUrl;

  int get total =>
      subtotal - discountAmount + tax + serviceFee + shipping.cost;

  int get unitCount => items.fold<int>(0, (sum, i) => sum + i.quantity);
}
