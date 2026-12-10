import 'package:material_ui/material_ui.dart';
import '../models/cart_item.dart';
import '../models/notification_item.dart';
import '../models/order.dart';
import '../models/shipping.dart';
import '../models/product.dart';

class DummyData {
  DummyData._();

  static const List<CategoryItem> homeCategories = [
    CategoryItem(
      label: 'iPhone 11',
      filterKey: 'iPhone 11',
      previewColor: Color(0xFF1F2024),
      isPro: false,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 12',
      filterKey: 'iPhone 12',
      previewColor: Color(0xFF23395D),
      isPro: false,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 12 Pro',
      filterKey: 'iPhone 12 Pro',
      previewColor: Color(0xFF3E4246),
      isPro: true,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 13',
      filterKey: 'iPhone 13',
      previewColor: Color(0xFF1E3A5F),
      isPro: false,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 13 Pro',
      filterKey: 'iPhone 13 Pro',
      previewColor: Color(0xFF373A3D),
      isPro: true,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 14',
      filterKey: 'iPhone 14',
      previewColor: Color(0xFF4A6B82),
      isPro: false,
      hasDynamicIsland: false,
    ),
    CategoryItem(
      label: 'iPhone 14 Pro',
      filterKey: 'iPhone 14 Pro',
      previewColor: Color(0xFF453C4F),
      isPro: true,
      hasDynamicIsland: true,
    ),
    CategoryItem(
      label: 'iPhone 15',
      filterKey: 'iPhone 15',
      previewColor: Color(0xFF282C34),
      isPro: false,
      hasDynamicIsland: true,
    ),
    CategoryItem(
      label: 'iPhone 15 Pro',
      filterKey: 'iPhone 15 Pro',
      previewColor: Color(0xFF7B776F),
      isPro: true,
      hasDynamicIsland: true,
    ),
    CategoryItem(
      label: 'iPhone 16 Basic',
      filterKey: 'iPhone 16',
      previewColor: Color(0xFF2C3E55),
      isPro: false,
      hasDynamicIsland: true,
    ),
  ];

  static const List<String> catalogFilterChips = [
    'Semua',
    'iPhone 11',
    'iPhone 12',
    'iPhone 13',
    'iPhone 14',
    'iPhone 15',
    'iPhone 16',
  ];

  static const List<PromoBannerItem> promoBanners = [
    PromoBannerItem(
      title: 'iPhone Second Berkualitas',
      subtitle: 'Harga Lebih Terjangkau, Kualitas Tetap Premium',
      ctaLabel: 'Belanja Sekarang',
      badgeText: 'TRIVASTORE • CERTIFIED',
      targetCategory: 'Semua',
      deviceColor: Color(0xFF3A3C40),
    ),
    PromoBannerItem(
      title: 'iPhone 15 Pro Titanium',
      subtitle: 'Battery Health 94%+ • Garansi Resmi 30 Hari Tukar Unit',
      ctaLabel: 'Lihat Koleksi Pro',
      badgeText: 'FLASH CURATED',
      targetCategory: 'iPhone 15',
      deviceColor: Color(0xFF7B776F),
    ),
    PromoBannerItem(
      title: 'Bayar Aman via Midtrans',
      subtitle: 'VA, QRIS, e-wallet & kartu kredit • Paket bisa dilacak real-time',
      ctaLabel: 'Cari Sekarang',
      badgeText: '100% ORIGINAL APPLE',
      targetCategory: 'iPhone 13',
      deviceColor: Color(0xFF243447),
    ),
  ];

