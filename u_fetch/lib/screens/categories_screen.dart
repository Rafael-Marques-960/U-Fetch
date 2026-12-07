import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    return Scaffold(
      appBar: AppBar(title: Text(strings.navCategories)),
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
                    Icons.grid_view_rounded,
                    size: 36,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.placeholderFor(strings.navCategories),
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
