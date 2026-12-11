import '../repositories/user_data_repository.dart';

class GNewsArticle {
  static FavoriteArticle? tryParse(Map<String, dynamic> json) {
    final url = _webUrl(json['url']);
    final title = _text(json['title']);
    if (url == null || title == null) return null;

    final source = json['source'];
    String? sourceName;
    if (source is Map<String, dynamic>) {
      sourceName = _text(source['name']);
    }

    return FavoriteArticle(
      id: _text(json['id']) ?? url,
      title: title,
      url: url,
      description: _text(json['description']),
      content: _text(json['content']),
      imageUrl: _webUrl(json['image']),
      sourceName: sourceName,
      author: _text(json['author']),
      publishedAt: DateTime.tryParse(_text(json['publishedAt']) ?? ''),
    );
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static String? _webUrl(Object? value) {
    final text = _text(value);
    if (text == null) return null;

    final uri = Uri.tryParse(text);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return text;
  }
}
