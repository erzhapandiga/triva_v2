import '../config/app_config.dart';
import '../models/shipping.dart';
import 'backend_client.dart';

/// RajaOngkir (Komerce API v1) through the TRIVASTORE backend:
/// destination search, shipping cost and waybill tracking.
class ShippingService {
  ShippingService({BackendClient? client})
      : _client = client ?? BackendClient();

  final BackendClient _client;

  bool get isDemo => !AppConfig.hasBackend;

  Future<List<ShippingDestination>> searchDestinations(String query) async {
    final q = query.trim();
    if (q.length < 3) return const [];
    if (isDemo) return _demoDestinations(q);

    final json = await _client.get('/api/shipping/destinations', {'search': q});
    return ((json['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ShippingDestination.fromJson)
        .toList();
  }

  Future<List<ShippingOption>> calculateCost({
    required String destinationId,
    required int weightGram,
    required int itemValue,
  }) async {
    if (isDemo) return _demoCosts(weightGram);

    final json = await _client.post('/api/shipping/cost', {
      'destination': destinationId,
      'weight': weightGram,
      'courier': AppConfig.couriers,
      'item_value': itemValue,
    });
    final options = ((json['data'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ShippingOption.fromJson)
        .where((o) => o.cost > 0)
        .toList()
      ..sort((a, b) => a.cost.compareTo(b.cost));
    return options;
  }

  Future<TrackingResult> track({
    required String awb,
    required String courier,
  }) async {
    if (isDemo) return _demoTracking(awb.trim(), courier);

    final json = await _client.post('/api/shipping/track', {
      'awb': awb.trim(),
      'courier': courier,
    });
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw BackendException('Data resi tidak ditemukan.');
    }
    return TrackingResult.fromJson(data);
  }

  // ---------------------------------------------------------------- demo

  static const _demoAreas = [
    'GAMBIR, GAMBIR, JAKARTA PUSAT, DKI JAKARTA, 10110',
    'KEBAYORAN BARU, KEBAYORAN BARU, JAKARTA SELATAN, DKI JAKARTA, 12110',
    'BANDUNG WETAN, CITARUM, BANDUNG, JAWA BARAT, 40115',
    'GUBENG, AIRLANGGA, SURABAYA, JAWA TIMUR, 60286',
    'MEDAN BARU, PADANG BULAN, MEDAN, SUMATERA UTARA, 20155',
    'DEPOK, CATURTUNGGAL, SLEMAN, DI YOGYAKARTA, 55281',
    'DENPASAR SELATAN, SANUR, DENPASAR, BALI, 80228',
    'MAKASSAR, MARADEKAYA, MAKASSAR, SULAWESI SELATAN, 90141',
  ];

  Future<List<ShippingDestination>> _demoDestinations(String q) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final lower = q.toLowerCase();
    final matches = <ShippingDestination>[];
    for (var i = 0; i < _demoAreas.length; i++) {
      if (_demoAreas[i].toLowerCase().contains(lower)) {
        matches.add(ShippingDestination(id: 'demo-$i', label: _demoAreas[i]));
      }
    }
    return matches;
  }

  Future<List<ShippingOption>> _demoCosts(int weightGram) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final kg = (weightGram / 1000).ceil().clamp(1, 50);
    return [
      ShippingOption(
        courierCode: 'sicepat',
        courierName: 'SiCepat Express',
        service: 'REG',
        description: 'Reguler',
        cost: 11000 * kg,
        etd: '2-3 hari',
      ),
      ShippingOption(
        courierCode: 'jne',
        courierName: 'Jalur Nugraha Ekakurir (JNE)',
        service: 'REG',
        description: 'Layanan Reguler',
        cost: 12000 * kg,
        etd: '2-3 hari',
      ),
      ShippingOption(
        courierCode: 'jnt',
        courierName: 'J&T Express',
        service: 'EZ',
        description: 'Reguler',
        cost: 12500 * kg,
        etd: '2-3 hari',
      ),
      ShippingOption(
        courierCode: 'jne',
        courierName: 'Jalur Nugraha Ekakurir (JNE)',
        service: 'YES',
        description: 'Yakin Esok Sampai',
        cost: 24000 * kg,
        etd: '1 hari',
      ),
    ];
  }

  Future<TrackingResult> _demoTracking(String awb, String courier) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (awb.length < 6) {
      throw BackendException('Nomor resi tidak valid.');
    }
    return TrackingResult(
      awb: awb.toUpperCase(),
      courierName: AppConfig.trackingCouriers[courier] ?? courier.toUpperCase(),
      service: 'REG',
      status: 'ON PROCESS',
      delivered: false,
      shipper: 'TRIVASTORE',
      receiver: 'Pelanggan TRIVASTORE',
      origin: 'JAKARTA SELATAN',
      destination: 'BANDUNG',
      isDemo: true,
      events: const [
        TrackingEvent(
          description: 'Paket dibawa kurir menuju alamat penerima',
          dateTime: 'Hari ini, 09:12',
          location: 'BANDUNG',
        ),
        TrackingEvent(
          description: 'Paket tiba di gudang transit kota tujuan',
          dateTime: 'Kemarin, 22:40',
          location: 'BANDUNG HUB',
        ),
        TrackingEvent(
          description: 'Paket diberangkatkan dari gudang asal',
          dateTime: 'Kemarin, 14:05',
          location: 'JAKARTA GATEWAY',
        ),
        TrackingEvent(
          description: 'Paket diterima kurir dari TRIVASTORE',
          dateTime: 'Kemarin, 10:21',
          location: 'JAKARTA SELATAN',
        ),
      ],
    );
  }
}
