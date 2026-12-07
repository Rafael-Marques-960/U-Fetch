import 'package:material_ui/material_ui.dart';

import 'controllers/app_controller.dart';
import 'idiomas/app_strings.dart';
import 'screens/article_detail_screen.dart';
import 'screens/news_list_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';
import 'widgets/sample_news_card.dart';

class AppRoutes {
  static const String home = '/';
  static const String newsList = '/news-list';
  static const String articleDetail = '/article-detail';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    AppController controller,
  ) {
    switch (settings.name) {
      case newsList:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => NewsListScreen(controller: controller),
        );
      case articleDetail:
        final strings = AppStrings(controller.locale);
        final item = settings.arguments is SampleNewsItem
            ? settings.arguments as SampleNewsItem
            : SampleNewsItem(
                title: settings.arguments is String
                    ? settings.arguments as String
                    : strings.sampleHeroTitle,
                summary: strings.sampleHeroSummary,
                meta: strings.sampleHeroMeta,
                categoryLabel: strings.catTech,
                categoryColor: AppTheme.catTechnology,
                icon: Icons.memory_outlined,
              );
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ArticleDetailScreen(
            controller: controller,
            item: item,
          ),
        );
      case home:
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AppShell(controller: controller),
        );
    }
  }
}
