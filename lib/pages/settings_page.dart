import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../services/supabase_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isSyncing = false;

  Future<void> _forceSync() async {
    setState(() {
      _isSyncing = true;
    });

    final updated = await SupabaseService.syncAllData(force: true);

    if (mounted) {
      setState(() {
        _isSyncing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated ? 'Data synced successfully from server!' : 'App is already up to date with the latest data.',
          ),
          backgroundColor: const Color(0xFF0F5A47),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF06382B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06382B),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        physics: const BouncingScrollPhysics(),
        children: [
          // Section 1: Arabic Font Size
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Arabic Font Size',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E4B3B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                // Live preview using Al Qalam Quran font
                Text(
                  'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: settings.arabicFontFamily,
                    fontSize: settings.arabicFontSize,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Slider Row (A+ on left, Slider in middle, A- on right)
                Row(
                  children: [
                    const Text(
                      'A+',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: const Color(0xFFD4AF37),
                          inactiveTrackColor: Colors.white24,
                          thumbColor: const Color(0xFFF1C40F),
                          overlayColor: const Color(0xFFD4AF37).withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                        ),
                        child: Slider(
                          value: settings.arabicFontSize,
                          min: 18.0,
                          max: 44.0,
                          onChanged: (val) {
                            settings.setArabicFontSize(val);
                          },
                        ),
                      ),
                    ),
                    const Text(
                      'A-',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  'px ${settings.arabicFontSize.toInt()}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 2: Arabic Font Style / Family
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Arabic Font Style',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0E4B3B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                // Al Qalam Quran (Default)
                InkWell(
                  onTap: () => settings.setArabicFontFamily('Al Qalam Quran'),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'القلم قرآن (IndoPak Calligraphy)',
                          style: TextStyle(
                            fontFamily: 'Al Qalam Quran',
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        Icon(
                          settings.arabicFontFamily == 'Al Qalam Quran'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: settings.arabicFontFamily == 'Al Qalam Quran'
                              ? const Color(0xFFD4AF37)
                              : Colors.white38,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: Colors.white12),

                // Muhammadi Quranic Font
                InkWell(
                  onTap: () => settings.setArabicFontFamily('MUHAMMADI QURANIC FONT'),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'محمدی قرآنک فونٹ (Muhammadi)',
                          style: TextStyle(
                            fontFamily: 'MUHAMMADI QURANIC FONT',
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                        Icon(
                          settings.arabicFontFamily == 'MUHAMMADI QURANIC FONT'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: settings.arabicFontFamily == 'MUHAMMADI QURANIC FONT'
                              ? const Color(0xFFD4AF37)
                              : Colors.white38,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 3: Content Language
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Content Language',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0E4B3B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                // English option
                InkWell(
                  onTap: () => settings.setContentLanguage('en'),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(),
                        Row(
                          children: [
                            const Text(
                              'English',
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              settings.contentLanguage == 'en'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: settings.contentLanguage == 'en'
                                  ? const Color(0xFFD4AF37)
                                  : Colors.white38,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: Colors.white12),

                // Urdu option
                InkWell(
                  onTap: () => settings.setContentLanguage('ur'),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(),
                        Row(
                          children: [
                            const Text(
                              '(اردو) Urdu',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              settings.contentLanguage == 'ur'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: settings.contentLanguage == 'ur'
                                  ? const Color(0xFFD4AF37)
                                  : Colors.white38,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section 4: Visibility Options
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Visibility Options',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0E4B3B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                // Show Translation toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Switch(
                        value: settings.showTranslation,
                        activeColor: const Color(0xFFF1C40F),
                        activeTrackColor: const Color(0xFFD4AF37).withOpacity(0.5),
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white24,
                        onChanged: (val) => settings.setShowTranslation(val),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Show Translation',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Display English translation below Arabic text',
                              textAlign: TextAlign.right,
                              style: TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.white12),

                // Show Advantages toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Switch(
                        value: settings.showAdvantages,
                        activeColor: const Color(0xFFF1C40F),
                        activeTrackColor: const Color(0xFFD4AF37).withOpacity(0.5),
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.white24,
                        onChanged: (val) => settings.setShowAdvantages(val),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Show Advantages',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Display \'Virtues\' tab/section',
                              textAlign: TextAlign.right,
                              style: TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 5: Data Sync / Force Update
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E4B3B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isSyncing ? null : _forceSync,
                  icon: _isSyncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.sync),
                  label: Text(_isSyncing ? 'Syncing...' : 'Sync Now'),
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'App Data Sync',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Version 2.2.9',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
