import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../data/dummy_data.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/shipping.dart';
import '../models/notification_item.dart';
import '../models/product.dart';
import '../models/voucher.dart';

class TrivaStoreState extends ChangeNotifier {
  TrivaStoreState()
    : _cartItems = DummyData.initialCartItems(),
      _notifications = List<NotificationItem>.from(
        DummyData.initialNotifications,
      ),
      _wishlistIds = {'ip13pro-128-blk', 'ip14pro-256-prp', 'ip15pro-256-nat'},
      _orders = [];

  int _currentTabIndex = 0;
  String _selectedCategory = 'Semua';
  String _homeSearchQuery = '';
  String _catalogSearchQuery = '';
  String _catalogSortOption = 'Terbaru';
  String? _appliedVoucherCode;
  final Set<String> _wishlistIds;
  final List<CartItem> _cartItems;
  final List<NotificationItem> _notifications;
  final List<StoreOrder> _orders;

  String _userName = 'Rdibuki';
  String _userEmail = 'user@trivastore.id';

  int get currentTabIndex => _currentTabIndex;
  String get selectedCategory => _selectedCategory;
  String get homeSearchQuery => _homeSearchQuery;
  String get catalogSearchQuery => _catalogSearchQuery;
  String get catalogSortOption => _catalogSortOption;
  Set<String> get wishlistIds => _wishlistIds;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  List<StoreOrder> get orders => List.unmodifiable(_orders);
  int get activeOrderCount => _orders
      .where(
        (o) =>
            o.stage != OrderStage.delivered && o.stage != OrderStage.cancelled,
      )
      .length;

  String get userName => _userName;
  String get userEmail => _userEmail;
  int get ordersCount => _orders.length;
  int get wishlistCount => _wishlistIds.length;
  int get vouchersCount => DummyData.vouchers.length;
  String? get appliedVoucherCode => _appliedVoucherCode;
  StoreVoucher? get appliedVoucher => _appliedVoucherCode == null
      ? null
      : DummyData.vouchers
          .where((voucher) => voucher.code == _appliedVoucherCode)
          .firstOrNull;

  int get totalCartBadgeCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get unreadNotificationCount =>
      _notifications.where((n) => n.isUnread).length;

  int get selectedCartSubtotal => _cartItems
      .where((item) => item.isSelected)
      .fold<int>(0, (sum, item) => sum + item.lineTotal);

  int get selectedCartVoucherDiscount {
    final voucher = appliedVoucher;
    if (voucher == null) return 0;
    final eligibleSubtotal = selectedCartItems
        .where((item) => voucher.isEligibleFor(item.product.series))
        .fold<int>(0, (sum, item) => sum + item.lineTotal);
    return eligibleSubtotal < voucher.discountAmount
        ? eligibleSubtotal
        : voucher.discountAmount;
  }

  int get selectedCartDiscountedSubtotal =>
      selectedCartSubtotal - selectedCartVoucherDiscount;

  int get selectedCartTax => (selectedCartDiscountedSubtotal * 0.11).round();

  int get selectedCartServiceFee => selectedCartSubtotal > 0 ? 2000 : 0;

  List<CartItem> get selectedCartItems =>
      _cartItems.where((item) => item.isSelected).toList();

  int get selectedCartUnitCount =>
      selectedCartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get selectedCartWeightGram =>
      selectedCartUnitCount * AppConfig.weightPerUnitGram;

  bool get hasCheckedCartItems =>
      _cartItems.any((item) => item.isSelected && item.quantity > 0);

  String? applyVoucherCode(String code) {
    final normalizedCode = code.trim().toUpperCase();
    final voucher = DummyData.vouchers
        .where((available) => available.code == normalizedCode)
        .firstOrNull;
    if (voucher == null) return 'Kode voucher tidak ditemukan.';
    if (!hasCheckedCartItems) {
      return 'Pilih produk di keranjang terlebih dahulu.';
    }
    final hasEligibleProduct = selectedCartItems.any(
      (item) => voucher.isEligibleFor(item.product.series),
    );
    if (!hasEligibleProduct) {
      return 'Voucher ini hanya berlaku untuk iPhone 14 Pro dan seri iPhone 15.';
    }

    _appliedVoucherCode = voucher.code;
    notifyListeners();
    return null;
  }

  void removeAppliedVoucher() {
    if (_appliedVoucherCode == null) return;
    _appliedVoucherCode = null;
    notifyListeners();
  }

