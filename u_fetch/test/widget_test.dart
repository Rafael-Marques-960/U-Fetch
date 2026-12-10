import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:u_fetch/main.dart';

void main() {
  testWidgets('Topic 1 Figma layout: navigation, language toggle and detail flow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UFetchApp());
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

    await tester.tap(find.text('Regressar à lista'));
    await tester.pumpAndSettle();
    expect(find.text('Notícias'), findsOneWidget);

    // Search filter: clear button only appears when text is non-empty,
    // and unmatched query shows empty-results state.
    expect(find.byIcon(Icons.clear), findsNothing);
    await tester.enterText(find.byType(TextField), 'quântica');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.clear), findsOneWidget);
    expect(find.text('1 resultado encontrado'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma notícia encontrada.'), findsOneWidget);

    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.clear), findsNothing);
    expect(find.text('4 resultados encontrados'), findsOneWidget);

    // Return to Home shell via AppBar back button.
    await tester.tap(find.byType(IconButton).first);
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
      find.descendant(of: navBar, matching: find.byIcon(Icons.bookmark_outline)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Favoritos'), findsWidgets);

    await tester.tap(
      find.descendant(of: navBar, matching: find.byIcon(Icons.settings_outlined)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Idioma da aplicação'), findsOneWidget);
  });
}
