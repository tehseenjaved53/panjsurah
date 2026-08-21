import 'models/surah.dart';
import 'package:flutter/foundation.dart';

enum AppCategory {
  panjsurah,
  masnoonDuain,
  daroodShareef,
  favourites,
}

class PanjSurahAppState extends ChangeNotifier {
  AppCategory _currentCategory = AppCategory.panjsurah;
  SurahModel? _selectedSurah;

  AppCategory get currentCategory => _currentCategory;
  SurahModel? get selectedSurah => _selectedSurah;

  void setCategory(AppCategory category) {
    _currentCategory = category;
    notifyListeners();
  }

  void setSelectedSurah(SurahModel? surah) {
    _selectedSurah = surah;
    notifyListeners();
  }
}
