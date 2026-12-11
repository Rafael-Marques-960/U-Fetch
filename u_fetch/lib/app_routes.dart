import 'package:material_ui/material_ui.dart';

import 'controllers/app_controller.dart';
import 'models/article.dart';
import 'screens/article_detail_screen.dart';
import 'screens/news_list_screen.dart';
import 'widgets/app_shell.dart';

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
        final category = settings.arguments is String
            ? settings.arguments as String
            : 'all';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => NewsListScreen(
            controller: controller,
            initialCategory: category,
          ),
        );
      case articleDetail:
        final article = settings.arguments is Article
            ? settings.arguments as Article
            : null;
        if (article != null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ArticleDetailScreen(
              controller: controller,
              article: article,
            ),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AppShell(controller: controller),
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
