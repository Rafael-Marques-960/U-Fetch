import 'package:material_ui/material_ui.dart';

import 'idiomas/app_strings.dart';
import 'repositories/user_data_repository.dart';
import 'theme/app_theme.dart';

enum SampleNews {
  quantum(
    'sample-quantum',
    'Público',
    AppTheme.catTechnology,
    Icons.memory_outlined,
  ),
  exports(
    'sample-exports',
    'Jornal de Negócios',
    AppTheme.catBusiness,
    Icons.trending_up_rounded,
  ),
  football(
    'sample-football',
    'A Bola',
    AppTheme.catSports,
    Icons.emoji_events_outlined,
  );

  const SampleNews(this.id, this.sourceName, this.color, this.icon);

  final String id;
  final String sourceName;
  final Color color;
  final IconData icon;

  static SampleNews? byId(String id) =>
      values.where((sample) => sample.id == id).firstOrNull;

  FavoriteArticle article(AppStrings strings) {
    final (title, description, content, publishedAt) = switch (this) {
      quantum => (
        strings.sampleHeroTitle,
        strings.sampleHeroSummary,
        strings.sampleHeroBody,
        DateTime.utc(2026, 12, 7, 12),
      ),
      exports => (
        strings.sampleCard1Title,
        strings.sampleCard1Summary,
        strings.sampleCard1Body,
        DateTime.utc(2026, 12, 7, 11),
      ),
      football => (
        strings.sampleCard2Title,
        strings.sampleCard2Summary,
        strings.sampleCard2Body,
        DateTime.utc(2026, 12, 7, 10),
      ),
    };
    return FavoriteArticle(
      id: id,
      title: title,
      url: 'https://example.com/u-fetch/$id',
      description: description,
      content: content,
      sourceName: sourceName,
      publishedAt: publishedAt,
    );
  }
}
