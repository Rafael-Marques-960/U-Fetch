import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../idiomas/app_strings.dart';
import '../models/article.dart';

enum NewsApiErrorType {
  missingApiKey,
  dailyQuotaExceeded,
  unverifiedEmail,
  accessDenied,
  rateLimited,
  noInternet,
  serviceUnavailable,
  invalidResponse,
  unknown,
}

class NewsApiException implements Exception {
  const NewsApiException(this.type, [this.details]);

  final NewsApiErrorType type;
  final String? details;

  String localizedMessage(AppStrings strings) {
    switch (type) {
      case NewsApiErrorType.missingApiKey:
        return strings.errorMissingApiKey;
      case NewsApiErrorType.dailyQuotaExceeded:
        return strings.errorDailyQuotaExceeded;
      case NewsApiErrorType.unverifiedEmail:
        return strings.errorUnverifiedEmail;
      case NewsApiErrorType.accessDenied:
        return strings.errorAccessDenied;
      case NewsApiErrorType.rateLimited:
        return strings.errorRateLimited;
      case NewsApiErrorType.noInternet:
        return strings.errorNoInternet;
      case NewsApiErrorType.serviceUnavailable:
        return strings.errorServiceUnavailable;
      case NewsApiErrorType.invalidResponse:
        return strings.errorInvalidResponse;
      case NewsApiErrorType.unknown:
        return strings.errorUnknown;
    }
  }

  @override
  String toString() =>
      'NewsApiException($type${details != null ? ': $details' : ''})';
}

class _CacheEntry {
  const _CacheEntry(this.articles, this.timestamp, this.requestId);

  final List<Article> articles;
  final DateTime timestamp;
  final int requestId;
}

/// REST client for GNews v4 API.
///
/// Configure `GNEWS_API_KEY` in `.env` and run with:
/// `flutter run --dart-define-from-file=.env`
class NewsApiService {
  NewsApiService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? const String.fromEnvironment('GNEWS_API_KEY');

  static const _baseHost = 'gnews.io';
  static const _freePlanMax = 10;
  static const _timeout = Duration(seconds: 15);
  static const _cacheTtl = Duration(minutes: 5);

  final http.Client _client;
  final String _apiKey;
  final Map<String, _CacheEntry> _cache = {};
  int _requestSequence = 0;

  bool get hasApiKey =>
      _apiKey.trim().isNotEmpty && _apiKey.trim() != 'your_gnews_api_key_here';

  static String _articleLimit(int max) => max.clamp(1, _freePlanMax).toString();

  Future<List<Article>> fetchTopHeadlines({
    String category = 'general',
    String? language,
    int max = _freePlanMax,
    bool forceRefresh = false,
  }) {
    final queryParams = <String, String>{
      'category': category,
      'max': _articleLimit(max),
      if (language != null && language.isNotEmpty) 'lang': language,
    };

    return _fetchArticles(
      path: '/api/v4/top-headlines',
      queryParams: queryParams,
      category: category,
      language: language,
      forceRefresh: forceRefresh,
    );
  }

  Future<List<Article>> searchArticles({
    required String query,
    String? language,
    int max = _freePlanMax,
    bool forceRefresh = false,
  }) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return fetchTopHeadlines(
        language: language,
        max: max,
        forceRefresh: forceRefresh,
      );
    }

    final queryParams = <String, String>{
      'q': trimmedQuery,
      'max': _articleLimit(max),
      if (language != null && language.isNotEmpty) 'lang': language,
    };

    return _fetchArticles(
      path: '/api/v4/search',
      queryParams: queryParams,
      language: language,
      forceRefresh: forceRefresh,
    );
  }

  Future<List<Article>> _fetchArticles({
    required String path,
    required Map<String, String> queryParams,
    String? category,
    String? language,
    bool forceRefresh = false,
  }) async {
    if (!hasApiKey) {
      throw const NewsApiException(NewsApiErrorType.missingApiKey);
    }

    final cacheKey =
        '$path?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    if (!forceRefresh) {
      final cached = _cache[cacheKey];
      if (cached != null &&
          DateTime.now().difference(cached.timestamp) < _cacheTtl) {
        return cached.articles;
      }
    }

    final uri = Uri.https(_baseHost, path, {
      ...queryParams,
      'apikey': _apiKey.trim(),
    });

    final requestId = ++_requestSequence;
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on SocketException catch (e) {
      throw NewsApiException(NewsApiErrorType.noInternet, e.message);
    } on TimeoutException catch (e) {
      throw NewsApiException(NewsApiErrorType.noInternet, e.message);
    } on http.ClientException catch (e) {
      throw NewsApiException(NewsApiErrorType.noInternet, e.message);
    } catch (e) {
      throw NewsApiException(NewsApiErrorType.unknown, e.toString());
    }

    if (response.statusCode != 200) {
      final type = switch (response.statusCode) {
        401 => NewsApiErrorType.missingApiKey,
        403 => _forbiddenError(response),
        429 => NewsApiErrorType.rateLimited,
        _ => NewsApiErrorType.serviceUnavailable,
      };
      throw NewsApiException(type, 'HTTP ${response.statusCode}');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['articles'] is! List) {
        throw const NewsApiException(
          NewsApiErrorType.invalidResponse,
          'Missing articles array',
        );
      }

      final rawArticles = decoded['articles'] as List<dynamic>;
      final articles = rawArticles
          .whereType<Map<String, dynamic>>()
          .map(
            (item) =>
                Article.fromJson(item, category: category, language: language),
          )
          .where((article) => article.title.isNotEmpty)
          .toList(growable: false);

      // Only compare requests for the same endpoint and filters.
      final previous = _cache[cacheKey];
      if (previous == null || requestId > previous.requestId) {
        _cache[cacheKey] = _CacheEntry(articles, DateTime.now(), requestId);
      }
      return articles;
    } on NewsApiException {
      rethrow;
    } on FormatException catch (e) {
      throw NewsApiException(NewsApiErrorType.invalidResponse, e.message);
    } catch (e) {
      throw NewsApiException(NewsApiErrorType.invalidResponse, e.toString());
    }
  }

  // GNews uses HTTP 403 for both exhausted quotas and unverified accounts.
  static NewsApiErrorType _forbiddenError(http.Response response) {
    final message = utf8
        .decode(response.bodyBytes, allowMalformed: true)
        .toLowerCase();
    if (message.contains('quota') ||
        (message.contains('limit') &&
            (message.contains('daily') || message.contains('per day')))) {
      return NewsApiErrorType.dailyQuotaExceeded;
    }
    if (message.contains('verif') &&
        (message.contains('email') || message.contains('e-mail'))) {
      return NewsApiErrorType.unverifiedEmail;
    }
    return NewsApiErrorType.accessDenied;
  }

  void clearCache() => _cache.clear();
}
