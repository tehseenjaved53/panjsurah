import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_state.dart';
import '../models/setting_model.dart';
import '../services/local_storage_service.dart';
import '../widgets/banner_container.dart';
import 'drawer_list.dart';
import 'settings_page.dart';
import 'surah_listing_page.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahListingPage(
          category: category,
          title: title,
        ),
      ),
    );
  }

  void _openFeedbackDialog() {
    final title = _settings?.feedbackTitleUr ?? 'غلطی کی نشاندہی کریں';
    final desc = _settings?.feedbackTitleEn ?? 'Report a Mistake';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF06382B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              desc,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please email any mistakes or suggestions to:\nleadsoft53@gmail.com',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK', style: TextStyle(color: Color(0xFFD4AF37))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF06382B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06382B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            );
          },
        ),
        title: const Text(
          'PanjSurah',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: const DrawerList(),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              physics: const BouncingScrollPhysics(),
              children: [
                // 1. Panjsurah Card
                _buildCategoryCard(
                  title: 'Panjsurah',
                  urduSubtitle: 'پنج سورہ',
                  englishSubtitle: 'Famous Quranic Surahs',
                  icon: Icons.menu_book_rounded,
                  colors: [const Color(0xFF0F5A47), const Color(0xFF1E7B60)],
                  onTap: () => _openCategory(AppCategory.panjsurah, 'PanjSurah'),
                ),
                const SizedBox(height: 12),

                // 2. Masnoon Duain Card
                _buildCategoryCard(
                  title: 'Masnoon Duain',
                  urduSubtitle: 'مسنون دعائیں',
                  englishSubtitle: 'Daily Islamic supplications',
                  icon: Icons.format_list_bulleted_rounded,
                  colors: [const Color(0xFF1B4965), const Color(0xFF2B6088)],
                  onTap: () => _openCategory(AppCategory.masnoonDuain, 'Masnoon Duain'),
                ),
                const SizedBox(height: 12),

                // 3. Darood Shareef Card
                _buildCategoryCard(
                  title: 'Darood Shareef',
                  urduSubtitle: 'درود شریف',
                  englishSubtitle: 'Blessings upon the Prophet',
                  icon: Icons.auto_awesome,
                  colors: [const Color(0xFF5B2C6F), const Color(0xFF7D3C98)],
                  onTap: () => _openCategory(AppCategory.daroodShareef, 'Darood Shareef'),
                ),
                const SizedBox(height: 12),

                // 4. Favourites Card
                _buildCategoryCard(
                  title: 'Favourites',
                  urduSubtitle: 'پسندیدہ',
                  englishSubtitle: 'Your saved Duas and Surahs',
                  icon: Icons.favorite_rounded,
                  colors: [const Color(0xFF78281F), const Color(0xFF922B21)],
                  onTap: () => _openCategory(AppCategory.favourites, 'Favourites'),
                ),
                const SizedBox(height: 12),

                // 5. Feedback Card (conditional on settings or default hidden if setting says false)
                if (_settings?.isFeedbackVisible ?? false) ...[
                  _buildCategoryCard(
                    title: 'Feedback',
                    urduSubtitle: 'غلطی کی نشاندہی کریں',
                    englishSubtitle: 'Report a Mistake',
                    icon: Icons.feedback_outlined,
                    colors: [const Color(0xFF7D6608), const Color(0xFF9A7D0A)],
                    onTap: _openFeedbackDialog,
                  ),
                  const SizedBox(height: 12),
                ],

                // Optional Donation Card if enabled in settings
                if (_settings != null && _settings!.isVisible) ...[
                  _buildDonationCard(_settings!),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const BannerContainer(),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String urduSubtitle,
    required String englishSubtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.chevron_left,
              color: Colors.white70,
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    urduSubtitle,
                    style: const TextStyle(
                      fontFamily: 'Al Qalam Quran',
                      color: Color(0xFFD4AF37),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    englishSubtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: const Color(0xFFD4AF37),
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationCard(SettingModel s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F5A47),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.network(
                s.donationIconUrl,
                width: 40,
                height: 40,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.card_giftcard,
                  color: Color(0xFFD4AF37),
                  size: 36,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.titleUr.isNotEmpty ? s.titleUr : s.titleEn,
                      style: const TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      s.descriptionUr.isNotEmpty ? s.descriptionUr : s.descriptionEn,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (s.paymentLink.isNotEmpty) {
                final uri = Uri.parse(s.paymentLink);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              }
            },
            child: Text(
              s.buttonTextUr.isNotEmpty ? s.buttonTextUr : s.buttonTextEn,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
