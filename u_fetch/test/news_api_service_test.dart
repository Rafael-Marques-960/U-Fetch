import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/idiomas/app_strings.dart';
import 'package:u_fetch/services/news_api_service.dart';

void main() {
  test('A delayed response cannot overwrite a newer cached category', () async {
    final firstResponse = Completer<http.Response>();
    var calls = 0;
    final service = NewsApiService(
      apiKey: 'test-key',
      client: MockClient((_) async {
        if (++calls == 1) return firstResponse.future;
        return http.Response('{"articles":[{"title":"New"}]}', 200);
      }),
    );

    final pending = service.fetchTopHeadlines(category: 'technology');
    await service.fetchTopHeadlines(category: 'technology', forceRefresh: true);
    firstResponse.complete(
      http.Response('{"articles":[{"title":"Old"}]}', 200),
    );
    await pending;

    final cached = await service.fetchTopHeadlines(category: 'technology');
    expect(calls, 2);
    expect(cached.single.title, 'New');
  });

  test(
    'Headlines and search use the free plan limits before caching',
    () async {
      final requests = <Uri>[];
      final service = NewsApiService(
        apiKey: 'test-key',
        client: MockClient((request) async {
          requests.add(request.url);
          return http.Response('{"articles":[]}', 200);
        }),
      );

      await service.fetchTopHeadlines(max: 15);
      await service.fetchTopHeadlines();
      await service.searchArticles(query: 'Coimbra', max: 30);
      await service.searchArticles(query: 'Coimbra');
      await service.searchArticles(query: 'Coimbra', max: 3);
      await service.fetchTopHeadlines(max: 0);

      expect(requests.map((uri) => (uri.path, uri.queryParameters['max'])), [
        ('/api/v4/top-headlines', '10'),
        ('/api/v4/search', '10'),
        ('/api/v4/search', '3'),
        ('/api/v4/top-headlines', '1'),
      ]);
    },
  );

  const pt = AppStrings(Locale('pt'));
  const en = AppStrings(Locale('en'));
  for (final (status, body, type, ptText, enText) in [
    (
      403,
      '{"errors":["Daily quota exhausted."]}',
      NewsApiErrorType.dailyQuotaExceeded,
      'limite diário',
      'daily GNews request limit',
    ),
    (
      403,
      '{"errors":["Please verify your email address."]}',
      NewsApiErrorType.unverifiedEmail,
      'e-mail',
      'Verify',
    ),
    (
      403,
      'Forbidden',
      NewsApiErrorType.accessDenied,
      'recusou o acesso',
      'denied access',
    ),
    (
      429,
      '',
      NewsApiErrorType.rateLimited,
      'Aguarda alguns segundos',
      'Wait a few seconds',
    ),
  ]) {
    test('HTTP $status maps to $type with PT and EN guidance', () async {
      final service = NewsApiService(
        client: MockClient((_) async => http.Response(body, status)),
        apiKey: 'test-key',
      );
      await expectLater(
        service.fetchTopHeadlines(),
        throwsA(
          isA<NewsApiException>()
              .having((error) => error.type, 'type', type)
              .having(
                (error) => error.localizedMessage(pt),
                'PT',
                contains(ptText),
              )
              .having(
                (error) => error.localizedMessage(en),
                'EN',
                contains(enText),
              ),
        ),
      );
    });
  }
}
