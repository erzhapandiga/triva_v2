class StoreVoucher {
  const StoreVoucher({
    required this.id,
    required this.title,
    required this.code,
    required this.discountLabel,
    required this.discountAmount,
    required this.description,
    required this.expiryLabel,
    required this.eligibleSeries,
  });

  final String id;
  final String title;
  final String code;
  final String discountLabel;
  final int discountAmount;
  final String description;
  final String expiryLabel;
  final List<String> eligibleSeries;

  bool isEligibleFor(String series) => eligibleSeries.contains(series);
}
