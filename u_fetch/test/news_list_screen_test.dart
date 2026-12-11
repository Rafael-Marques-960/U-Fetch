import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/controllers/app_controller.dart';
import 'package:u_fetch/screens/news_list_screen.dart';
import 'package:u_fetch/services/news_api_service.dart';

http.Response _article(String title) => http.Response(
  jsonEncode({
    'articles': [
      {'title': title, 'url': 'https://news.test/story'},
    ],
  }),
  200,
);

Future<void> _openList(WidgetTester tester, MockClientHandler handler) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = AppController();
  addTearDown(controller.dispose);
  final client = MockClient(handler);
  addTearDown(client.close);
  final service = NewsApiService(
    client: client,
    apiKey: 'test-key',
    minInterval: Duration.zero,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: NewsListScreen(controller: controller, service: service),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final status in [200, 503]) {
    testWidgets('A late HTTP $status cannot replace the latest category', (
      tester,
    ) async {
      final technology = Completer<http.Response>();
      await _openList(tester, (request) async {
        final category = request.url.queryParameters['category']!;
        if (category == 'technology') return technology.future;
        return _article('News: $category');
      });

      await tester.tap(find.text('Tecnologia'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final business = find.widgetWithText(ChoiceChip, 'Economia');
      await tester.ensureVisible(business);
      await tester.pump();
      await tester.tap(business);
      await tester.pumpAndSettle();
      expect(find.text('News: business'), findsOneWidget);

      technology.complete(
        status == 200
            ? _article('News: technology')
            : http.Response('', status),
      );
      await tester.pumpAndSettle();
      expect(find.text('News: business'), findsOneWidget);
      expect(find.text('News: technology'), findsNothing);
      expect(find.text('Tentar novamente'), findsNothing);
    });
  }

  testWidgets('Keyword search resets the category and keeps the language', (
    tester,
  ) async {
    final requests = <Uri>[];
    await _openList(tester, (request) async {
      requests.add(request.url);
      return _article('News');
    });
    final technology = find.widgetWithText(ChoiceChip, 'Tecnologia');
    await tester.tap(technology);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'PT'));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(technology).selected, isTrue);
    expect(requests.last.queryParameters['category'], 'technology');

    await tester.enterText(find.byType(TextField), '  Coimbra  ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(requests.last.path, '/api/v4/search');
    expect(requests.last.queryParameters, containsPair('q', 'Coimbra'));
    expect(requests.last.queryParameters, containsPair('lang', 'pt'));
    expect(requests.last.queryParameters, isNot(contains('category')));
    expect(tester.widget<ChoiceChip>(technology).selected, isFalse);
    final allCategories = find.widgetWithText(ChoiceChip, 'Todos').first;
    expect(tester.widget<ChoiceChip>(allCategories).selected, isTrue);

    await tester.tap(find.byTooltip('Limpar pesquisa'));
    await tester.pumpAndSettle();
    expect(requests.last.path, '/api/v4/top-headlines');
    expect(requests.last.queryParameters['category'], 'general');
    expect(requests.last.queryParameters['lang'], 'pt');
    expect(
      requests.map((uri) => uri.queryParameters['max']),
      everyElement('10'),
    );
  });

  testWidgets('Retry after HTTP 429 keeps the search and recovers', (
    tester,
  ) async {
    final queries = <String?>[];
    await _openList(tester, (request) async {
      if (request.url.path.endsWith('/search')) {
        queries.add(request.url.queryParameters['q']);
        if (queries.length == 1) return http.Response('', 429);
        return _article('Found Coimbra');
      }
      return _article('Headline');
    });

    await tester.enterText(find.byType(TextField), 'Coimbra');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('Demasiados pedidos'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_outlined), findsNothing);
    expect(queries, ['Coimbra']);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(queries, ['Coimbra', 'Coimbra']);
    expect(find.text('Found Coimbra'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsNothing);
  });
}
