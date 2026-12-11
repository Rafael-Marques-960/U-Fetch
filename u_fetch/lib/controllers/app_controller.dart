import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/user_data_repository.dart';

enum FavoritesLoadState { initial, loading, ready, offline, error }

class AppController extends ChangeNotifier {
  AppController({this.repository});

  final UserDataRepository? repository;
  final _favoritesCache = FavoritesCache();
  final _favorites = <String, FavoriteArticle>{};
  final _pendingFavorites = <String>{};
  Future<void> _cacheWrite = Future.value();
  String? _favoritesUserId;
  FavoritesLoadState _favoritesLoadState = FavoritesLoadState.initial;
  bool _favoritesCacheFailed = false;
  bool _disposed = false;

  FavoritesLoadState get favoritesLoadState => _favoritesLoadState;
  bool get favoritesCacheFailed => _favoritesCacheFailed;
  List<FavoriteArticle> get favorites =>
      _favorites.values.toList().reversed.toList();

  bool isFavorite(String id) => _favorites.containsKey(id);
  bool isFavoritePending(String id) => _pendingFavorites.contains(id);

  Future<void> loadFavorites() async {
    final repository = this.repository;
    if (repository == null || _disposed || _pendingFavorites.isNotEmpty) {
      return;
    }
    final userId = repository.favoriteUserId;
    if (_favoritesLoadState == FavoritesLoadState.loading ||
        (_favoritesUserId == userId &&
            _favoritesLoadState == FavoritesLoadState.ready &&
            !_favoritesCacheFailed)) {
      return;
    }
    if (_favoritesUserId != userId) _favorites.clear();
    _favoritesUserId = userId;
    if (userId == null) {
      _favoritesLoadState = FavoritesLoadState.error;
      notifyListeners();
      return;
    }

    _favoritesLoadState = FavoritesLoadState.loading;
    notifyListeners();
    try {
      final articles = await repository.favorites();
      if (!_isCurrentUser(userId)) return;
      _replaceFavorites(articles);
      await _persistFavorites(userId);
      if (_isCurrentUser(userId)) {
        _favoritesLoadState = FavoritesLoadState.ready;
      }
    } catch (error) {
      if (_isCurrentUser(userId) && favoritesServiceUnavailable(error)) {
        await _loadCachedFavorites(userId);
      } else {
        _favorites.clear();
        _favoritesLoadState = FavoritesLoadState.error;
      }
    } finally {
      if (!_disposed) {
        if (!_isCurrentUser(userId)) {
          _favorites.clear();
          _favoritesLoadState = FavoritesLoadState.error;
        }
        notifyListeners();
      }
    }
  }

  bool _isCurrentUser(String userId) =>
      !_disposed && repository?.favoriteUserId == userId;

  void _replaceFavorites(List<FavoriteArticle> articles) {
    _favorites.clear();
    for (final article in articles.reversed) {
      _favorites[article.id] = article;
    }
  }

  Future<void> _loadCachedFavorites(String userId) async {
    List<FavoriteArticle>? articles;
    try {
      articles = await _favoritesCache.read(userId);
    } catch (_) {
      articles = null;
    }
    if (_isCurrentUser(userId)) {
      _replaceFavorites(articles ?? []);
      _favoritesLoadState = articles == null
          ? FavoritesLoadState.error
          : FavoritesLoadState.offline;
    }
  }

  Future<void> _persistFavorites(String userId) {
    final snapshot = favorites;
    _cacheWrite = _cacheWrite.then((_) async {
      try {
        _favoritesCacheFailed = !await _favoritesCache.write(userId, snapshot);
      } catch (_) {
        _favoritesCacheFailed = true;
      }
    });
    return _cacheWrite;
  }

  Future<bool> setFavorite(
    FavoriteArticle article, {
    required bool saved,
  }) async {
    final repository = this.repository;
    final userId = repository?.favoriteUserId;
    if (repository == null ||
        userId == null ||
        userId != _favoritesUserId ||
        _disposed ||
        _favoritesLoadState != FavoritesLoadState.ready ||
        isFavorite(article.id) == saved ||
        isFavoritePending(article.id)) {
      return false;
    }
    _pendingFavorites.add(article.id);
    notifyListeners();
    try {
      if (saved) {
        await repository.saveFavorite(article);
      } else {
        await repository.removeFavorite(article.id);
      }
      if (!_isCurrentUser(userId)) return false;
      if (saved) {
        _favorites[article.id] = article;
      } else {
        _favorites.remove(article.id);
      }
      await _persistFavorites(userId);
      return true;
    } catch (error) {
      if (_isCurrentUser(userId) && favoritesServiceUnavailable(error)) {
        _favoritesLoadState = FavoritesLoadState.offline;
      }
      rethrow;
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
    await _loadCloudLanguage(prefs);
  }

  Future<void> _loadCloudLanguage(SharedPreferences prefs) async {
    final repository = this.repository;
    if (repository == null || repository.favoriteUserId == null) return;
    final localeBefore = _locale;
    try {
      final code = await repository.language();
      if (_disposed || _locale != localeBefore) return;
      if (code == 'pt' || code == 'en') {
        _locale = Locale(code!);
        await prefs.setString(_localeStorageKey, code);
        if (!_disposed) notifyListeners();
      } else {
        await repository.saveLanguage(_locale.languageCode);
      }
    } catch (_) {
      return;
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    final code = newLocale.languageCode.toLowerCase() == 'pt' ? 'pt' : 'en';
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeStorageKey, code);
    try {
      await repository?.saveLanguage(code);
    } catch (_) {
      return;
    }
  }
}
