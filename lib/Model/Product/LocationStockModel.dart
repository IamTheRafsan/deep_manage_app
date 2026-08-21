class LocationStockModel {
  final String locationType;
  final String locationId;
  final String locationName;
  final double stock;

  LocationStockModel({
    required this.locationType,
    required this.locationId,
    required this.locationName,
    required this.stock,
  });

  factory LocationStockModel.fromJson(Map<String, dynamic> json) {
    return LocationStockModel(
      locationType: json['locationType'] ?? 'WAREHOUSE',
      locationId: json['locationId']?.toString() ?? '',
      locationName: json['locationName'] ?? '',
      stock: (json['stock'] ?? 0.0).toDouble(),
    );
  }
}
