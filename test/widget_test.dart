import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trivastore/data/dummy_data.dart';
import 'package:trivastore/main.dart';
import 'package:trivastore/models/order.dart';
import 'package:trivastore/models/shipping.dart';
import 'package:trivastore/screens/account/account_summary_screen.dart';
import 'package:trivastore/screens/account/vouchers_screen.dart';
import 'package:trivastore/screens/cart/cart_screen.dart';
import 'package:trivastore/screens/home/home_screen.dart';
import 'package:trivastore/screens/orders/orders_screen.dart';
import 'package:trivastore/screens/product_detail/product_detail_screen.dart';
import 'package:trivastore/screens/splash/splash_screen.dart';
import 'package:trivastore/screens/welcome/welcome_screen.dart';
import 'package:trivastore/screens/wishlist/wishlist_screen.dart';
import 'package:trivastore/services/gemini_advisor_service.dart';
import 'package:trivastore/services/payment_service.dart';
import 'package:trivastore/services/shipping_service.dart';
import 'package:trivastore/state/app_state.dart';

/// Advances time in steps. The app has looping animations (floating emblem,
/// pulsing chat button), so pumpAndSettle would never settle.
Future<void> pumpFor(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

void main() {
  testWidgets('cart applies eligible voucher and shows the reduced total', (
    tester,
  ) async {
    final state = TrivaStoreState();
    final eligibleProduct = DummyData.products.firstWhere(
      (product) => product.series == 'iPhone 14 Pro',
    );
    state.addToCart(eligibleProduct);

    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: state,
          builder: (_, _) => Scaffold(body: CartScreen(appState: state)),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'triva350');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.ensureVisible(find.text('Terapkan'));
    await tester.tap(find.text('Terapkan'));
    await tester.pump();

    expect(state.appliedVoucherCode, 'TRIVA350');
    expect(find.text('TRIVA350 diterapkan'), findsOneWidget);
    expect(find.text('- Rp 350.000'), findsOneWidget);
    expect(state.selectedCartVoucherDiscount, 350000);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('product detail actions fit narrow mobile screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(306, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = TrivaStoreState();
    final overflowErrors = <String>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().toLowerCase().contains('overflowed')) {
        overflowErrors.add(details.exceptionAsString());
      } else {
        originalOnError?.call(details);
      }
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          product: DummyData.products.first,
          appState: state,
        ),
      ),
    );
    await tester.pump();

    FlutterError.onError = originalOnError;
    expect(find.text('Tambah'), findsOneWidget);
    expect(find.text('Beli'), findsOneWidget);
    expect(overflowErrors, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets(
    'Splash → onboarding → sign in → welcome → main shell → checkout',
    (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      // The test font draws every glyph as a full square, much wider than
      // Plus Jakarta Sans, so text-heavy rows overflow only under test.
      // Ignore those layout warnings; any other error still fails the test.
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains('overflowed')) return;
        originalOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = originalOnError);

      await tester.pumpWidget(const TrivaStoreApp());

      // Animated loading screen.
      expect(find.byType(SplashScreen), findsOneWidget);
      await pumpFor(tester, SplashScreen.totalDuration);
      await pumpFor(tester, const Duration(seconds: 2));

      expect(find.text('Welcome To\nTRIVA STORE'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await pumpFor(tester, const Duration(seconds: 1));

      expect(find.text('Sign In'), findsOneWidget);
      await tester.tap(find.text('LOGIN'));
      await pumpFor(tester, const Duration(seconds: 1));

      // Welcome animation before the menu.
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.text('Selamat datang kembali,'), findsOneWidget);
      await pumpFor(tester, WelcomeScreen.holdDuration);
      await pumpFor(tester, const Duration(seconds: 1));

      expect(find.byType(WelcomeScreen), findsNothing);
      expect(find.text('Beranda'), findsOneWidget); // active nav label
      expect(find.bySemanticsLabel('Buka TRIVA AI Chatbot'), findsOneWidget);
      expect(find.text('Tanya AI'), findsNothing);
      expect(find.byTooltip('Wishlist'), findsOneWidget);

      await tester.tap(find.byTooltip('Wishlist'));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(WishlistScreen), findsOneWidget);
      expect(find.text('iPhone 13 Pro 128GB Black'), findsOneWidget);
      expect(find.text('iPhone 14 128GB Silver'), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(milliseconds: 600));

      await tester.tap(find.text('Akun'));
      await pumpFor(tester, const Duration(milliseconds: 600));
      await tester.tap(find.text('Lihat Detail >'));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(AccountSummaryScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('summary-vouchers')));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(VouchersScreen), findsOneWidget);
      expect(find.text('TRIVA350'), findsOneWidget);
      expect(find.text('Rp 350.000'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(milliseconds: 600));

      await tester.tap(find.byKey(const ValueKey('summary-wishlist')));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(WishlistScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(milliseconds: 600));

      await tester.tap(find.byKey(const ValueKey('summary-orders')));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(OrdersScreen), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(milliseconds: 600));
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(milliseconds: 600));
      await tester.tap(find.byIcon(Icons.home_outlined));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(HomeScreen), findsOneWidget);

      // Add one product, then open the cart and checkout.
      final homeScrollView = find.descendant(
        of: find.byType(HomeScreen),
        matching: find.byType(CustomScrollView),
      );
      for (var i = 0; i < 4; i++) {
        await tester.drag(homeScrollView, const Offset(0, -450));
        await pumpFor(tester, const Duration(milliseconds: 150));
      }
      expect(find.text('iPhone 13 Pro 128GB Black'), findsOneWidget);
      await tester.tap(find.text('iPhone 13 Pro 128GB Black'));
      await pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(ProductDetailScreen), findsOneWidget);
      final addToCartLabel = find.text('Tambah ke Keranjang');
      await tester.tap(
        addToCartLabel.evaluate().isNotEmpty
            ? addToCartLabel
            : find.text('Tambah'),
      );
      await pumpFor(tester, const Duration(milliseconds: 600));
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await pumpFor(tester, const Duration(seconds: 4));

      // Cart tab → new checkout page (RajaOngkir + Midtrans, demo mode).
      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.text('Checkout Sekarang'), findsOneWidget);

      await tester.tap(find.text('Checkout Sekarang'));
      await pumpFor(tester, const Duration(seconds: 1));
      expect(find.textContaining('Mode Demo'), findsOneWidget);
      expect(find.text('Alamat Pengiriman'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kurir Pengiriman'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.text('Kurir Pengiriman'), findsOneWidget);
      expect(find.text('Bayar Sekarang'), findsOneWidget);

      // Unmount so pending animation timers are disposed cleanly.
      await tester.pumpWidget(const SizedBox());
      await pumpFor(tester, const Duration(seconds: 1));
    },
  );

  group('TrivaStoreState orders', () {
    ShippingAddress address() => const ShippingAddress(
      recipient: 'Budi',
      phone: '081234567890',
      street: 'Jl. Merdeka No. 1',
      destination: ShippingDestination(id: '1', label: 'GAMBIR'),
    );
    const shipping = ShippingOption(
      courierCode: 'jne',
      courierName: 'JNE',
      service: 'REG',
      description: 'Reguler',
      cost: 12000,
      etd: '2-3 hari',
    );

    test('cart starts empty', () {
      final state = TrivaStoreState();
      expect(state.cartItems, isEmpty);
      expect(state.totalCartBadgeCount, 0);
      expect(state.selectedCartSubtotal, 0);
    });

    test('account and order summary starts empty', () {
      final state = TrivaStoreState();
      expect(state.orders, isEmpty);
      expect(state.ordersCount, 0);
      expect(state.vouchersCount, DummyData.vouchers.length);
    });

    test('cart totals reflect selection', () {
      final state = TrivaStoreState();
      final ip14 = DummyData.products.firstWhere((p) => p.id == 'ip14-128-slv');
      final ip13Pro = DummyData.products.firstWhere(
        (p) => p.id == 'ip13pro-128-blk',
      );
      state.addToCart(ip14);
      state.addToCart(ip13Pro);

      expect(state.selectedCartSubtotal, 7490000 + 6299000);
      expect(state.totalCartBadgeCount, 2);
      expect(state.selectedCartWeightGram, 1000);

      final ip13CartItem = state.cartItems.firstWhere(
        (item) => item.product.id == ip13Pro.id,
      );
      state.toggleCartSelection(ip13CartItem.id);
      expect(state.selectedCartSubtotal, 7490000);
    });

    test(
      'voucher applies once to eligible items and is saved on the order',
      () {
        final state = TrivaStoreState();
        final eligibleProduct = DummyData.products.firstWhere(
          (product) => product.series == 'iPhone 14 Pro',
        );
        state.addToCart(eligibleProduct);
        state.addToCart(eligibleProduct);

        expect(state.applyVoucherCode(' triva350 '), isNull);
        expect(state.selectedCartVoucherDiscount, 350000);
        expect(
          state.selectedCartDiscountedSubtotal,
          eligibleProduct.price * 2 - 350000,
        );
        expect(
          state.selectedCartTax,
          ((eligibleProduct.price * 2 - 350000) * 0.11).round(),
        );

        final order = state.createOrder(address: address(), shipping: shipping);

        expect(order.discountAmount, 350000);
        expect(order.voucherCode, 'TRIVA350');
        expect(
          order.total,
          eligibleProduct.price * 2 -
              350000 +
              ((eligibleProduct.price * 2 - 350000) * 0.11).round() +
              2000 +
              shipping.cost,
        );
        expect(state.appliedVoucher, isNull);
      },
    );

    test('voucher rejects invalid codes and ineligible selections', () {
      final state = TrivaStoreState();
      final ineligibleProduct = DummyData.products.firstWhere(
        (product) => product.series == 'iPhone 13 Pro',
      );
      state.addToCart(ineligibleProduct);

      expect(
        state.applyVoucherCode('UNKNOWN'),
        'Kode voucher tidak ditemukan.',
      );
      expect(state.applyVoucherCode('TRIVA350'), contains('hanya berlaku'));
      expect(state.selectedCartVoucherDiscount, 0);
    });

    test('createOrder moves selected items into an unpaid order', () {
      final state = TrivaStoreState();
      final ip13Pro = DummyData.products.firstWhere(
        (p) => p.id == 'ip13pro-128-blk',
      );
      state.addToCart(ip13Pro);
      final ordersBefore = state.orders.length;

      final order = state.createOrder(address: address(), shipping: shipping);

      expect(state.cartItems.length, 0);
      expect(state.orders.length, ordersBefore + 1);
      expect(state.ordersCount, 1);
      expect(order.subtotal, 6299000);
      expect(
        order.total,
        6299000 + (6299000 * 0.11).round() + 2000 + shipping.cost,
      );
      expect(order.stage, OrderStage.awaitingPayment);
      expect(state.notifications.first.title, 'Menunggu Pembayaran');
    });

    test('updateOrderPayment advances the order stage', () {
      final state = TrivaStoreState();
      final ip13 = DummyData.products.firstWhere((p) => p.id == 'ip13-128-mid');
      state.addToCart(ip13);
      final order = state.createOrder(address: address(), shipping: shipping);

      state.updateOrderPayment(
        order.id,
        PaymentStatus.paid,
        paymentType: 'qris',
      );
      expect(order.stage, OrderStage.processing);
      expect(order.paymentType, 'qris');
      expect(state.notifications.first.title, 'Pembayaran Berhasil');

      final other = TrivaStoreState();
      other.addToCart(ip13);
      final o2 = other.createOrder(address: address(), shipping: shipping);
      other.updateOrderPayment(o2.id, PaymentStatus.expired);
      expect(o2.stage, OrderStage.cancelled);
    });

    test('createOrder without a selection throws', () {
      final state = TrivaStoreState();
      final ip13 = DummyData.products.firstWhere((p) => p.id == 'ip13-128-mid');
      state.addToCart(ip13);
      for (final item in state.cartItems) {
        state.toggleCartSelection(item.id);
      }
      expect(
        () => state.createOrder(address: address(), shipping: shipping),
        throwsStateError,
      );
    });
  });

  test('Midtrans status mapping', () {
    expect(
      PaymentService.mapMidtransStatus('settlement', null),
      PaymentStatus.paid,
    );
    expect(
      PaymentService.mapMidtransStatus('capture', 'accept'),
      PaymentStatus.paid,
    );
    expect(
      PaymentService.mapMidtransStatus('capture', 'challenge'),
      PaymentStatus.pending,
    );
    expect(
      PaymentService.mapMidtransStatus('pending', null),
      PaymentStatus.pending,
    );
    expect(
      PaymentService.mapMidtransStatus('expire', null),
      PaymentStatus.expired,
    );
    expect(
      PaymentService.mapMidtransStatus('deny', null),
      PaymentStatus.failed,
    );
    expect(PaymentService.mapMidtransStatus(null, null), PaymentStatus.pending);
  });

  test('ShippingService demo mode returns options and tracking', () async {
    final service = ShippingService();
    expect(service.isDemo, isTrue); // no BACKEND_URL in tests

    final places = await service.searchDestinations('bandung');
    expect(places, isNotEmpty);

    final options = await service.calculateCost(
      destinationId: places.first.id,
      weightGram: 1500,
      itemValue: 7000000,
    );
    expect(options, isNotEmpty);
    expect(options.first.cost, 11000 * 2);

    final track = await service.track(awb: 'JNE0123456789', courier: 'jne');
    expect(track.isDemo, isTrue);
    expect(track.events, isNotEmpty);
  });

  test('TrackingResult parses the backend shape', () {
    final r = TrackingResult.fromJson({
      'awb': 'ABC123',
      'courier_name': 'JNE',
      'service': 'REG',
      'status': 'DELIVERED',
      'delivered': true,
      'shipper': 'TRIVASTORE',
      'receiver': 'BUDI',
      'origin': 'JAKARTA',
      'destination': 'BANDUNG',
      'pod_receiver': 'BUDI',
      'events': [
        {
          'description': 'Diterima',
          'date_time': '2026-12-01 10:00',
          'location': 'BANDUNG',
        },
      ],
    });
    expect(r.delivered, isTrue);
    expect(r.events.single.location, 'BANDUNG');
    expect(r.podReceiver, 'BUDI');
  });

  test(
    'GeminiAdvisorService calls backend and parses GenerateContent response',
    () async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'http://localhost:3000/api/ai/chat');
        expect(request.headers['x-goog-api-key'], isNull);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['systemInstruction'], isA<Map<String, dynamic>>());
        expect(body['system_instruction'], isNull);
        expect(body['contents'], [
          {
            'role': 'user',
            'parts': [
              {'text': 'Budget 6 jutaan'},
            ],
          },
        ]);

        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': 'Pilihan terbaik untuk budgetmu adalah iPhone 13 Pro 128GB Black! [REC:ip13pro-128-blk]',
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GeminiAdvisorService(
        client: mockClient,
        backendUrl: 'http://localhost:3000',
      );
      final reply = await service.askAdvisor(prompt: 'Budget 6 jutaan');

      expect(reply.isLiveGemini, isTrue);
      expect(reply.interactionId, startsWith('triva_'));
      expect(reply.text, contains('iPhone 13 Pro 128GB Black'));
      expect(reply.text, isNot(contains('[REC:')));
      expect(reply.recommendedProducts.length, 1);
      expect(reply.recommendedProducts.first.id, 'ip13pro-128-blk');
    },
  );

  test(
    'GeminiAdvisorService retries temporary errors and preserves chat history',
    () async {
      var requestCount = 0;
      final mockClient = MockClient((request) async {
        requestCount++;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final contents = body['contents'] as List<dynamic>;

        if (requestCount == 1) {
          return http.Response(
            jsonEncode({
              'error': {'message': 'Model temporarily overloaded'},
            }),
            503,
          );
        }

        if (requestCount == 2) {
          expect(contents, hasLength(1));
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': 'Saya sarankan iPhone 14.'},
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }

        expect(contents, hasLength(3));
        expect((contents[1] as Map<String, dynamic>)['role'], 'model');
        expect((contents[2] as Map<String, dynamic>)['role'], 'user');
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'iPhone 14 cocok untuk kebutuhanmu.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GeminiAdvisorService(
        client: mockClient,
        backendUrl: 'http://localhost:3000',
      );
      final firstReply = await service.askAdvisor(prompt: 'Rekomendasi iPhone');
      final secondReply = await service.askAdvisor(
        prompt: 'Kenapa memilih itu?',
        previousInteractionId: firstReply.interactionId,
      );

      expect(requestCount, 3);
      expect(secondReply.interactionId, firstReply.interactionId);
      expect(secondReply.text, contains('cocok'));
    },
  );

  test('Chatbot demo mode answers payment and tracking questions', () async {
    final service = GeminiAdvisorService();
    final pay = await service.askAdvisor(prompt: 'Metode pembayaran apa saja?');
    expect(pay.text, contains('Midtrans'));

    final track = await service.askAdvisor(
      prompt: 'Bagaimana cara lacak paket?',
    );
    expect(track.text, contains('RajaOngkir'));
  });
}