  static const List<IPhoneProduct> products = [
    IPhoneProduct(
      id: 'ip13pro-128-blk',
      name: 'iPhone 13 Pro 128GB Black',
      series: 'iPhone 13 Pro',
      storageOptions: ['128GB', '256GB', '512GB'],
      defaultStorage: '128GB',
      colorName: 'Graphite',
      colorValue: Color(0xFF3A3C3E),
      availableColors: [
        IPhoneColorOption(name: 'Graphite', color: Color(0xFF3A3C3E)),
        IPhoneColorOption(name: 'Sierra Blue', color: Color(0xFF6B8BA4)),
        IPhoneColorOption(name: 'Silver', color: Color(0xFFDCDDE0)),
      ],
      grade: 'GRADE A',
      batteryHealth: 87,
      price: 6299000,
      rating: 4.9,
      soldLabel: '120+ Terjual',
      chipset: 'Apple A15 Bionic (5-core GPU)',
      displaySize: '6.1" Super Retina XDR 120Hz ProMotion',
      cameraSummary: 'Triple 12MP Pro Camera + LiDAR Scanner',
      conditionNote:
          'Ex iBox resmi, Face ID & True Tone aktif, bebas baret layar, lulus 32 titik QC TRIVASTORE.',
      isProModel: true,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip14-128-slv',
      name: 'iPhone 14 128GB Silver',
      series: 'iPhone 14',
      storageOptions: ['128GB', '256GB'],
      defaultStorage: '128GB',
      colorName: 'Silver',
      colorValue: Color(0xFFE5E6EA),
      availableColors: [
        IPhoneColorOption(name: 'Silver', color: Color(0xFFE5E6EA)),
        IPhoneColorOption(name: 'Midnight', color: Color(0xFF1F242D)),
        IPhoneColorOption(name: 'Blue', color: Color(0xFF7B9AB8)),
      ],
      grade: 'GRADE A',
      batteryHealth: 87,
      price: 7490000,
      rating: 4.9,
      soldLabel: '95+ Terjual',
      chipset: 'Apple A15 Bionic',
      displaySize: '6.1" Super Retina XDR OLED',
      cameraSummary: 'Dual 12MP Photonic Engine + Action Mode',
      conditionNote:
          'Unit mulus 98%, kamera jernih, iCloud bersih, lengkap dengan kabel USB-C to Lightning ori.',
      isProModel: false,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip14pro-256-prp',
      name: 'iPhone 14 Pro 256GB Deep Purple',
      series: 'iPhone 14 Pro',
      storageOptions: ['128GB', '256GB', '512GB'],
      defaultStorage: '256GB',
      colorName: 'Deep Purple',
      colorValue: Color(0xFF4B4258),
      availableColors: [
        IPhoneColorOption(name: 'Deep Purple', color: Color(0xFF4B4258)),
        IPhoneColorOption(name: 'Space Black', color: Color(0xFF232325)),
        IPhoneColorOption(name: 'Silver', color: Color(0xFFDCDDE0)),
      ],
      grade: 'GRADE A',
      batteryHealth: 91,
      price: 9850000,
      rating: 5.0,
      soldLabel: '80+ Terjual',
      chipset: 'Apple A16 Bionic',
      displaySize: '6.1" LTPO OLED Dynamic Island 120Hz',
      cameraSummary: '48MP Main ProRAW + 12MP Telephoto 3x',
      conditionNote:
          'Dynamic Island responsif, Always-On Display normal, bezel stainless mulus tanpa dent.',
      isProModel: true,
      hasDynamicIsland: true,
    ),
    IPhoneProduct(
      id: 'ip15-128-blk',
      name: 'iPhone 15 128GB Black',
      series: 'iPhone 15',
      storageOptions: ['128GB', '256GB'],
      defaultStorage: '128GB',
      colorName: 'Black',
      colorValue: Color(0xFF26272B),
      availableColors: [
        IPhoneColorOption(name: 'Black', color: Color(0xFF26272B)),
        IPhoneColorOption(name: 'Blue', color: Color(0xFFBFD0E0)),
        IPhoneColorOption(name: 'Pink', color: Color(0xFFEBD1D9)),
      ],
      grade: 'GRADE A',
      batteryHealth: 95,
      price: 9499000,
      rating: 4.9,
      soldLabel: '64+ Terjual',
      chipset: 'Apple A16 Bionic',
      displaySize: '6.1" Super Retina XDR Dynamic Island',
      cameraSummary: '48MP Main + 2x Optical Telephoto',
      conditionNote:
          'Port USB-C, Battery Cycle di bawah 120x, bodi matte glass mulus seperti baru.',
      isProModel: false,
      hasDynamicIsland: true,
    ),
    IPhoneProduct(
      id: 'ip15pro-256-nat',
      name: 'iPhone 15 Pro 256GB Natural Titanium',
      series: 'iPhone 15 Pro',
      storageOptions: ['128GB', '256GB', '512GB'],
      defaultStorage: '256GB',
      colorName: 'Natural Titanium',
      colorValue: Color(0xFF8C877E),
      availableColors: [
        IPhoneColorOption(name: 'Natural Titanium', color: Color(0xFF8C877E)),
        IPhoneColorOption(name: 'Black Titanium', color: Color(0xFF2C2C2E)),
        IPhoneColorOption(name: 'Blue Titanium', color: Color(0xFF2F3A4A)),
      ],
      grade: 'GRADE A',
      batteryHealth: 96,
      price: 13299000,
      rating: 5.0,
      soldLabel: '52+ Terjual',
      chipset: 'Apple A17 Pro (Hardware Ray Tracing)',
      displaySize: '6.1" ProMotion 120Hz Dynamic Island',
      cameraSummary: '48MP Pro + Log Video + Action Button',
      conditionNote:
          'Bodi Titanium grade aerospace sangat ringan, Action Button normal, garansi tukar 30 hari.',
      isProModel: true,
      hasDynamicIsland: true,
    ),
    IPhoneProduct(
      id: 'ip13-128-mid',
      name: 'iPhone 13 128GB Midnight',
      series: 'iPhone 13',
      storageOptions: ['128GB', '256GB'],
      defaultStorage: '128GB',
      colorName: 'Midnight',
      colorValue: Color(0xFF1D232B),
      availableColors: [
        IPhoneColorOption(name: 'Midnight', color: Color(0xFF1D232B)),
        IPhoneColorOption(name: 'Starlight', color: Color(0xFFF0ECE4)),
        IPhoneColorOption(name: 'Blue', color: Color(0xFF29527A)),
      ],
      grade: 'GRADE A',
      batteryHealth: 89,
      price: 5699000,
      rating: 4.8,
      soldLabel: '210+ Terjual',
      chipset: 'Apple A15 Bionic',
      displaySize: '6.1" Super Retina XDR OLED',
      cameraSummary: 'Dual 12MP Sensor-Shift OIS + Cinematic Mode',
      conditionNote:
          'Best-seller value terbaik! Semua fungsi 100% normal, layar bebas shadow, IMEI terdaftar.',
      isProModel: false,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip12pro-128-pac',
      name: 'iPhone 12 Pro 128GB Pacific Blue',
      series: 'iPhone 12 Pro',
      storageOptions: ['128GB', '256GB'],
      defaultStorage: '128GB',
      colorName: 'Pacific Blue',
      colorValue: Color(0xFF2D4654),
      availableColors: [
        IPhoneColorOption(name: 'Pacific Blue', color: Color(0xFF2D4654)),
        IPhoneColorOption(name: 'Graphite', color: Color(0xFF3B3C3E)),
      ],
      grade: 'GRADE B',
      batteryHealth: 85,
      price: 5150000,
      rating: 4.8,
      soldLabel: '140+ Terjual',
      chipset: 'Apple A14 Bionic',
      displaySize: '6.1" Super Retina XDR OLED',
      cameraSummary: 'Triple 12MP Pro Camera + LiDAR',
      conditionNote:
          'Grade B dengan micro-scratch halus di frame bawah, layar & kamera 100% mulus.',
      isProModel: true,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip12-128-blk',
      name: 'iPhone 12 128GB Black',
      series: 'iPhone 12',
      storageOptions: ['64GB', '128GB'],
      defaultStorage: '128GB',
      colorName: 'Black',
      colorValue: Color(0xFF1A1B1E),
      availableColors: [
        IPhoneColorOption(name: 'Black', color: Color(0xFF1A1B1E)),
        IPhoneColorOption(name: 'White', color: Color(0xFFF3F3F5)),
      ],
      grade: 'GRADE A',
      batteryHealth: 86,
      price: 4490000,
      rating: 4.8,
      soldLabel: '185+ Terjual',
      chipset: 'Apple A14 Bionic 5G',
      displaySize: '6.1" Super Retina XDR OLED',
      cameraSummary: 'Dual 12MP Wide + Ultra Wide Night Mode',
      conditionNote:
          'Ringan, OLED tajam, dukungan 5G aktif, cocok untuk daily driver budget 4 jutaan.',
      isProModel: false,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip11-128-blk',
      name: 'iPhone 11 128GB Black',
      series: 'iPhone 11',
      storageOptions: ['64GB', '128GB'],
      defaultStorage: '128GB',
      colorName: 'Black',
      colorValue: Color(0xFF1E1E20),
      availableColors: [
        IPhoneColorOption(name: 'Black', color: Color(0xFF1E1E20)),
        IPhoneColorOption(name: 'White', color: Color(0xFFF2F2F4)),
      ],
      grade: 'GRADE A',
      batteryHealth: 85,
      price: 3590000,
      rating: 4.7,
      soldLabel: '300+ Terjual',
      chipset: 'Apple A13 Bionic',
      displaySize: '6.1" Liquid Retina HD',
      cameraSummary: 'Dual 12MP Ultra Wide + 4K 60fps Video',
      conditionNote:
          'Pilihan entry-level paling hemat, Face ID lancar, sudah terpasang tempered glass.',
      isProModel: false,
      hasDynamicIsland: false,
    ),
    IPhoneProduct(
      id: 'ip16-128-ult',
      name: 'iPhone 16 Basic 128GB Ultramarine',
      series: 'iPhone 16 Basic',
      storageOptions: ['128GB', '256GB'],
      defaultStorage: '128GB',
      colorName: 'Ultramarine',
      colorValue: Color(0xFF3E5287),
      availableColors: [
        IPhoneColorOption(name: 'Ultramarine', color: Color(0xFF3E5287)),
        IPhoneColorOption(name: 'Black', color: Color(0xFF222326)),
        IPhoneColorOption(name: 'White', color: Color(0xFFF3F4F6)),
      ],
      grade: 'GRADE A',
      batteryHealth: 99,
      price: 12199000,
      rating: 5.0,
      soldLabel: '38+ Terjual',
      chipset: 'Apple A18 (Apple Intelligence Ready)',
      displaySize: '6.1" Super Retina XDR Dynamic Island',
      cameraSummary: '48MP Fusion Camera + Camera Control Button',
      conditionNote:
          'Like-new open box! Battery Health 99%, Camera Control & Action Button mulus sempurna.',
      isProModel: false,
      hasDynamicIsland: true,
    ),
  ];

