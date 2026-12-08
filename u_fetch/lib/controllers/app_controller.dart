import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/user_data_repository.dart';

enum FavoritesLoadState { initial, loading, ready, error }

class AppController extends ChangeNotifier {
  AppController({this.repository});

  final UserDataRepository? repository;
  final _favorites = <String, FavoriteArticle>{};
  final _pendingFavorites = <String>{};
  FavoritesLoadState _favoritesLoadState = FavoritesLoadState.initial;
  bool _disposed = false;

  FavoritesLoadState get favoritesLoadState => _favoritesLoadState;
  List<FavoriteArticle> get favorites =>
      _favorites.values.toList().reversed.toList();

  bool isFavorite(String id) => _favorites.containsKey(id);
  bool isFavoritePending(String id) => _pendingFavorites.contains(id);

  Future<void> loadFavorites() async {
    final repository = this.repository;
    if (repository == null ||
        _favoritesLoadState == FavoritesLoadState.loading ||
        _favoritesLoadState == FavoritesLoadState.ready) {
      return;
    }
    _favoritesLoadState = FavoritesLoadState.loading;
    notifyListeners();
    try {
      final articles = await repository.favorites();
      _favorites.addEntries(
        articles.reversed.map((article) => MapEntry(article.id, article)),
      );
      _favoritesLoadState = FavoritesLoadState.ready;
    } catch (_) {
      _favoritesLoadState = FavoritesLoadState.error;
    } finally {
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> setFavorite(
    FavoriteArticle article, {
    required bool saved,
  }) async {
    final repository = this.repository;
    if (repository == null ||
        _favoritesLoadState != FavoritesLoadState.ready ||
        isFavorite(article.id) == saved ||
        !_pendingFavorites.add(article.id)) {
      return false;
    }
    notifyListeners();
    try {
      if (saved) {
        await repository.saveFavorite(article);
        _favorites[article.id] = article;
      } else {
        await repository.removeFavorite(article.id);
        _favorites.remove(article.id);
      }
      return true;
    } finally {
      _pendingFavorites.remove(article.id);
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static const _localeStorageKey = 'u_fetch_locale_code';

  Locale _locale = const Locale('pt');
  bool _initialized = false;

  Locale get locale => _locale;
  bool get initialized => _initialized;

  Future<void> initialize({Locale? deviceLocale}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_localeStorageKey);
    if (savedCode == 'pt' || savedCode == 'en') {
      _locale = Locale(savedCode!);
    } else if (deviceLocale != null &&
        (deviceLocale.languageCode.toLowerCase() == 'pt' ||
            deviceLocale.languageCode.toLowerCase() == 'en')) {
      _locale = Locale(deviceLocale.languageCode.toLowerCase());
    } else {
      _locale = const Locale('en');
    }

    _initialized = true;
    if (!_disposed) notifyListeners();
  }

  Future<void> setLocale(Locale newLocale) async {
    final code = newLocale.languageCode.toLowerCase() == 'pt' ? 'pt' : 'en';
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeStorageKey, code);
  }
}
