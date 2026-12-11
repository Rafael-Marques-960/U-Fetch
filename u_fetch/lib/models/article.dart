/// Represents a news article returned by GNews API (or persisted later in Supabase).
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    required this.sourceName,
    this.imageUrl,
    this.publishedAt,
    this.sourceUrl,
    this.author,
    this.category,
    this.language,
  });

  final String id;
  final String title;
  final String description;
  final String content;
  final String url;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String sourceName;
  final String? sourceUrl;
  final String? author;
  final String? category;
  final String? language;

  /// Canonical key used to identify/deduplicate an article (for favorites later).
  String get favoriteKey => url.isNotEmpty ? url : id;

  /// GNews free tier truncates article body with markers like `... [1234 chars]`.
  bool get hasPartialContent {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return true;
    final truncatedPattern = RegExp(r'\[\d+\s+chars\]\s*$');
    return truncatedPattern.hasMatch(trimmed) ||
        trimmed.endsWith('...') ||
        trimmed.endsWith('…');
  }

  /// Cleans the trailing `[1234 chars]` suffix if present for cleaner display.
  String get cleanContent {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return description;
    return trimmed.replaceFirst(RegExp(r'\s*\[\d+\s+chars\]\s*$'), '…');
  }

  factory Article.fromJson(
    Map<String, dynamic> json, {
    String? category,
    String? language,
  }) {
    final rawSource = json['source'];
    final sourceMap = rawSource is Map<String, dynamic> ? rawSource : null;

    final rawUrl = '${json['url'] ?? ''}'.trim();
    final rawId = '${json['id'] ?? json['article_id'] ?? ''}'.trim();
    final rawPublished =
        json['publishedAt'] ?? json['published_at'] ?? json['pubDate'];

    return Article(
      id: rawId.isNotEmpty ? rawId : rawUrl,
      title: '${json['title'] ?? ''}'.trim(),
      description: '${json['description'] ?? ''}'.trim(),
      content: '${json['content'] ?? ''}'.trim(),
      url: rawUrl,
      imageUrl: _nullableString(json['image'] ?? json['image_url']),
      publishedAt: rawPublished != null
          ? DateTime.tryParse('$rawPublished')?.toLocal()
          : null,
      sourceName: _nullableString(
            sourceMap?['name'] ?? json['source_name'] ?? json['sourceName'],
          ) ??
          'U-Fetch',
      sourceUrl: _nullableString(
        sourceMap?['url'] ?? json['source_url'] ?? json['sourceUrl'],
      ),
      author: _nullableString(json['author']),
      category: _nullableString(json['category']) ?? category,
      language: _nullableString(json['language'] ?? json['lang']) ?? language,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'url': url,
        'image_url': imageUrl,
        'published_at': publishedAt?.toUtc().toIso8601String(),
        'source_name': sourceName,
        'source_url': sourceUrl,
        'author': author,
        'category': category,
        'language': language,
      };

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty || text == 'null' ? null : text;
  }
}
