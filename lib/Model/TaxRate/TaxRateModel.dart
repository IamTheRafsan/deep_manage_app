class TaxRateModel {
  final String id;
  final String name;
  final double rate;
  final bool deleted;
  final String? created_date;
  final String? created_time;

  TaxRateModel({
    required this.id,
    required this.name,
    required this.rate,
    this.deleted = false,
    this.created_date,
    this.created_time,
  });

  factory TaxRateModel.fromJson(Map<String, dynamic> json) {
    return TaxRateModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      rate: double.tryParse((json['rate'] ?? 0).toString()) ?? 0.0,
      deleted: json['deleted'] ?? false,
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rate': rate,
      'deleted': deleted,
    };
  }
}
