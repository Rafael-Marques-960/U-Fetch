import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    return Scaffold(
      appBar: AppBar(title: Text(strings.navFavorites)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bookmark_outline,
                    size: 36,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.placeholderFor(strings.navFavorites),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
