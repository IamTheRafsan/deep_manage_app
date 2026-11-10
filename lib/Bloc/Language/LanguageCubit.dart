import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Utility/NumberFormatter.dart';

/// Holds the app locale; persisted so the choice survives restarts.
class LanguageCubit extends Cubit<Locale> {
  static const _prefsKey = 'app_locale';

  LanguageCubit() : super(const Locale('bn')) {
    NumberFormatter.currentLocaleCode = 'bn';
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code == 'bn' || code == 'en') {
      NumberFormatter.currentLocaleCode = code!;
      emit(Locale(code));
    }
  }

  Future<void> setLocale(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, code);
    NumberFormatter.currentLocaleCode = code;
    emit(Locale(code));
  }

  void toggle() =>
      setLocale(state.languageCode == 'en' ? 'bn' : 'en');
}
