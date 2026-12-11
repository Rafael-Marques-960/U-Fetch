import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_fetch/idiomas/app_strings.dart';
import 'package:u_fetch/services/news_api_service.dart';

void main() {
  const headlines = (category: 'technology', language: 'pt', keywords: '');

  test('maps articles and caches distinct queries until refresh', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      if (kIsWeb) {
        expect(request.url.queryParameters['apikey'], 'test-key');
      } else {
        expect(request.headers['x-api-key'], 'test-key');
      }
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'articles': [
              {
                'id': 'provider-id',
                'url': 'https://paper.test/story',
                'title': 'Ciência',
                'description': 'Resumo',
                'content': 'Conteúdo',
                'image': 'https://paper.test/photo.jpg',
                'source': {'name': 'Jornal'},
                'author': 'Maria',
                'publishedAt': '2026-12-07T10:00:00Z',
              },
              {'title': 'URL inválido', 'url': 'ftp://paper.test/story'},
            ],
          }),
        ),
        200,
      );
    });
    addTearDown(client.close);
    final service = NewsApiService(client: client, apiKey: 'test-key');

    final results = await Future.wait([
      service.load(headlines),
      service.load(headlines),
    ]);
    final article = results.first.single;
    expect(article.id, 'provider-id');
    expect(article.title, 'Ciência');
    expect(article.content, 'Conteúdo');
    expect(article.description, 'Resumo');
    expect(article.sourceName, 'Jornal');
    expect(article.author, 'Maria');
    expect(article.imageUrl, 'https://paper.test/photo.jpg');
    expect(article.publishedAt, DateTime.utc(2026, 12, 7, 10));
    await service.load(headlines);
    expect(requests, hasLength(1));
    expect(requests.single.path, '/api/v4/top-headlines');
    expect(requests.single.queryParameters, {
      'category': 'technology',
      'lang': 'pt',
      'country': 'pt',
      'max': '10',
      'nullable': 'description,content,image',
      if (kIsWeb) 'apikey': 'test-key',
    });
    await service.load(headlines, refresh: true);
    await service.load((category: null, language: 'en', keywords: 'C++ AI'));
    await service.load((category: null, language: 'en', keywords: ' C++  AI '));
    expect(requests, hasLength(3));
    expect(requests.last.path, '/api/v4/search');
    expect(requests.last.queryParameters['q'], '"C++" AI');
  });

  test(
    'distinguishes empty articles, quota, network and malformed data',
    () async {
      var status = 403;
      var payload = '{"errors":["Daily quota exhausted."]}';
      var offline = false;
      final client = MockClient((request) async {
        if (offline) throw http.ClientException('offline');
        return http.Response(payload, status);
      });
      addTearDown(client.close);
      final service = NewsApiService(
        client: client,
        apiKey: 'test-key',
        minInterval: Duration.zero,
      );
      final noKey = NewsApiService(client: client, apiKey: '');

      await expectLater(noKey.load(headlines), throwsA(NewsFailure.missingKey));
      final placeholder = NewsApiService(
        client: client,
        apiKey: 'your_gnews_api_key_here',
      );
      await expectLater(
        placeholder.load(headlines),
        throwsA(NewsFailure.missingKey),
      );
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.dailyLimit),
      );
      status = 429;
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.tooManyRequests),
      );
      status = 400;
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.rejectedKey),
      );
      status = 401;
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.rejectedKey),
      );
      status = 200;
      payload = '{}';
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.unavailable),
      );
      offline = true;
      await expectLater(service.load(headlines), throwsA(NewsFailure.network));
      offline = false;
      payload = '{"articles":[{"url":"invalid","title":"Missing valid URL"}]}';
      await expectLater(
        service.load(headlines),
        throwsA(NewsFailure.unavailable),
      );
      payload = '{"articles":[]}';
      expect(await service.load(headlines), isEmpty);
    },
  );

  test('deduplicates in-flight refreshes and caches the result', () async {
    final response = Completer<http.Response>();
    var calls = 0;
    final client = MockClient((_) {
      calls++;
      return response.future;
    });
    addTearDown(client.close);
    final service = NewsApiService(client: client, apiKey: 'test-key');

    const english = (category: 'technology', language: 'en', keywords: '');
    final pending = service.load(english);
    final refreshed = service.load(english, refresh: true);
    response.complete(http.Response('{"articles":[]}', 200));
    await Future.wait([pending, refreshed]);
    expect(await service.load(english), isEmpty);
    expect(calls, 1);
  });

  for (final (status, body, failure, pt, en) in [
    (
      403,
      '{"errors":["Daily quota exhausted."]}',
      NewsFailure.dailyLimit,
      'limite diário',
      'daily GNews request limit',
    ),
    (
      403,
      '{"errors":["Please verify your email address."]}',
      NewsFailure.unverifiedEmail,
      'e-mail',
      'Verify',
    ),
    (403, 'Forbidden', NewsFailure.accessDenied, 'recusou', 'denied access'),
    (429, '', NewsFailure.tooManyRequests, 'segundos', 'Wait a few seconds'),
  ]) {
    test('HTTP $status maps to $failure in Portuguese and English', () async {
      final client = MockClient((_) async => http.Response(body, status));
      addTearDown(client.close);
      final service = NewsApiService(client: client, apiKey: 'test-key');
      await expectLater(service.load(headlines), throwsA(failure));
      expect(const AppStrings(Locale('pt')).newsError(failure), contains(pt));
      expect(const AppStrings(Locale('en')).newsError(failure), contains(en));
    });
  }

  test('waits between distinct requests', () async {
    final times = <DateTime>[];
    final client = MockClient((request) async {
      times.add(DateTime.now());
      return http.Response('{"articles":[]}', 200);
    });
    addTearDown(client.close);
    final service = NewsApiService(
      client: client,
      apiKey: 'test-key',
      minInterval: const Duration(milliseconds: 300),
    );

    await Future.wait([
      service.load((category: 'science', language: 'en', keywords: '')),
      service.load((category: 'sports', language: 'en', keywords: '')),
    ]);
    expect(times, hasLength(2));
    expect(
      times[1].difference(times[0]),
      greaterThanOrEqualTo(const Duration(milliseconds: 250)),
    );
  });

  test('falls back to all Portuguese news when Portugal has none', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      if (request.url.queryParameters['country'] == 'pt') {
        return http.Response('{"articles":[]}', 200);
      }
      return http.Response(
        jsonEncode({
          'articles': [
            {
              'id': 'br-story',
              'url': 'https://paper.test/br',
              'title': 'Noticia',
              'source': {'name': 'Jornal'},
              'publishedAt': '2026-12-07T10:00:00Z',
            },
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    final service = NewsApiService(
      client: client,
      apiKey: 'test-key',
      minInterval: Duration.zero,
    );

    final articles = await service.load(headlines);
    expect(articles, hasLength(1));
    expect(requests, hasLength(2));
    expect(requests.first.queryParameters['country'], 'pt');
    expect(requests.last.queryParameters.containsKey('country'), isFalse);
    expect(requests.last.queryParameters['lang'], 'pt');

    await service.load((category: null, language: 'en', keywords: 'AI'));
    expect(requests.last.queryParameters.containsKey('country'), isFalse);
  });
}
