import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:u_fetch/controllers/app_controller.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/services/news_api_service.dart';
import 'package:u_fetch/widgets/sample_news_card.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Article model', () {
    test('parses GNews JSON and detects partial content', () {
      final article = Article.fromJson({
        'id': 'abc-123',
        'title': 'Lisboa acolhe centro de computação quântica',
        'description': 'Resumo curto da notícia.',
        'content': 'Texto parcial da notícia... [1420 chars]',
        'url': 'https://example.com/news/1',
        'publishedAt': '2026-12-11T10:00:00Z',
        'source': {
          'name': 'Público',
          'url': 'https://publico.pt',
        },
      });

      expect(article.title, 'Lisboa acolhe centro de computação quântica');
      expect(article.sourceName, 'Público');
      expect(article.hasPartialContent, isTrue);
      expect(article.cleanContent, 'Texto parcial da notícia...…');
      expect(article.toJson()['source_name'], 'Público');
    });
  });

  group('NewsApiService error & response handling', () {
    test('throws missingApiKey when key is empty or placeholder', () async {
      final emptyService = NewsApiService(apiKey: '');
      final placeholderService =
          NewsApiService(apiKey: 'your_gnews_api_key_here');

      expect(
        () => emptyService.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>().having(
            (e) => e.type,
            'type',
            NewsApiErrorType.missingApiKey,
          ),
        ),
      );
      expect(
        () => placeholderService.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>().having(
            (e) => e.type,
            'type',
            NewsApiErrorType.missingApiKey,
          ),
        ),
      );
    });

    test('throws invalidResponse on malformed JSON', () async {
      final mockClient = MockClient(
        (_) async => http.Response('not-valid-json', 200),
      );
      final service = NewsApiService(client: mockClient, apiKey: 'test-key');

      expect(
        () => service.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>().having(
            (e) => e.type,
            'type',
            NewsApiErrorType.invalidResponse,
          ),
        ),
      );
    });

    test('throws serviceUnavailable on HTTP 503', () async {
      final mockClient = MockClient(
        (_) async => http.Response('Service Unavailable', 503),
      );
      final service = NewsApiService(client: mockClient, apiKey: 'test-key');

      expect(
        () => service.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>().having(
            (e) => e.type,
            'type',
            NewsApiErrorType.serviceUnavailable,
          ),
        ),
      );
    });

    test('throws noInternet on SocketException', () async {
      final mockClient = MockClient(
        (_) async => throw const SocketException('No network'),
      );
      final service = NewsApiService(client: mockClient, apiKey: 'test-key');

      expect(
        () => service.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>().having(
            (e) => e.type,
            'type',
            NewsApiErrorType.noInternet,
          ),
        ),
      );
    });

    test('parses valid articles response and caches it', () async {
      var calls = 0;
      final mockClient = MockClient((request) async {
        calls++;
        expect(request.url.queryParameters['category'], 'technology');
        expect(request.url.queryParameters['lang'], 'pt');
        return http.Response(
          '{"articles":[{"title":"Notícia Teste","description":"Resumo","content":"Corpo completo","url":"https://example.com/a","source":{"name":"Observador"}}]}',
          200,
        );
      });
      final service = NewsApiService(client: mockClient, apiKey: 'test-key');

      final first = await service.fetchTopHeadlines(
        category: 'technology',
        language: 'pt',
      );
      final second = await service.fetchTopHeadlines(
        category: 'technology',
        language: 'pt',
      );

      expect(calls, 1);
      expect(first, hasLength(1));
      expect(second.first.title, 'Notícia Teste');
      expect(second.first.sourceName, 'Observador');
    });
  });

  testWidgets('UFetchApp navigation, search and GNews article detail flow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/search')) {
        final q = request.url.queryParameters['q'] ?? '';
        if (q == 'inexistente') {
          return http.Response('{"articles":[]}', 200);
        }
        return http.Response(
          '{"articles":[{"title":"Pesquisa Quântica","description":"Resumo pesquisa","content":"Texto... [500 chars]","url":"https://example.com/q","source":{"name":"Público"}}]}',
          200,
        );
      }

      return http.Response(
        '{"articles":[{"title":"Notícia Destaque","description":"Resumo destaque","content":"Corpo parcial... [900 chars]","url":"https://example.com/1","source":{"name":"Observador"}},{"title":"Notícia Recente","description":"Resumo recente","content":"Corpo recente","url":"https://example.com/2","source":{"name":"ECO"}}]}',
        200,
      );
    });

    final controller = AppController(
      newsApiService: NewsApiService(client: mockClient, apiKey: 'test-key'),
    );

    await tester.pumpWidget(UFetchApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('U-Fetch'), findsOneWidget);

    // Toggle language from EN to PT via TopAppBar pill.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('PT'), findsOneWidget);
    expect(find.text('Em destaque'), findsOneWidget);
    expect(find.text('Notícia Destaque'), findsOneWidget);

    // Open News List from Home search icon.
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

    // Open Detail and verify partial-content callout + open-original button.
    await tester.tap(find.text('Notícia Destaque'));
    await tester.pumpAndSettle();
    expect(find.text('Notícia'), findsOneWidget);
    expect(find.text('Abrir notícia original'), findsOneWidget);
    expect(
      find.textContaining('Conteúdo resumido pela fonte'),
      findsOneWidget,
    );

    await tester.tap(find.text('Regressar à lista'));
    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

    // Search unmatched query -> empty state -> clear filters.
    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma notícia encontrada.'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Notícia Destaque'), findsOneWidget);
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
      return http.Response('{"articles":[{"title":"$title"}]}', 200);
    });
    final controller = AppController(
      newsApiService: NewsApiService(client: client, apiKey: 'test-key'),
    );
    await tester.pumpWidget(UFetchApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search));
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

    final result = find.widgetWithText(ArticleCard, 'Coimbra');
    await tester.ensureVisible(result);
    await tester.pumpAndSettle();
    expect(result.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
