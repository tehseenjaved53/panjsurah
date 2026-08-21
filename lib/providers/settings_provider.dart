import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  double _arabicFontSize = 28.0;
  String _arabicFontFamily = 'Al Qalam Quran';
  String _contentLanguage = 'ur';
  bool _showTranslation = true;
  bool _showAdvantages = true;

  double get arabicFontSize => _arabicFontSize;
  String get arabicFontFamily => _arabicFontFamily;
  String get contentLanguage => _contentLanguage;
  bool get showTranslation => _showTranslation;
  bool get showAdvantages => _showAdvantages;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _arabicFontSize = await LocalStorageService.getArabicFontSize();
    _arabicFontFamily = await LocalStorageService.getArabicFontFamily();
    _contentLanguage = await LocalStorageService.getContentLanguage();
    _showTranslation = await LocalStorageService.getShowTranslation();
    _showAdvantages = await LocalStorageService.getShowAdvantages();
    notifyListeners();
  }

  Future<void> setArabicFontSize(double size) async {
    _arabicFontSize = size;
    notifyListeners();
    await LocalStorageService.setArabicFontSize(size);
  }

  Future<void> setArabicFontFamily(String font) async {
    _arabicFontFamily = font;
    notifyListeners();
    await LocalStorageService.setArabicFontFamily(font);
  }

  Future<void> setContentLanguage(String lang) async {
    _contentLanguage = lang;
    notifyListeners();
    await LocalStorageService.setContentLanguage(lang);
  }

  Future<void> setShowTranslation(bool show) async {
    _showTranslation = show;
    notifyListeners();
    await LocalStorageService.setShowTranslation(show);
  }

  Future<void> setShowAdvantages(bool show) async {
    _showAdvantages = show;
    notifyListeners();
    await LocalStorageService.setShowAdvantages(show);
  }
}