  static List<CartItem> initialCartItems() {
    final ip14Silver = products.firstWhere((p) => p.id == 'ip14-128-slv');
    final ip13ProBlack = products.firstWhere((p) => p.id == 'ip13pro-128-blk');
    return [
      CartItem(
        id: 'cart-1',
        product: ip14Silver,
        selectedStorage: '128GB',
        selectedColorName: 'Silver',
        selectedColor: ip14Silver.colorValue,
        quantity: 1,
        isSelected: true,
      ),
      CartItem(
        id: 'cart-2',
        product: ip13ProBlack,
        selectedStorage: '128GB',
        selectedColorName: 'Graphite',
        selectedColor: ip13ProBlack.colorValue,
        quantity: 1,
        isSelected: true,
      ),
    ];
  }

  /// One shipped sample order so the tracking feature is visible in demo mode.
  static List<StoreOrder> demoOrders() {
    final ip13 = products.firstWhere((p) => p.id == 'ip13-128-mid');
    return [
      StoreOrder(
        id: 'TRV-88301',
        items: [
          CartItem(
            id: 'order-item-1',
            product: ip13,
            selectedStorage: ip13.defaultStorage,
            selectedColorName: ip13.colorName,
            selectedColor: ip13.colorValue,
          ),
        ],
        subtotal: ip13.price,
        tax: (ip13.price * 0.11).round(),
        serviceFee: 2000,
        shipping: const ShippingOption(
          courierCode: 'jne',
          courierName: 'Jalur Nugraha Ekakurir (JNE)',
          service: 'REG',
          description: 'Layanan Reguler',
          cost: 12000,
          etd: '2-3 hari',
        ),
        address: const ShippingAddress(
          recipient: 'Rdibuki',
          phone: '081234567890',
          street: 'Jl. Citarum No. 12',
          destination: ShippingDestination(
            id: 'demo-2',
            label: 'BANDUNG WETAN, CITARUM, BANDUNG, JAWA BARAT, 40115',
          ),
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        paymentStatus: PaymentStatus.paid,
        stage: OrderStage.shipped,
        paymentType: 'bank_transfer',
        awb: 'JNE0123456789',
      ),
    ];
  }

  static const List<NotificationItem> initialNotifications = [
    NotificationItem(
      id: 'notif-1',
      category: NotificationCategory.promo,
      title: 'Voucher Trade-In Rp 350.000 Tersedia',
      message:
          'Gunakan kode TRIVA350 untuk potongan langsung pembelian iPhone 14 Pro & 15 Series hingga akhir minggu ini.',
      timeAgo: '10 menit lalu',
      isUnread: true,
    ),
    NotificationItem(
      id: 'notif-2',
      category: NotificationCategory.transaksi,
      title: 'Pesanan #TRV-88412 Lolos QC 32 Titik',
      message:
          'Unit iPhone 13 Pro 128GB Graphite kamu telah lulus pengecekan Battery Health & Face ID. Siap dikemas!',
      timeAgo: '2 jam lalu',
      isUnread: true,
    ),
    NotificationItem(
      id: 'notif-3',
      category: NotificationCategory.info,
      title: 'Tips Merawat Battery Health iPhone Second',
      message:
          'Aktifkan Optimized Battery Charging di Pengaturan > Baterai untuk menjaga kesehatan baterai tetap di atas 85%.',
      timeAgo: 'Kemarin',
      isUnread: false,
    ),
    NotificationItem(
      id: 'notif-4',
      category: NotificationCategory.promo,
      title: 'Bayar Lebih Mudah dengan Midtrans',
      message:
          'Kini checkout bisa pakai Virtual Account, QRIS, GoPay, ShopeePay, hingga kartu kredit. Ongkir dihitung otomatis dan paket bisa dilacak langsung dari aplikasi.',
      timeAgo: '2 hari lalu',
      isUnread: false,
    ),
    NotificationItem(
      id: 'notif-5',
      category: NotificationCategory.transaksi,
      title: 'Pembayaran Berhasil Diverifikasi',
      message:
          'Invoice #TRV-88301 untuk iPhone 13 128GB Midnight telah dikonfirmasi. Terima kasih telah berbelanja di TRIVASTORE.',
      timeAgo: '4 hari lalu',
      isUnread: false,
    ),
  ];
}
