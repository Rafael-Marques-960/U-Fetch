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
      .order('id');

  String get _userId {
    final user = client.auth.currentUser;
    if (user == null) throw StateError('No signed-in user');
    return user.id;
  }

  Future<List<FavoriteArticle>> favorites() async {
    final rows = await client
        .from('favorites')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);
    return rows.map(FavoriteArticle.fromRow).toList();
  }

  Future<void> saveFavorite(FavoriteArticle article) async {
    await client.from('favorites').upsert({
      ...article.toRow(),
      'user_id': _userId,
    }, onConflict: 'user_id,article_id');
  }

  Future<void> removeFavorite(String articleId) async {
    await client
        .from('favorites')
        .delete()
        .eq('user_id', _userId)
        .eq('article_id', articleId);
  }

  Future<String?> language() async {
    final row = await client
        .from('user_settings')
        .select('language')
        .maybeSingle();
    return row?['language'] as String?;
  }

  Future<void> saveLanguage(String language) async {
    await client.from('user_settings').upsert({
      'user_id': client.auth.currentUser!.id,
      'language': language,
    });
  }
}
