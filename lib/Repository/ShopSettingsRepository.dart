import 'package:deep_manage_app/Model/ShopSettings/ShopSettingsModel.dart';
import '../ApiService/ShopSettingsApi/ShopSettingsApi.dart';

class ShopSettingsRepository {
  final ShopSettingsApi shopSettingsApi;

  ShopSettingsRepository({required this.shopSettingsApi});

  Future<ShopSettingsModel> getShopSettings() =>
      shopSettingsApi.getShopSettings();

  Future<ShopSettingsModel> saveShopSettings(Map<String, dynamic> data) =>
      shopSettingsApi.saveShopSettings(data);
}
