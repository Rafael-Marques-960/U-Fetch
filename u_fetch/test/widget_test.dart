import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:u_fetch/main.dart';
import 'package:u_fetch/repositories/user_data_repository.dart';
import 'package:u_fetch/screens/article_detail_screen.dart';
import 'package:u_fetch/screens/news_list_screen.dart';

void main() {
  testWidgets('Navigation, language and persisted favorites', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _TestRepository();
    await tester.pumpWidget(UFetchApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('U-Fetch'), findsOneWidget);

    // Toggle language from EN to PT via TopAppBar pill.
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('PT'), findsOneWidget);
    expect(find.text('Em destaque'), findsOneWidget);

    // Navigate from Home -> News List -> Article Detail -> Back to List.
    await tester.tap(find.text('Ver lista de notícias'));
    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

    await tester.tap(
      find.text('Lisboa acolhe centro europeu de computação quântica em 2027'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notícia'), findsOneWidget);

    await tester.tap(find.byTooltip('Guardar nos favoritos').last);
    await tester.pumpAndSettle();
    expect(repository.articles.keys, ['sample-quantum']);
    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));

    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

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
    await tester.tap(
      find.text('Lisbon to host European quantum computing hub in 2027'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ArticleDetailScreen), findsOneWidget);
    expect(
      find.textContaining('The hub is expected to open in 2027.'),
      findsOneWidget,
    );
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
  });
}

class _TestRepository implements UserDataRepository {
  final articles = <String, FavoriteArticle>{};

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

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
