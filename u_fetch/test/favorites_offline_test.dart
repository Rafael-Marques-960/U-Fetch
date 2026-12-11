import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:u_fetch/controllers/app_controller.dart';
import 'package:u_fetch/main.dart';
import 'package:u_fetch/repositories/user_data_repository.dart';
import 'package:u_fetch/screens/article_detail_screen.dart';

final _article = FavoriteArticle(
  id: 'article-1',
  title: 'Saved story',
  url: 'https://news.test/story',
  description: 'Saved summary',
  content: 'Saved article text',
  imageUrl: 'https://news.test/photo.jpg',
  sourceName: 'Saved publication',
  author: 'Saved author',
  publishedAt: DateTime.utc(2026, 12, 9, 12),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'en'});
  });

  test(
    'Persists complete snapshots after successful reads and mutations',
    () async {
      final remote = _FavoritesBackend();
      addTearDown(remote.client.dispose);
      await remote.signIn('first-user');
      final controller = AppController(repository: remote.repository);
      addTearDown(controller.dispose);
      await controller.loadFavorites();
      expect(await FavoritesCache().read('first-user'), isEmpty);

      expect(await controller.setFavorite(_article, saved: true), isTrue);
      expect(
        (await FavoritesCache().read('first-user'))?.single.toRow(),
        _article.toRow(),
      );

      remote.failureStatus = 503;
      await expectLater(
        controller.setFavorite(_article, saved: false),
        throwsA(isA<PostgrestException>()),
      );
      expect(controller.favoritesLoadState, FavoritesLoadState.offline);
      expect(controller.isFavorite(_article.id), isTrue);
      expect(
        (await FavoritesCache().read('first-user'))?.single.toRow(),
        _article.toRow(),
      );

      remote.failureStatus = null;
      await controller.loadFavorites();
      expect(controller.favoritesLoadState, FavoritesLoadState.ready);
      expect(await controller.setFavorite(_article, saved: false), isTrue);
      expect(await FavoritesCache().read('first-user'), isEmpty);
    },
  );

  test(
    'An empty snapshot belongs to its session and auth errors stay errors',
    () async {
      final remote = _FavoritesBackend();
      addTearDown(remote.client.dispose);
      await FavoritesCache().write('first-user', []);
      await remote.signIn('first-user');
      remote.failureStatus = 503;
      final known = AppController(repository: remote.repository);
      addTearDown(known.dispose);
      await known.loadFavorites();
      expect(known.favoritesLoadState, FavoritesLoadState.offline);
      expect(known.favorites, isEmpty);

      await FavoritesCache().write('first-user', [_article]);
      await remote.signIn('second-user');
      final unknown = AppController(repository: remote.repository);
      addTearDown(unknown.dispose);
      await unknown.loadFavorites();
      expect(unknown.favoritesLoadState, FavoritesLoadState.error);
      expect(unknown.favorites, isEmpty);
      expect(await FavoritesCache().read('second-user'), isNull);

      await remote.signIn('first-user');
      remote.failureStatus = 401;
      await known.loadFavorites();
      expect(known.favoritesLoadState, FavoritesLoadState.error);
      expect(known.favorites, isEmpty);
      expect(
        (await FavoritesCache().read('first-user'))?.single.id,
        _article.id,
      );
    },
  );

  testWidgets(
    'A reopened session can read its saved article without Supabase',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await FavoritesCache().write('first-user', [_article]);
      await tester.pumpWidget(UFetchApp(repository: _OfflineRepository()));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.bookmark_outline),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Showing the offline copy'), findsOneWidget);
      expect(find.text('Saved in the cloud'), findsNothing);

      await tester.tap(find.text(_article.title));
      await tester.pumpAndSettle();
      expect(find.byType(ArticleDetailScreen), findsOneWidget);
      expect(find.text(_article.content!), findsOneWidget);
      expect(find.byTooltip('Offline'), findsOneWidget);
    },
  );
}

class _OfflineRepository implements UserDataRepository {
  @override
  String get favoriteUserId => 'first-user';

  @override
  Future<List<FavoriteArticle>> favorites() async =>
      throw http.ClientException('Offline');

  @override
  Future<List<Map<String, dynamic>>> categories() async =>
      throw http.ClientException('Offline');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FavoritesBackend {
  _FavoritesBackend() {
    client = SupabaseClient(
      'https://supabase.test',
      'test-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(_request),
    );
  }

  late final SupabaseClient client;
  late final repository = UserDataRepository(client);
  final _articles = <Map<String, dynamic>>[];
  int? failureStatus;

  Future<void> signIn(String userId) {
    final expires = DateTime.now().add(const Duration(hours: 1));
    final payload = base64Url
        .encode(
          utf8.encode(
            jsonEncode({
              'exp': expires.millisecondsSinceEpoch ~/ 1000,
              'sub': userId,
            }),
          ),
        )
        .replaceAll('=', '');
    return client.auth.setInitialSession(
      jsonEncode({
        'access_token': 'e30.$payload.test',
        'refresh_token': 'test-token',
        'token_type': 'bearer',
        'user': {'id': userId},
      }),
    );
  }

  Future<http.Response> _request(http.Request request) async {
    final status = failureStatus;
    if (status != null) {
      return http.Response(
        '{"message":"Request failed"}',
        status,
        request: request,
      );
    }
    switch (request.method) {
      case 'GET':
        return http.Response(jsonEncode(_articles), 200, request: request);
      case 'POST':
        _articles.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('', 201, request: request);
      case 'DELETE':
        _articles.clear();
        return http.Response('', 204, request: request);
      default:
        throw StateError('Unexpected method: ${request.method}');
    }
  }
}
