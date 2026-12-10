/// A RajaOngkir destination (subdistrict level) returned by the search API.
class ShippingDestination {
  const ShippingDestination({required this.id, required this.label});

  final String id;
  final String label;

  factory ShippingDestination.fromJson(Map<String, dynamic> json) =>
      ShippingDestination(
        id: '${json['id']}',
        label: '${json['label'] ?? ''}',
      );
}

/// One courier service with its price, from RajaOngkir's cost API.
class ShippingOption {
  const ShippingOption({
    required this.courierCode,
    required this.courierName,
    required this.service,
    required this.description,
    required this.cost,
    required this.etd,
  });

  final String courierCode;
  final String courierName;
  final String service;
  final String description;
  final int cost;
  final String etd;

  String get key => '$courierCode-$service';

  String get displayName => '${courierCode.toUpperCase()} $service';

  factory ShippingOption.fromJson(Map<String, dynamic> json) => ShippingOption(
        courierCode: '${json['courier_code'] ?? ''}',
        courierName: '${json['courier_name'] ?? ''}',
        service: '${json['service'] ?? ''}',
        description: '${json['description'] ?? ''}',
        cost: (json['cost'] as num?)?.round() ?? 0,
        etd: '${json['etd'] ?? '-'}',
      );
}

class TrackingEvent {
  const TrackingEvent({
    required this.description,
    required this.dateTime,
    required this.location,
  });

  final String description;
  final String dateTime;
  final String location;

  factory TrackingEvent.fromJson(Map<String, dynamic> json) => TrackingEvent(
        description: '${json['description'] ?? ''}',
        dateTime: '${json['date_time'] ?? ''}',
        location: '${json['location'] ?? ''}',
      );
}

/// Normalised waybill tracking result (backend maps RajaOngkir to this shape).
class TrackingResult {
  const TrackingResult({
    required this.awb,
    required this.courierName,
    required this.service,
    required this.status,
    required this.delivered,
    required this.shipper,
    required this.receiver,
    required this.origin,
    required this.destination,
    required this.events,
    this.podReceiver,
    this.isDemo = false,
  });

  final String awb;
  final String courierName;
  final String service;
  final String status;
  final bool delivered;
  final String shipper;
  final String receiver;
  final String origin;
  final String destination;
  final String? podReceiver;

  /// Newest first.
  final List<TrackingEvent> events;
  final bool isDemo;

  factory TrackingResult.fromJson(Map<String, dynamic> json) => TrackingResult(
        awb: '${json['awb'] ?? ''}',
        courierName: '${json['courier_name'] ?? ''}',
        service: '${json['service'] ?? ''}',
        status: '${json['status'] ?? ''}',
        delivered: json['delivered'] == true,
        shipper: '${json['shipper'] ?? ''}',
        receiver: '${json['receiver'] ?? ''}',
        origin: '${json['origin'] ?? ''}',
        destination: '${json['destination'] ?? ''}',
        podReceiver: json['pod_receiver'] as String?,
        events: ((json['events'] as List?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TrackingEvent.fromJson)
            .toList(),
      );
}
