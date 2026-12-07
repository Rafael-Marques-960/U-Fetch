import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';

class NewsListScreen extends StatelessWidget {
  const NewsListScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final items = [
      SampleNewsItem(
        title: strings.sampleHeroTitle,
        summary: strings.sampleHeroSummary,
        meta: strings.sampleHeroMeta,
        categoryLabel: strings.catTech,
        categoryColor: AppTheme.catTechnology,
        icon: Icons.memory_outlined,
      ),
      SampleNewsItem(
        title: strings.sampleCard1Title,
        summary: strings.sampleCard1Summary,
        meta: strings.sampleCard1Meta,
        categoryLabel: strings.catBusiness,
        categoryColor: AppTheme.catBusiness,
        icon: Icons.trending_up_rounded,
      ),
      SampleNewsItem(
        title: strings.sampleCard2Title,
        summary: strings.sampleCard2Summary,
        meta: strings.sampleCard2Meta,
        categoryLabel: strings.catSports,
        categoryColor: AppTheme.catSports,
        icon: Icons.emoji_events_outlined,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navNewsList),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return SampleNewsCard(
            item: item,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.articleDetail,
              arguments: item,
            ),
          );
        },
      ),
    );
  }
}
