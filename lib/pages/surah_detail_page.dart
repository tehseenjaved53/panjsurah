import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/surah.dart';
import '../models/surah_detail.dart';
import '../providers/settings_provider.dart';
import '../services/local_storage_service.dart';
import '../widgets/banner_container.dart';
import 'drawer_list.dart';
import 'settings_page.dart';

class SurahDetailPage extends StatefulWidget {
  final SurahModel surah;

  const SurahDetailPage({
    Key? key,
    required this.surah,
  }) : super(key: key);

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  SurahDetailModel? _detail;
  bool _isLoading = true;
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2); // Default to Recitation tab
    _loadData();
  }

  Future<void> _loadData() async {
    final detail = await LocalStorageService.getSurahDetailById(widget.surah.id);
    final isFav = await LocalStorageService.isFavorite(widget.surah.id);
    if (mounted) {
      setState(() {
        _detail = detail;
        _isFav = isFav;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    await LocalStorageService.toggleFavorite(widget.surah.id);
    final fav = await LocalStorageService.isFavorite(widget.surah.id);
    if (mounted) {
      setState(() {
        _isFav = fav;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isFav ? 'Added to Favourites' : 'Removed from Favourites'),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFF0F5A47),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF06382B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF06382B),
        elevation: 0,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.menu, color: Colors.white, size: 24),
              onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
            ),
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.settings, color: Color(0xFFD4AF37), size: 22),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
            ),
            IconButton(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: Icon(
                _isFav ? Icons.favorite : Icons.favorite_border,
                color: _isFav ? const Color(0xFFFF5252) : Colors.white70,
                size: 22,
              ),
              onPressed: _toggleFavorite,
            ),
          ],
        ),
        leadingWidth: 108,
        title: Column(
          children: [
            Text(
              widget.surah.arabicName,
              style: TextStyle(
                fontFamily: settings.arabicFontFamily,
                color: const Color(0xFFD4AF37),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.surah.englishName,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD4AF37),
          indicatorWeight: 3,
          labelColor: const Color(0xFFD4AF37),
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Benefits'),
            Tab(text: 'Translation'),
            Tab(text: 'Recitation'),
          ],
        ),
      ),
      endDrawer: const DrawerList(),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF06382B)),
                      ),
                    )
                  : _detail == null
                      ? const Center(
                          child: Text(
                            'No details found for this item',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            // Tab 1: Benefits (فضائل)
                            _buildBenefitsTab(_detail!, settings),

                            // Tab 2: Translation (ترجمہ)
                            _buildTranslationTab(_detail!, settings),

                            // Tab 3: Recitation (تلاوت)
                            _buildRecitationTab(_detail!, settings),
                          ],
                        ),
            ),
            const BannerContainer(),
          ],
        ),
      ),
    );
  }

  // TAB 1: Benefits / Advantages
  Widget _buildBenefitsTab(SurahDetailModel detail, SettingsProvider settings) {
    final hasUrdu = detail.advantagesUr.isNotEmpty;
    final hasEnglish = detail.advantagesEn.isNotEmpty;

    if (!hasUrdu && !hasEnglish) {
      return const Center(
        child: Text(
          'No benefits/virtues recorded for this item.',
          style: TextStyle(color: Colors.grey, fontSize: 15),
        ),
      );
    }

    final text = settings.contentLanguage == 'en' && hasEnglish
        ? detail.advantagesEn
        : (hasUrdu ? detail.advantagesUr : detail.advantagesEn);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      physics: const BouncingScrollPhysics(),
      children: [
        // Star Icon Header
        Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF06382B),
            ),
            child: const Icon(
              Icons.star,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Virtues Title
        Center(
          child: Text(
            settings.contentLanguage == 'en'
                ? 'Virtues of ${widget.surah.englishName}'
                : '${widget.surah.arabicName} کے فضائل',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: settings.contentLanguage == 'en' ? null : settings.arabicFontFamily,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF06382B),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Body Text
        SelectableText(
          text,
          textAlign: settings.contentLanguage == 'en' ? TextAlign.left : TextAlign.right,
          style: TextStyle(
            fontSize: settings.arabicFontSize > 22 ? 18 : 16,
            height: 1.8,
            color: const Color(0xFF1C2833),
          ),
        ),
      ],
    );
  }

  // TAB 2: Translation
  Widget _buildTranslationTab(SurahDetailModel detail, SettingsProvider settings) {
    final arabicLines = detail.surahDetail.split('\n').where((s) => s.trim().isNotEmpty).toList();
    final transText = settings.contentLanguage == 'en'
        ? (detail.translationEn.isNotEmpty ? detail.translationEn : detail.translationUr)
        : (detail.translationUr.isNotEmpty ? detail.translationUr : detail.translationEn);

    final transLines = transText.split('\n').where((s) => s.trim().isNotEmpty).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      physics: const BouncingScrollPhysics(),
      itemCount: arabicLines.length,
      itemBuilder: (context, index) {
        final ar = arabicLines[index];
        final tr = index < transLines.length ? transLines[index] : '';

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FBFB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Arabic Line
              SelectableText(
                ar,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: settings.arabicFontFamily,
                  fontSize: settings.arabicFontSize * 0.85,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF06382B),
                  height: 1.9,
                ),
              ),
              if (settings.showTranslation && tr.isNotEmpty) ...[
                const Divider(height: 16),
                SelectableText(
                  tr,
                  textAlign: settings.contentLanguage == 'en' ? TextAlign.left : TextAlign.right,
                  textDirection: settings.contentLanguage == 'en' ? TextDirection.ltr : TextDirection.rtl,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.6,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // TAB 3: Recitation (تلاوت)
  Widget _buildRecitationTab(SurahDetailModel detail, SettingsProvider settings) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      physics: const BouncingScrollPhysics(),
      children: [
        // Bismillah Header
        Center(
          child: Text(
            'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: settings.arabicFontFamily,
              fontSize: settings.arabicFontSize * 0.95,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF06382B),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Divider(color: Colors.black12, thickness: 1),
        const SizedBox(height: 12),

        // Full Arabic Scripture with Tashkeel in authentic IndoPak Quranic calligraphy
        SelectableText(
          detail.surahDetail,
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: settings.arabicFontFamily,
            fontSize: settings.arabicFontSize,
            height: 2.2,
            color: const Color(0xFF142721),
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
