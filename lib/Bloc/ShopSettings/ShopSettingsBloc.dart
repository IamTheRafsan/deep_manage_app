import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/ShopSettingsRepository.dart';
import 'ShopSettingsEvent.dart';
import 'ShopSettingsState.dart';

class ShopSettingsBloc extends Bloc<ShopSettingsEvent, ShopSettingsState> {
  final ShopSettingsRepository shopSettingsRepository;

  ShopSettingsBloc({required this.shopSettingsRepository})
      : super(ShopSettingsInitial()) {
    on<LoadShopSettings>((event, emit) async {
      emit(ShopSettingsLoading());
      try {
        final settings = await shopSettingsRepository.getShopSettings();
        emit(ShopSettingsLoaded(settings));
      } catch (e) {
        emit(ShopSettingsError(e.toString()));
      }
    });

    on<SaveShopSettings>((event, emit) async {
      emit(ShopSettingsSaving());
      try {
        await shopSettingsRepository.saveShopSettings(event.data);
        emit(ShopSettingsSaved());
        final settings = await shopSettingsRepository.getShopSettings();
        emit(ShopSettingsLoaded(settings));
      } catch (e) {
        emit(ShopSettingsError(e.toString()));
      }
    });
  }
}
