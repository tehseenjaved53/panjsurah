import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/surah.dart';
import '../services/local_storage_service.dart';
import '../widgets/banner_container.dart';
import 'drawer_list.dart';
import 'settings_page.dart';
import 'surah_detail_page.dart';

class SurahListingPage extends StatefulWidget {
  final AppCategory category;
  final String title;

  const SurahListingPage({
    Key? key,
    required this.category,
    required this.title,
  }) : super(key: key);

  @override
  State<SurahListingPage> createState() => _SurahListingPageState();
}

class _SurahListingPageState extends State<SurahListingPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<SurahModel> _items = [];
  List<SurahModel> _filteredItems = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    List<SurahModel> loaded = [];
    switch (widget.category) {
      case AppCategory.panjsurah:
        loaded = await LocalStorageService.getPanjsurah();
        break;
      case AppCategory.masnoonDuain:
        loaded = await LocalStorageService.getMasnoonDuain();
        break;
      case AppCategory.daroodShareef:
        loaded = await LocalStorageService.getDaroodShareef();
        break;
      case AppCategory.favourites:
        final favIds = await LocalStorageService.getFavorites();
        final allPanj = await LocalStorageService.getPanjsurah();
        final allMasnoon = await LocalStorageService.getMasnoonDuain();
        final allDarood = await LocalStorageService.getDaroodShareef();
        final all = [...allPanj, ...allMasnoon, ...allDarood];
        loaded = all.where((s) => favIds.contains(s.id)).toList();
        break;
    }

    if (mounted) {
      setState(() {
        _items = loaded;
        _filteredItems = loaded;
        _isLoading = false;
      });
    }
  }

  void _filterItems(String query) {
    setState(() {
      _searchQuery = query;
      if (query.trim().isEmpty) {
        _filteredItems = _items;
      } else {
        final q = query.toLowerCase();
        _filteredItems = _items.where((item) {
          return item.englishName.toLowerCase().contains(q) ||
              item.arabicName.contains(query);
        }).toList();
      }
    });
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
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: const DrawerList(),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterItems,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by Arabic or English name...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white70),
                          onPressed: () {
                            _searchController.clear();
                            _filterItems('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ),

          // Items List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                    ),
                  )
                : _filteredItems.isEmpty
                    ? Center(
                        child: Text(
                          _searchQuery.isNotEmpty
                              ? 'No results found for "$_searchQuery"'
                              : widget.category == AppCategory.favourites
                                  ? 'No favourites added yet'
                                  : 'No items available',
                          style: const TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = _filteredItems[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildSurahCard(item, index + 1),
                          );
                        },
                      ),
          ),
          const BannerContainer(),
        ],
      ),
    );
  }

  Widget _buildSurahCard(SurahModel item, int indexNumber) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SurahDetailPage(surah: item),
          ),
        ).then((_) {
          if (widget.category == AppCategory.favourites) {
            _loadItems();
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Circular Order Badge on the left
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF142721),
                border: Border.all(color: const Color(0xFFD4AF37), width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '$indexNumber',
                style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Arabic & English Titles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.arabicName,
                    style: const TextStyle(
                      fontFamily: 'Al Qalam Quran',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.englishName,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
