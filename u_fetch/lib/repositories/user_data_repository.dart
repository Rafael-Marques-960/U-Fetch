import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteArticle {
  const FavoriteArticle({
    required this.id,
    required this.title,
    required this.url,
    this.description,
    this.content,
    this.imageUrl,
    this.sourceName,
    this.author,
    this.publishedAt,
  });

  final String id;
  final String title;
  final String url;
  final String? description, content, imageUrl, sourceName, author;
  final DateTime? publishedAt;

  Map<String, dynamic> toRow() => {
    'article_id': id,
    'title': title,
    'url': url,
    'description': description,
    'content': content,
    'image_url': imageUrl,
    'source_name': sourceName,
    'author': author,
    'published_at': publishedAt?.toUtc().toIso8601String(),
  };

  factory FavoriteArticle.fromRow(Map<String, dynamic> row) => FavoriteArticle(
    id: row['article_id'] as String,
    title: row['title'] as String,
    url: row['url'] as String,
    description: row['description'] as String?,
    content: row['content'] as String?,
    imageUrl: row['image_url'] as String?,
    sourceName: row['source_name'] as String?,
    author: row['author'] as String?,
    publishedAt: DateTime.tryParse(row['published_at'] as String? ?? ''),
  );
}

class UserDataRepository {
  UserDataRepository(this.client);
  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> categories() => client
      .from('categories')
      .select('id,slug,name_pt,name_en,icon')
      .order('id')
      .timeout(const Duration(seconds: 8));

  String? get favoriteUserId => client.auth.currentUser?.id;

  String get _userId {
    final userId = favoriteUserId;
    if (userId == null) throw StateError('No signed-in user');
    return userId;
  }

  Future<List<FavoriteArticle>> favorites() async {
    final rows = await client
        .from('favorites')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false)
        .retry(enabled: false)
        .timeout(const Duration(seconds: 8));
    return rows.map(FavoriteArticle.fromRow).toList();
  }

  Future<void> saveFavorite(FavoriteArticle article) async {
    final row = article.toRow();
    row['user_id'] = _userId;
    await client
        .from('favorites')
        .upsert(row, onConflict: 'user_id,article_id')
        .timeout(const Duration(seconds: 8));
  }

  Future<void> removeFavorite(String articleId) async {
    await client
        .from('favorites')
        .delete()
        .eq('user_id', _userId)
        .eq('article_id', articleId)
        .timeout(const Duration(seconds: 8));
  }

  Future<String?> language() async {
    final row = await client
        .from('user_settings')
        .select('language')
        .eq('user_id', _userId)
        .maybeSingle()
        .timeout(const Duration(seconds: 8));
    return row?['language'] as String?;
  }

  Future<void> saveLanguage(String language) async {
    await client
        .from('user_settings')
        .upsert({'user_id': _userId, 'language': language})
        .timeout(const Duration(seconds: 8));
  }
}

bool favoritesServiceUnavailable(Object error) {
  if (error is TimeoutException ||
      error is http.ClientException ||
      error is AuthRetryableFetchException) {
    return true;
  }
  if (error is PostgrestException) {
    return const {
      '500',
      '502',
      '503',
      '504',
      'PGRST000',
      'PGRST001',
      'PGRST002',
      'PGRST003',
    }.contains(error.code);
  }
  return false;
}

class FavoritesCache {
  static String _key(String userId) => 'u_fetch_favorites_v1_$userId';

  Future<List<FavoriteArticle>?> read(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_key(userId));
      if (stored == null) return null;
      final rows = jsonDecode(stored) as List<dynamic>;
      return rows
          .map((row) => FavoriteArticle.fromRow(row as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<bool> write(String userId, List<FavoriteArticle> articles) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(
      _key(userId),
      jsonEncode(articles.map((article) => article.toRow()).toList()),
    );
  }
}
