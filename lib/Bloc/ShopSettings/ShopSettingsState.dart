import 'package:deep_manage_app/Model/ShopSettings/ShopSettingsModel.dart';

abstract class ShopSettingsState {}

class ShopSettingsInitial extends ShopSettingsState {}

class ShopSettingsLoading extends ShopSettingsState {}

class ShopSettingsLoaded extends ShopSettingsState {
  final ShopSettingsModel settings;
  ShopSettingsLoaded(this.settings);
}

class ShopSettingsSaving extends ShopSettingsState {}

class ShopSettingsSaved extends ShopSettingsState {}

class ShopSettingsError extends ShopSettingsState {
  final String message;
  ShopSettingsError(this.message);
}
