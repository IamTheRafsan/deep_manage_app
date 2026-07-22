abstract class ShopSettingsEvent {}

class LoadShopSettings extends ShopSettingsEvent {}

class SaveShopSettings extends ShopSettingsEvent {
  final Map<String, dynamic> data;
  SaveShopSettings(this.data);
}
