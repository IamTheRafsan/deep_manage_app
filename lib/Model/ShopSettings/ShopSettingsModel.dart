class ShopSettingsModel {
  final String? id;
  final String? shopName;
  final String? address;
  final String? contactNumber;
  final String? email;
  final String? currencySymbol;
  final String? logoUrl;

  ShopSettingsModel({
    this.id,
    this.shopName,
    this.address,
    this.contactNumber,
    this.email,
    this.currencySymbol,
    this.logoUrl,
  });

  factory ShopSettingsModel.fromJson(Map<String, dynamic> json) {
    return ShopSettingsModel(
      id: json['id']?.toString(),
      shopName: json['shopName']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      contactNumber: json['contactNumber']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      currencySymbol: json['currencySymbol']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'shopName': shopName,
      'address': address,
      'contactNumber': contactNumber,
      'email': email,
      'currencySymbol': currencySymbol,
      if (logoUrl != null) 'logoUrl': logoUrl,
    };
  }
}
