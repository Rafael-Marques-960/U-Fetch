import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
  });

  final AppController controller;
  final ValueChanged<int> onSelectTab;

  void _toggleLanguage() {
    final isPt = controller.locale.languageCode.toLowerCase() == 'pt';
    controller.setLocale(Locale(isPt ? 'en' : 'pt'));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);

    final heroItem = SampleNewsItem(
      title: strings.sampleHeroTitle,
      summary: strings.sampleHeroSummary,
      meta: strings.sampleHeroMeta,
      categoryLabel: strings.catTech,
      categoryColor: AppTheme.catTechnology,
      icon: Icons.memory_outlined,
      isFeatured: true,
    );

    final recentItems = [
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
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.newspaper_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              strings.appTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: strings.seeAllNews,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.newsList),
            icon: const Icon(Icons.search, color: AppTheme.onSurface),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _toggleLanguage,
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  strings.langCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.featuredSection,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          _FeaturedHeroCard(
            item: heroItem,
            featuredPillLabel: strings.featuredPill,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.articleDetail,
              arguments: heroItem,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(21),
                  onTap: () => onSelectTab(1),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.grid_view_rounded,
                          size: 18,
                          color: AppTheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          strings.navCategories,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(21),
                  onTap: () => onSelectTab(2),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(21),
                      border: Border.all(color: AppTheme.outline),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.bookmark_outline,
                          size: 18,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          strings.navFavorites,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.recentSection,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.newsList),
                child: Text(strings.seeAllNews),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in recentItems) ...[
            SampleNewsCard(
              item: item,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.articleDetail,
                arguments: item,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _FeaturedHeroCard extends StatelessWidget {
  const _FeaturedHeroCard({
    required this.item,
    required this.featuredPillLabel,
    required this.onTap,
  });

  final SampleNewsItem item;
  final String featuredPillLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 84,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.primaryDark],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryBadge(
                      label: item.categoryLabel,
                      color: item.categoryColor,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.highlightAmber,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        featuredPillLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 22 / 16,
                  color: AppTheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.summary,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  height: 18 / 13,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.meta,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 44,
                    height: 36,
                    child: Icon(
                      Icons.bookmark_border,
                      size: 22,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
