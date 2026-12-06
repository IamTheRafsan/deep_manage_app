import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deep_manage_app/Model/ShopSettings/ShopSettingsModel.dart';
import 'package:deep_manage_app/Repository/ShopSettingsRepository.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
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
        if (settings.shopName != null && settings.shopName!.trim().isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('shopName', settings.shopName!.trim());
        }
        unawaited(OfflineDatabaseService.cacheObject(
            OfflineDatabaseService.shopSettings, settings.toJson()));
        emit(ShopSettingsLoaded(settings));
      } catch (e) {
        if (OfflineDatabaseService.canServeFromCache(e)) {
          final cached =
              await OfflineDatabaseService.getCachedObject(OfflineDatabaseService.shopSettings);
          if (cached != null) {
            emit(ShopSettingsLoaded(ShopSettingsModel.fromJson(cached)));
            return;
          }
        }
        emit(ShopSettingsError(e.toString()));
      }
    });

    on<SaveShopSettings>((event, emit) async {
      emit(ShopSettingsSaving());
      try {
        await shopSettingsRepository.saveShopSettings(event.data);
        emit(ShopSettingsSaved());
        final settings = await shopSettingsRepository.getShopSettings();
        if (settings.shopName != null && settings.shopName!.trim().isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('shopName', settings.shopName!.trim());
        }
        emit(ShopSettingsLoaded(settings));
      } catch (e) {
        emit(ShopSettingsError(e.toString()));
      }
    });
  }
}