  void _clearVoucherIfNoEligibleSelectedItems() {
    final voucher = appliedVoucher;
    if (voucher == null) return;
    if (selectedCartItems.any(
      (item) => voucher.isEligibleFor(item.product.series),
    )) {
      return;
    }
    _appliedVoucherCode = null;
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void openCategory(String category) {
    _selectedCategory = category;
    _currentTabIndex = 1;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setHomeSearchQuery(String query) {
    _homeSearchQuery = query;
    notifyListeners();
  }

  void setCatalogSearchQuery(String query) {
    _catalogSearchQuery = query;
    notifyListeners();
  }

  void setCatalogSortOption(String option) {
    _catalogSortOption = option;
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(
    IPhoneProduct product, {
    String? storage,
    String? colorName,
    Color? color,
  }) {
    final chosenStorage = storage ?? product.defaultStorage;
    final chosenColorName = colorName ?? product.colorName;
    final chosenColor = color ?? product.colorValue;

    final existingIndex = _cartItems.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedStorage == chosenStorage &&
          item.selectedColorName == chosenColorName,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += 1;
      _cartItems[existingIndex].isSelected = true;
    } else {
      _cartItems.insert(
        0,
        CartItem(
          id: 'cart-${DateTime.now().microsecondsSinceEpoch}',
          product: product,
          selectedStorage: chosenStorage,
          selectedColorName: chosenColorName,
          selectedColor: chosenColor,
          quantity: 1,
          isSelected: true,
        ),
      );
    }
    notifyListeners();
  }

  void toggleCartSelection(String cartId) {
    final idx = _cartItems.indexWhere((e) => e.id == cartId);
    if (idx >= 0) {
      _cartItems[idx].isSelected = !_cartItems[idx].isSelected;
      _clearVoucherIfNoEligibleSelectedItems();
      notifyListeners();
    }
  }

  void updateCartQuantity(String cartId, int delta) {
    final idx = _cartItems.indexWhere((e) => e.id == cartId);
    if (idx < 0) return;

    final nextQty = _cartItems[idx].quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(idx);
    } else {
      _cartItems[idx].quantity = nextQty;
    }
    _clearVoucherIfNoEligibleSelectedItems();
    notifyListeners();
  }

  /// Turns the selected cart items into an order awaiting Midtrans payment.
  StoreOrder createOrder({
    required ShippingAddress address,
    required ShippingOption shipping,
  }) {
    final checkedItems = selectedCartItems;
    if (checkedItems.isEmpty) {
      throw StateError('Tidak ada produk terpilih di keranjang.');
    }

    final now = DateTime.now();
    final voucherDiscount = selectedCartVoucherDiscount;
    final voucherCode = appliedVoucher?.code;
    final order = StoreOrder(
      id: 'TRV-${now.millisecondsSinceEpoch}',
      items: checkedItems,
      subtotal: selectedCartSubtotal,
      tax: selectedCartTax,
      serviceFee: selectedCartServiceFee,
      shipping: shipping,
      address: address,
      createdAt: now,
      discountAmount: voucherDiscount,
      voucherCode: voucherCode,
    );

    _cartItems.removeWhere((e) => e.isSelected);
    _appliedVoucherCode = null;
    _orders.insert(0, order);
    _pushNotification(
      category: NotificationCategory.transaksi,
      title: 'Menunggu Pembayaran',
      message:
          'Pesanan ${order.id} (${order.unitCount} unit) dibuat. Selesaikan pembayaran via Midtrans.',
    );
    notifyListeners();
    return order;
  }

  void updateOrderPayment(
    String orderId,
    PaymentStatus status, {
    String? paymentType,
  }) {
    final order = _orders.where((o) => o.id == orderId).firstOrNull;
    if (order == null) return;
    final previous = order.paymentStatus;
    order.paymentStatus = status;
    if (paymentType != null) order.paymentType = paymentType;

    switch (status) {
      case PaymentStatus.paid:
        if (order.stage == OrderStage.awaitingPayment) {
          order.stage = OrderStage.processing;
        }
      case PaymentStatus.failed:
      case PaymentStatus.expired:
        order.stage = OrderStage.cancelled;
      case PaymentStatus.pending:
        break;
    }

    if (previous != status && status == PaymentStatus.paid) {
      _pushNotification(
        category: NotificationCategory.transaksi,
        title: 'Pembayaran Berhasil',
        message:
            'Pembayaran ${order.id} diterima. Unit sedang menjalani Quality Control sebelum dikirim via ${order.shipping.displayName}.',
      );
    } else if (previous != status &&
        (status == PaymentStatus.failed || status == PaymentStatus.expired)) {
      _pushNotification(
        category: NotificationCategory.transaksi,
        title: 'Pembayaran Gagal',
        message: 'Pembayaran ${order.id} tidak berhasil atau kedaluwarsa.',
      );
    }
    notifyListeners();
  }

  void setOrderSnapUrl(String orderId, String url) {
    final order = _orders.where((o) => o.id == orderId).firstOrNull;
    if (order == null) return;
    order.snapRedirectUrl = url;
  }

  void _pushNotification({
    required NotificationCategory category,
    required String title,
    required String message,
  }) {
    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
        category: category,
        title: title,
        message: message,
        timeAgo: 'Baru saja',
        isUnread: true,
      ),
    );
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx >= 0 && _notifications[idx].isUnread) {
      _notifications[idx] = _notifications[idx].copyWith(isUnread: false);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isUnread: false);
    }
    notifyListeners();
  }

  void updateUserProfile({String? name, String? email}) {
    if (name != null && name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      _userEmail = email.trim();
    }
    notifyListeners();
  }
}
