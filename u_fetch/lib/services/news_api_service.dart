import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/gnews_article.dart';
import '../repositories/user_data_repository.dart';

typedef NewsQuery = ({String? category, String? language, String keywords});

enum NewsFailure implements Exception {
  missingKey,
  rejectedKey,
  tooManyRequests,
  dailyLimit,
  unverifiedEmail,
  accessDenied,
  network,
  unavailable,
}

class _CachedNews {
  _CachedNews(this.articles)
    : expiresAt = DateTime.now().add(const Duration(minutes: 5));

  final List<FavoriteArticle> articles;
  final DateTime expiresAt;
}

class NewsApiService {
  NewsApiService({
    http.Client? client,
    String? apiKey,
    this.minInterval = const Duration(seconds: 1),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _apiKey = (apiKey ?? _configuredApiKey()).trim();

  static String _configuredApiKey() {
    if (kIsWeb && !kDebugMode) return '';
    return const String.fromEnvironment('GNEWS_API_KEY');
  }

  final http.Client _client;
  final bool _ownsClient;
  final String _apiKey;
  final Duration minInterval;
  DateTime _nextRequestAt = DateTime.now();
  final _cache = <NewsQuery, _CachedNews>{};
  final _pending = <NewsQuery, Future<List<FavoriteArticle>>>{};

  Future<List<FavoriteArticle>> load(
    NewsQuery query, {
    bool refresh = false,
  }) async {
    final keywords = _formatKeywords(query.keywords);
    final normalizedQuery = (
      category: keywords.isEmpty ? query.category : null,
      language: query.language,
      keywords: keywords,
    );
    final pending = _pending[normalizedQuery];
    if (pending != null) return pending;

    final cached = _cache[normalizedQuery];
    if (!refresh &&
        cached != null &&
        cached.expiresAt.isAfter(DateTime.now())) {
      return cached.articles;
    }

    final request = _fetch(normalizedQuery);
    _pending[normalizedQuery] = request;
    try {
      final articles = await request;
      _cache.remove(normalizedQuery);
      if (_cache.length >= 32) _cache.remove(_cache.keys.first);
      _cache[normalizedQuery] = _CachedNews(articles);
      return articles;
    } finally {
      _pending.remove(normalizedQuery);
    }
  }

  static final _wordPattern = RegExp(r'^[\p{L}\p{N}]+$', unicode: true);

  static String _formatKeywords(String keywords) {
    final formatted = <String>[];
    for (final word in keywords.trim().split(RegExp(r'\s+'))) {
      final clean = word.replaceAll('"', '').replaceAll(r'\', '');
      if (clean.isEmpty) continue;

      if (_wordPattern.hasMatch(clean) &&
          !const {'AND', 'OR', 'NOT'}.contains(clean)) {
        formatted.add(clean);
      } else {
        formatted.add('"$clean"');
      }
    }
    return formatted.join(' ');
  }

  Future<List<FavoriteArticle>> _fetch(NewsQuery query) async {
    if (query.language == 'pt') {
      final portuguese = await _request(query, country: 'pt');
      if (portuguese.isNotEmpty) return portuguese;
    }
    return _request(query);
  }

  Future<List<FavoriteArticle>> _request(
    NewsQuery query, {
    String? country,
  }) async {
    if (_apiKey.isEmpty || _apiKey == 'your_gnews_api_key_here') {
      throw NewsFailure.missingKey;
    }

    final category = query.category;
    final isSearch = query.keywords.isNotEmpty;
    final endpoint = isSearch ? 'search' : 'top-headlines';
    final uri = Uri.https('gnews.io', '/api/v4/$endpoint', {
      if (!isSearch) 'category': category ?? 'general',
      'lang': ?query.language,
      'country': ?country,
      if (query.keywords.isNotEmpty) 'q': query.keywords,
      'max': '10',
      'nullable': 'description,content,image',
      if (kIsWeb) 'apikey': _apiKey,
    });

    await _waitTurn();
    try {
      final response = await _client
          .get(uri, headers: {if (!kIsWeb) 'X-Api-Key': _apiKey})
          .timeout(const Duration(seconds: 12));
      switch (response.statusCode) {
        case 400:
          if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(_apiKey)) {
            throw NewsFailure.rejectedKey;
          }
          throw NewsFailure.unavailable;
        case 401:
          throw NewsFailure.rejectedKey;
        case 403:
          throw _forbiddenFailure(response);
        case 429:
          throw NewsFailure.tooManyRequests;
        case 200:
          break;
        default:
          throw NewsFailure.unavailable;
      }

      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (result is! Map<String, dynamic> || result['articles'] is! List) {
        throw NewsFailure.unavailable;
      }
      final entries = result['articles'] as List;
      final articles = <String, FavoriteArticle>{};
      for (final entry in entries) {
        if (entry is! Map<String, dynamic>) continue;
        final article = GNewsArticle.tryParse(entry);
        if (article != null) articles.putIfAbsent(article.id, () => article);
      }
      if (entries.isNotEmpty && articles.isEmpty) throw NewsFailure.unavailable;
      return List.unmodifiable(articles.values);
    } on http.ClientException {
      throw NewsFailure.network;
    } on TimeoutException {
      throw NewsFailure.network;
    } on FormatException {
      throw NewsFailure.unavailable;
    }
  }

  static NewsFailure _forbiddenFailure(http.Response response) {
    final message = utf8
        .decode(response.bodyBytes, allowMalformed: true)
        .toLowerCase();
    if (message.contains('quota') ||
        (message.contains('limit') &&
            (message.contains('daily') || message.contains('per day')))) {
      return NewsFailure.dailyLimit;
    }
    if (message.contains('verif') &&
        (message.contains('email') || message.contains('e-mail'))) {
      return NewsFailure.unverifiedEmail;
    }
    return NewsFailure.accessDenied;
  }

  Future<void> _waitTurn() async {
    final now = DateTime.now();
    final start = _nextRequestAt.isAfter(now) ? _nextRequestAt : now;
    _nextRequestAt = start.add(minInterval);
    if (start.isAfter(now)) await Future.delayed(start.difference(now));
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
