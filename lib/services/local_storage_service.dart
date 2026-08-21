import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/setting_model.dart';
import '../models/surah.dart';
import '../models/surah_detail.dart';

class LocalStorageService {
  static const String keyLastAppBuild = 'last_app_build_number';
  static const String keyLastSyncCheck = 'last_sync_check_date';
  static const String keyDataVersion = 'local_data_version';
  static const String keySettings = 'cached_settings';
  static const String keyPanjsurah = 'cached_panjsurah';
  static const String keyMasnoonDuain = 'cached_masnoon_duain';
  static const String keyDaroodShareef = 'cached_darood_shareef';
  static const String keySurahDetail = 'cached_surah_detail';
  static const String keyFavorites = 'favorite_ids';
  static const String keyArabicFontSize = 'arabic_font_size';
  static const String keyArabicFontFamily = 'arabic_font_family';
  static const String keyContentLanguage = 'content_language';
  static const String keyShowTranslation = 'show_translation';
  static const String keyShowAdvantages = 'show_advantages';

  static Future<void> loadDefaultsIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    
    String currentBuild = '1';
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      currentBuild = packageInfo.buildNumber;
    } catch (e) {
      // Fallback
    }

    final storedBuild = prefs.getString(keyLastAppBuild);
    final hasSettings = prefs.containsKey(keySettings);
    final hasPanjsurah = prefs.containsKey(keyPanjsurah);
    final hasMasnoon = prefs.containsKey(keyMasnoonDuain);
    final hasDarood = prefs.containsKey(keyDaroodShareef);

    bool shouldReload = storedBuild != currentBuild || !hasSettings || !hasPanjsurah || !hasMasnoon || !hasDarood;

    if (shouldReload) {
      try {
        final jsonString = await rootBundle.loadString('assets/data/bundle_data.json');
        final data = json.decode(jsonString);

        if (data['settings'] != null) {
          await prefs.setString(keySettings, json.encode(data['settings']));
        }
        if (data['panjsurah'] != null) {
          await prefs.setString(keyPanjsurah, json.encode(data['panjsurah']));
        }
        if (data['masnoon_duain'] != null) {
          await prefs.setString(keyMasnoonDuain, json.encode(data['masnoon_duain']));
        }
        if (data['darood_shareef'] != null) {
          await prefs.setString(keyDaroodShareef, json.encode(data['darood_shareef']));
        }
        if (data['surah_detail'] != null) {
          await prefs.setString(keySurahDetail, json.encode(data['surah_detail']));
        }
        if (data['settings'] != null && data['settings']['data_version'] != null) {
          final ver = data['settings']['data_version'];
          await prefs.setInt(keyDataVersion, ver is int ? ver : int.tryParse(ver.toString()) ?? 1);
        }

        await prefs.setString(keyLastAppBuild, currentBuild);
      } catch (e) {
        // Fallback gracefully
      }
    }
  }

  static Future<SettingModel> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keySettings);
    if (str != null) {
      try {
        return SettingModel.fromJson(json.decode(str));
      } catch (_) {}
    }
    return SettingModel.defaultSettings();
  }

  static Future<void> saveSettings(SettingModel settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keySettings, json.encode(settings.toJson()));
  }

  static Future<List<SurahModel>> getPanjsurah() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keyPanjsurah);
    if (str != null) {
      try {
        final List list = json.decode(str);
        return list.map((e) => SurahModel.fromJson(e)).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      } catch (_) {}
    }
    return [];
  }

  static Future<void> savePanjsurah(List<SurahModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyPanjsurah, json.encode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<SurahModel>> getMasnoonDuain() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keyMasnoonDuain);
    if (str != null) {
      try {
        final List list = json.decode(str);
        return list.map((e) => SurahModel.fromJson(e)).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      } catch (_) {}
    }
    return [];
  }

  static Future<void> saveMasnoonDuain(List<SurahModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyMasnoonDuain, json.encode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<SurahModel>> getDaroodShareef() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keyDaroodShareef);
    if (str != null) {
      try {
        final List list = json.decode(str);
        return list.map((e) => SurahModel.fromJson(e)).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      } catch (_) {}
    }
    return [];
  }

  static Future<void> saveDaroodShareef(List<SurahModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyDaroodShareef, json.encode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<SurahDetailModel>> getSurahDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(keySurahDetail);
    if (str != null) {
      try {
        final List list = json.decode(str);
        return list.map((e) => SurahDetailModel.fromJson(e)).toList();
      } catch (_) {}
    }
    return [];
  }

  static Future<void> saveSurahDetails(List<SurahDetailModel> details) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keySurahDetail, json.encode(details.map((e) => e.toJson()).toList()));
  }

  static Future<SurahDetailModel?> getSurahDetailById(int surahId) async {
    final details = await getSurahDetails();
    try {
      return details.firstWhere((d) => d.surahId == surahId);
    } catch (_) {
      return null;
    }
  }

  static Future<List<int>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(keyFavorites);
    if (list != null) {
      return list.map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toList();
    }
    return [];
  }

  static Future<bool> isFavorite(int surahId) async {
    final favs = await getFavorites();
    return favs.contains(surahId);
  }

  static Future<void> toggleFavorite(int surahId) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = await getFavorites();
    if (favs.contains(surahId)) {
      favs.remove(surahId);
    } else {
      favs.add(surahId);
    }
    await prefs.setStringList(keyFavorites, favs.map((e) => e.toString()).toList());
  }

  static Future<double> getArabicFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(keyArabicFontSize) ?? 28.0;
  }

  static Future<void> setArabicFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(keyArabicFontSize, size);
  }

  static Future<String> getArabicFontFamily() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyArabicFontFamily) ?? 'Al Qalam Quran';
  }

  static Future<void> setArabicFontFamily(String font) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyArabicFontFamily, font);
  }

  static Future<String> getContentLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyContentLanguage) ?? 'ur';
  }

  static Future<void> setContentLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyContentLanguage, lang);
  }

  static Future<bool> getShowTranslation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyShowTranslation) ?? true;
  }

  static Future<void> setShowTranslation(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyShowTranslation, show);
  }

  static Future<bool> getShowAdvantages() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyShowAdvantages) ?? true;
  }

  static Future<void> setShowAdvantages(bool show) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyShowAdvantages, show);
  }

  static Future<int> getLastSyncCheckTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyLastSyncCheck) ?? 0;
  }

  static Future<void> setLastSyncCheckTime(int ms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyLastSyncCheck, ms);
  }

  static Future<int> getLocalDataVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyDataVersion) ?? 1;
  }

  static Future<void> setLocalDataVersion(int version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyDataVersion, version);
  }
}
