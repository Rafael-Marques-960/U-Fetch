import 'package:material_ui/material_ui.dart';

import 'controllers/app_controller.dart';
import 'idiomas/app_strings.dart';
import 'screens/article_detail_screen.dart';
import 'screens/news_list_screen.dart';
import 'repositories/user_data_repository.dart';
import 'sample_news.dart';
import 'services/news_api_service.dart';
import 'widgets/app_shell.dart';

class AppRoutes {
  static const String home = '/';
  static const String newsList = '/news-list';
  static const String articleDetail = '/article-detail';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    AppController controller,
    NewsApiService newsService,
  ) {
    switch (settings.name) {
      case newsList:
        final category = settings.arguments;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => NewsListScreen(
            controller: controller,
            service: newsService,
            initialCategory: category is String ? category : null,
          ),
        );
      case articleDetail:
        final arguments = settings.arguments;
        final article = arguments is FavoriteArticle
            ? arguments
            : SampleNews.quantum.article(AppStrings(controller.locale));
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              ArticleDetailScreen(controller: controller, article: article),
        );
      case home:
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              AppShell(controller: controller, service: newsService),
        );
    }
  }
}
