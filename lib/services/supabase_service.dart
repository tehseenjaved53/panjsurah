import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/setting_model.dart';
import '../models/surah.dart';
import '../models/surah_detail.dart';
import 'local_storage_service.dart';

class SupabaseService {
  static const String supabaseUrl = 'https://awprsrluypqtsvoxagzv.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF3cHJzcmx1eXBxdHN2b3hhZ3p2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc4MTQ3NTIsImV4cCI6MjA4MzM5MDc1Mn0.WaxLfzbTMCnVWaXRWpQXgf8lZjwwcB06V7dHmIhtLYo';

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
    } catch (_) {
      // Already initialized or offline
    }
  }

  static Future<bool> syncAllData({bool force = false}) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final lastCheck = await LocalStorageService.getLastSyncCheckTime();
      final localSettings = await LocalStorageService.getSettings();
      final intervalDays = localSettings.syncIntervalDays > 0 ? localSettings.syncIntervalDays : 3;
      final intervalMs = intervalDays * 24 * 60 * 60 * 1000;

      if (!force && (now - lastCheck) < intervalMs) {
        return false;
      }

      // Step 1: Lightweight version check
      final settingsData = await client
          .from('setting')
          .select('*')
          .limit(1)
          .maybeSingle();

      if (settingsData == null) {
        return false;
      }

      final remoteSettings = SettingModel.fromJson(settingsData);
      final localVersion = await LocalStorageService.getLocalDataVersion();

      if (!force && remoteSettings.dataVersion <= localVersion) {
        await LocalStorageService.setLastSyncCheckTime(now);
        return false;
      }

      // Step 2: Full sync
      final panjsurahData = await client
          .from('panjsurah')
          .select('*')
          .eq('status', 'active')
          .order('order', ascending: true);

      final masnoonData = await client
          .from('masnoon_duain')
          .select('*')
          .eq('status', 'active')
          .order('order', ascending: true);

      final daroodData = await client
          .from('darood_shareef')
          .select('*')
          .eq('status', 'active')
          .order('order', ascending: true);

      // Chunked pagination for surah details
      final List<dynamic> allSurahDetails = [];
      int offset = 0;
      const int limit = 1000;
      bool hasMore = true;

      while (hasMore) {
        try {
          final chunk = await client
              .from('surah_detail')
              .select('*')
              .range(offset, offset + limit - 1);

          allSurahDetails.addAll(chunk);

          if (chunk.length < limit) {
            hasMore = false;
          } else {
            offset += limit;
          }
        } catch (_) {
          hasMore = false;
        }
      }

      // Save to local storage
      await LocalStorageService.saveSettings(remoteSettings);
      await LocalStorageService.savePanjsurah(
          (panjsurahData as List).map((e) => SurahModel.fromJson(e)).toList());
      await LocalStorageService.saveMasnoonDuain(
          (masnoonData as List).map((e) => SurahModel.fromJson(e)).toList());
      await LocalStorageService.saveDaroodShareef(
          (daroodData as List).map((e) => SurahModel.fromJson(e)).toList());
      await LocalStorageService.saveSurahDetails(
          allSurahDetails.map((e) => SurahDetailModel.fromJson(e)).toList());

      await LocalStorageService.setLocalDataVersion(remoteSettings.dataVersion);
      await LocalStorageService.setLastSyncCheckTime(now);

      return true;
    } catch (_) {
      // 402 or network error: return false gracefully
      return false;
    }
  }
}
