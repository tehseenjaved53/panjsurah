import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_state.dart';
import '../models/setting_model.dart';
import '../services/local_storage_service.dart';
import 'settings_page.dart';
import 'surah_listing_page.dart';

class DrawerList extends StatefulWidget {
  const DrawerList({Key? key}) : super(key: key);

  @override
  State<DrawerList> createState() => _DrawerListState();
}

class _DrawerListState extends State<DrawerList> {
  SettingModel? _settings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final s = await LocalStorageService.getSettings();
    if (mounted) {
      setState(() {
        _settings = s;
      });
    }
  }

  void _openCategory(AppCategory category, String title) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahListingPage(category: category, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF06382B),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white12)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0E4B3B),
                      border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFFD4AF37),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PanjSurah',
                          style: TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'پنج سورہ و مسنون دعائیں',
                          style: TextStyle(
                            fontFamily: 'serif',
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _buildDrawerItem(
                    icon: Icons.menu_book_rounded,
                    title: 'PanjSurah',
                    subtitle: 'پنج سورہ',
                    onTap: () => _openCategory(AppCategory.panjsurah, 'PanjSurah'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.format_list_bulleted_rounded,
                    title: 'Masnoon Duain',
                    subtitle: 'مسنون دعائیں',
                    onTap: () => _openCategory(AppCategory.masnoonDuain, 'Masnoon Duain'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.auto_awesome,
                    title: 'Darood Shareef',
                    subtitle: 'درود شریف',
                    onTap: () => _openCategory(AppCategory.daroodShareef, 'Darood Shareef'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.favorite,
                    title: 'Favourites',
                    subtitle: 'پسندیدہ',
                    onTap: () => _openCategory(AppCategory.favourites, 'Favourites'),
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  _buildDrawerItem(
                    icon: Icons.settings,
                    title: 'Settings',
                    subtitle: 'ترتیبات',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                  ),
                  if (_settings != null && _settings!.isVisible && _settings!.paymentLink.isNotEmpty)
                    _buildDrawerItem(
                      icon: Icons.card_giftcard,
                      title: _settings!.titleEn.isNotEmpty ? _settings!.titleEn : 'Support Us',
                      subtitle: _settings!.titleUr,
                      onTap: () async {
                        final uri = Uri.parse(_settings!.paymentLink);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                    ),
                ],
              ),
            ),

            // Footer info
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'PanjSurah v2.2.9',
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFD4AF37), size: 24),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              style: const TextStyle(fontFamily: 'serif', color: Colors.white60, fontSize: 13),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
      onTap: onTap,
    );
  }
}
