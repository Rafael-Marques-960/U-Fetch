import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/user_data_repository.dart';

enum FavoritesLoadState { initial, loading, ready, offline, error }

class AppController extends ChangeNotifier {
  AppController({this._repository, this._connectRepository});

  final Future<UserDataRepository> Function()? _connectRepository;
  UserDataRepository? _repository;
  final _favoritesCache = FavoritesCache();
  final _favorites = <String, FavoriteArticle>{};
  final _pendingFavorites = <String>{};
  Future<void> _cacheWrite = Future.value();
  String? _favoritesUserId;
  FavoritesLoadState _favoritesLoadState = FavoritesLoadState.initial;
  bool _favoritesCacheFailed = false;
  bool _disposed = false;

  UserDataRepository? get repository => _repository;
  FavoritesLoadState get favoritesLoadState => _favoritesLoadState;
  bool get favoritesCacheFailed => _favoritesCacheFailed;
  List<FavoriteArticle> get favorites =>
      _favorites.values.toList().reversed.toList();

  bool isFavorite(String id) => _favorites.containsKey(id);
  bool isFavoritePending(String id) => _pendingFavorites.contains(id);

  void disconnectRepository() {
    if (_disposed || _repository == null) return;
    _repository = null;
    _favoritesUserId = null;
    _favorites.clear();
    _favoritesCacheFailed = false;
    _favoritesLoadState = FavoritesLoadState.error;
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    var repository = _repository;
    final connect = _connectRepository;
    if (_disposed ||
        _pendingFavorites.isNotEmpty ||
        (repository == null && connect == null)) {
      return;
    }
    var userId = repository?.favoriteUserId;
    if (_favoritesLoadState == FavoritesLoadState.loading ||
        (_favoritesUserId == userId &&
            _favoritesLoadState == FavoritesLoadState.ready &&
            !_favoritesCacheFailed)) {
      return;
    }
    _favoritesLoadState = FavoritesLoadState.loading;
    notifyListeners();
    try {
      if (repository == null) {
        final connected = await connect!();
        if (_disposed) return;
        userId = connected.favoriteUserId;
        if (userId == null) throw StateError('No signed-in user');
        repository = _repository = connected;
        notifyListeners();
        unawaited(_syncLanguage());
      }
      if (userId == null) throw StateError('No signed-in user');
      if (_favoritesUserId != userId) _favorites.clear();
      _favoritesUserId = userId;
      final articles = await repository.favorites();
      if (!_isCurrentUser(repository, userId)) return;
      _replaceFavorites(articles);
      await _persistFavorites(userId);
      if (_isCurrentUser(repository, userId)) {
        _favoritesLoadState = FavoritesLoadState.ready;
      }
    } catch (error) {
      if (_disposed || !identical(repository, _repository)) return;
      if (repository != null &&
          userId != null &&
          _isCurrentUser(repository, userId) &&
          favoritesServiceUnavailable(error)) {
        await _loadCachedFavorites(repository, userId);
      } else {
        _favorites.clear();
        _favoritesLoadState = FavoritesLoadState.error;
      }
    } finally {
      if (!_disposed && identical(repository, _repository)) {
        if (repository != null &&
            userId != null &&
            !_isCurrentUser(repository, userId)) {
          _favorites.clear();
          _favoritesLoadState = FavoritesLoadState.error;
        }
        notifyListeners();
      }
    }
  }

  bool _isCurrentUser(UserDataRepository repository, String userId) =>
      !_disposed &&
      identical(_repository, repository) &&
      repository.favoriteUserId == userId;

  void _replaceFavorites(List<FavoriteArticle> articles) {
    _favorites.clear();
    for (final article in articles.reversed) {
      _favorites[article.id] = article;
    }
  }

  Future<void> _loadCachedFavorites(
    UserDataRepository repository,
    String userId,
  ) async {
    List<FavoriteArticle>? articles;
    try {
      articles = await _favoritesCache.read(userId);
    } catch (_) {
      articles = null;
    }
    if (_isCurrentUser(repository, userId)) {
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
      if (!_isCurrentUser(repository, userId)) return false;
      if (saved) {
        _favorites[article.id] = article;
      } else {
        _favorites.remove(article.id);
      }
      await _persistFavorites(userId);
      return true;
    } catch (error) {
      if (_isCurrentUser(repository, userId) &&
          favoritesServiceUnavailable(error)) {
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
  static const _pendingLocaleKey = 'u_fetch_pending_locale_code';

  Locale _locale = const Locale('pt');
  bool _initialized = false;
  bool _localePending = false;
  int _localeRevision = 0;
  Future<void> _localeWrite = Future.value();
  Future<void> _localeSync = Future.value();

  Locale get locale => _locale;
  bool get initialized => _initialized;
  bool get localePending => _localePending;

  Future<void> initialize({Locale? deviceLocale}) async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    if (_localeRevision == 0) {
      final pendingCode = prefs.getString(_pendingLocaleKey);
      final savedCode = prefs.getString(_localeStorageKey);
      _localePending = _supportedLocale(pendingCode);
      final code = _localePending ? pendingCode : savedCode;
      final deviceCode = deviceLocale?.languageCode.toLowerCase();
      _locale = Locale(
        _supportedLocale(code)
            ? code!
            : _supportedLocale(deviceCode)
            ? deviceCode!
            : 'en',
      );
    }

    _initialized = true;
    notifyListeners();
    await _syncLanguage();
  }

  static bool _supportedLocale(String? code) => code == 'pt' || code == 'en';

  Future<void> retryLanguageSync() async {
    if (_repository == null) await loadFavorites();
    await _syncLanguage();
  }

  Future<void> _storeLocale(String code, {required bool pending}) {
    _localeWrite = _localeWrite
        .then((_) async {
          final prefs = await SharedPreferences.getInstance();
          if (pending) await prefs.setString(_pendingLocaleKey, code);
          await prefs.setString(_localeStorageKey, code);
          if (!pending) await prefs.remove(_pendingLocaleKey);
        })
        .catchError((Object _) {});
    return _localeWrite;
  }

  Future<void> _syncLanguage() {
    _localeSync = _localeSync
        .then((_) => _syncLanguageOnce())
        .catchError(
          (Object _) {}, // Keep a pending choice for the next attempt.
        );
    return _localeSync;
  }

  Future<void> _syncLanguageOnce() async {
    final repository = _repository;
    final userId = repository?.favoriteUserId;
    if (!_initialized || _disposed || repository == null || userId == null) {
      return;
    }

    final revision = _localeRevision;
    bool isCurrent() =>
        _isCurrentUser(repository, userId) && _localeRevision == revision;

    if (_localePending) {
      await _localeWrite;
      if (!isCurrent()) return;
      final code = _locale.languageCode;
      await repository.saveLanguage(code);
      if (!isCurrent()) return;
      _localePending = false;
      await _storeLocale(code, pending: false);
      if (isCurrent()) notifyListeners();
      return;
    }

    final code = await repository.language();
    if (!isCurrent()) return;
    if (_supportedLocale(code)) {
      _locale = Locale(code!);
      await _storeLocale(code, pending: false);
      if (isCurrent()) notifyListeners();
    } else {
      await repository.saveLanguage(_locale.languageCode);
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    if (_disposed) return;
    final code = newLocale.languageCode.toLowerCase() == 'pt' ? 'pt' : 'en';
    _locale = Locale(code);
    _localePending = true;
    _localeRevision++;
    final write = _storeLocale(code, pending: true);
    notifyListeners();
    await write;
    await _syncLanguage();
  }
}
