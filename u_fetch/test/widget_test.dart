import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:u_fetch/app_routes.dart';
import 'package:u_fetch/controllers/app_controller.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/repositories/user_data_repository.dart';
import 'package:u_fetch/screens/article_detail_screen.dart';
import 'package:u_fetch/screens/categories_screen.dart';
import 'package:u_fetch/screens/news_list_screen.dart';
import 'package:u_fetch/services/news_api_service.dart';
import 'package:u_fetch/widgets/sample_news_card.dart';

void main() {
  testWidgets('GNews opens even if cloud connection fails', (tester) async {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'pt'});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _TestRepository();
    var connects = 0;
    final controller = AppController(
      connectRepository: () async {
        if (++connects == 1) throw StateError('Supabase unavailable');
        return repository;
      },
    );
    addTearDown(controller.dispose);
    final client = MockClient(
      (_) async => http.Response(
        '{"articles":[{"title":"Test headline","url":"https://news.test/story"}]}',
        200,
      ),
    );
    addTearDown(client.close);
    final newsService = NewsApiService(
      client: client,
      apiKey: 'test-key',
      minInterval: Duration.zero,
    );

    await tester.pumpWidget(
      UFetchApp(controller: controller, newsService: newsService),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test headline'), findsOneWidget);
    await tester.tap(find.byTooltip('Ver lista de notícias'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsListScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Categorias'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesScreen), findsOneWidget);
    final categories = find.byType(CategoriesScreen);
    await tester.tap(
      find.descendant(of: categories, matching: find.text('Tentar novamente')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ciência'), findsOneWidget);
    expect(connects, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Categories retry works in compact landscape at 200 percent', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'pt'});
    tester.view.physicalSize = const Size(568, 320);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    var connects = 0;
    final controller = AppController(
      connectRepository: () async {
        if (++connects == 1) throw StateError('Supabase unavailable');
        return _TestRepository();
      },
    );
    addTearDown(controller.dispose);
    final client = MockClient(
      (_) async => http.Response('{"articles":[]}', 200),
    );
    addTearDown(client.close);
    await tester.pumpWidget(
      UFetchApp(
        controller: controller,
        newsService: NewsApiService(
          client: client,
          apiKey: 'test-key',
          minInterval: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Categorias'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final retry = find.descendant(
      of: find.byType(CategoriesScreen),
      matching: find.text('Tentar novamente'),
    );
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(retry.hitTestable(), findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(connects, 2);
    expect(find.textContaining('2 categorias disponíveis'), findsOneWidget);
    expect(retry, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Navigation, language and persisted favorites', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    final launches = <MethodCall>[];
    var launchSucceeded = false;
    messenger.setMockMethodCallHandler(launcher, (call) async {
      launches.add(call);
      return launchSucceeded;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));

    final repository = _TestRepository();
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      if (request.url.queryParameters['q'] == 'inexistente') {
        return http.Response('{"articles":[]}', 200);
      }
      return http.Response(
        jsonEncode({
          'articles': [
            {
              'id': 'gnews-test-article',
              'title': 'Notícia recebida do GNews',
              'url': 'https://news.test/article',
              'description': 'Resumo recebido da API.',
              'content': 'Conteúdo recebido da API... [4219 chars]',
              'image': 'https://news.test/unavailable.jpg',
              'source': {'name': 'Jornal de teste'},
              'author': 'Maria',
              'publishedAt': '2026-12-07T10:00:00Z',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final newsService = NewsApiService(
      client: client,
      apiKey: 'test-key',
      minInterval: Duration.zero,
    );
    addTearDown(client.close);
    await tester.pumpWidget(
      UFetchApp(repository: repository, newsService: newsService),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('U-Fetch'), findsOneWidget);

    // Toggle language from EN to PT via TopAppBar pill.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('PT'), findsOneWidget);
    expect(find.text('Em destaque'), findsOneWidget);
    expect(repository.savedLanguage, 'pt');
    expect(find.text('Notícia recebida do GNews'), findsOneWidget);
    expect(requests.last.queryParameters['category'], 'general');
    expect(requests.last.queryParameters['lang'], 'pt');

    // Navigate from Home -> News List -> Article Detail -> Back to List.
    await tester.tap(find.byTooltip('Ver lista de notícias'));
    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tecnologia'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'PT'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chips');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests.last.path, '/api/v4/search');
    expect(requests.last.queryParameters, isNot(contains('category')));
    expect(requests.last.queryParameters['lang'], 'pt');
    expect(requests.last.queryParameters['country'], 'pt');
    expect(requests.last.queryParameters['q'], 'chips');
    expect(find.text('1 resultado encontrado'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Sem resultados encontrados'), findsOneWidget);
    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Notícias'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);

    final requestCount = requests.length;
    await tester.drag(find.byType(RefreshIndicator), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(requests, hasLength(requestCount + 1));

    await tester.tap(find.text('Notícia recebida do GNews'));
    await tester.pumpAndSettle();
    expect(find.text('Notícia'), findsOneWidget);
    expect(find.text('Conteúdo recebido da API…'), findsOneWidget);
    expect(find.textContaining('Jornal de teste · Por Maria'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(ArticleDetailScreen),
        matching: find.byIcon(Icons.newspaper_outlined),
      ),
      findsOneWidget,
    );
    final openOriginal = find.text('Abrir notícia original');
    await tester.ensureVisible(openOriginal);
    await tester.tap(openOriginal);
    await tester.pumpAndSettle();
    expect(
      find.text('Não foi possível abrir a notícia original.'),
      findsOneWidget,
    );
    expect(launches.single.method, 'launch');
    expect(launches.single.arguments['url'], 'https://news.test/article');
    expect(launches.single.arguments['useWebView'], false);
    ScaffoldMessenger.of(tester.element(openOriginal)).hideCurrentSnackBar();
    await tester.pumpAndSettle();
    launchSucceeded = true;
    await tester.tap(openOriginal);
    await tester.pumpAndSettle();
    expect(launches, hasLength(2));
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.byTooltip('Guardar nos favoritos').last);
    await tester.pumpAndSettle();
    expect(repository.articles.keys, ['gnews-test-article']);
    expect(repository.articles.values.single.sourceName, 'Jornal de teste');
    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));

    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Notícias'), findsOneWidget);

    // Return to Home shell via AppBar back button.
    expect(
      find.descendant(
        of: find.byType(NewsListScreen),
        matching: find.byTooltip('Remover dos favoritos'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Visit Categories, Favorites, and Settings tabs via NavigationBar.
    final navBar = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.grid_view_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Categorias'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.bookmark_outline),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Favoritos'), findsWidgets);
    expect(find.text('Guardados na nuvem'), findsOneWidget);

    // Re-create the app, loading the saved snapshot from the same repository.
    await tester.pumpWidget(
      UFetchApp(key: const ValueKey('reloaded'), repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PT'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.bookmark_outline),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notícia recebida do GNews'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleDetailScreen), findsOneWidget);
    expect(find.text('Conteúdo recebido da API…'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    expect(repository.articles, isEmpty);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.settings_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('App language'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.grid_view_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('2 categories available · synced in the cloud'),
      findsOneWidget,
    );
    await tester.tap(find.text('Science'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Science'), findsOneWidget);
  });

  testWidgets('Category route, landscape selection and retry', (tester) async {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'en'});
    tester.view.physicalSize = const Size(1024, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final requests = <Uri>[];
    var online = false;
    final client = MockClient((request) async {
      requests.add(request.url);
      if (!online) throw http.ClientException('offline');
      return http.Response(
        jsonEncode({
          'articles': [
            for (var index = 1; index <= 2; index++)
              {
                'title': 'Science headline $index',
                'url': 'https://news.test/article/$index',
                'content': 'Science content $index',
              },
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      UFetchApp(
        repository: _TestRepository(),
        newsService: NewsApiService(
          client: client,
          apiKey: 'test-key',
          minInterval: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed<void>(AppRoutes.newsList, arguments: 'science');
    await tester.pumpAndSettle();
    expect(requests.last.queryParameters['category'], 'science');
    expect(find.widgetWithText(AppBar, 'Science'), findsOneWidget);
    expect(
      find.text('Could not reach GNews. Check your connection.'),
      findsOneWidget,
    );
    online = true;
    await tester.tap(find.byTooltip('Refresh news'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleContent), findsOneWidget);
    final detail = find.byType(ArticleContent);
    final secondHeadline = find.text('Science headline 2');
    await tester.tap(secondHeadline);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: detail, matching: secondHeadline),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Compact landscape navigation works at 200 percent text size', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'pt'});
    tester.view.physicalSize = const Size(800, 320);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final client = MockClient(
      (_) async => http.Response(
        '{"articles":[{"title":"Test headline","url":"https://news.test/story"}]}',
        200,
      ),
    );
    addTearDown(client.close);
    await tester.pumpWidget(
      UFetchApp(
        repository: _TestRepository(),
        newsService: NewsApiService(
          client: client,
          apiKey: 'test-key',
          minInterval: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final settings = find.descendant(
      of: find.byType(NavigationRail),
      matching: find.text('Definições'),
    );
    await tester.ensureVisible(settings);
    await tester.pumpAndSettle();
    expect(settings.hitTestable(), findsOneWidget);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.text('Idioma da aplicação'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(320, 720);
    await tester.pumpAndSettle();
    expect(find.text('Idioma da aplicação'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('News list stays usable in landscape with the keyboard open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    final client = MockClient((request) async {
      final title = request.url.queryParameters['q'] ?? 'Headline';
      return http.Response(
        '{"articles":[{"title":"$title","url":"https://news.test/a"}]}',
        200,
      );
    });
    addTearDown(client.close);
    final service = NewsApiService(
      client: client,
      apiKey: 'test-key',
      minInterval: Duration.zero,
    );
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'pt'});
    await tester.pumpWidget(UFetchApp(newsService: service));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ver lista de notícias'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Coimbra');
    tester.view.physicalSize = const Size(800, 360);
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    final result = find.widgetWithText(SampleNewsCard, 'Coimbra');
    await tester.ensureVisible(result);
    await tester.pumpAndSettle();
    expect(result.hitTestable(), findsOneWidget);
    expect(find.byType(ArticleContent), findsNothing);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(find.byType(ArticleDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _TestRepository implements UserDataRepository {
  final articles = <String, FavoriteArticle>{};

  @override
  String get favoriteUserId => 'test-user';

  @override
  Future<List<FavoriteArticle>> favorites() async => articles.values.toList();

  @override
  Future<void> saveFavorite(FavoriteArticle article) async {
    articles[article.id] = FavoriteArticle.fromRow(article.toRow());
  }

  @override
  Future<void> removeFavorite(String articleId) async {
    articles.remove(articleId);
  }

  String? savedLanguage;

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
    {'id': 1, 'slug': 'sports', 'name_pt': 'Desporto', 'name_en': 'Sports'},
    {'id': 2, 'slug': 'science', 'name_pt': 'Ciência', 'name_en': 'Science'},
  ];

  @override
  Future<String?> language() async => savedLanguage;

  @override
  Future<void> saveLanguage(String language) async {
    savedLanguage = language;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
