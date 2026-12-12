import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final currentCode = controller.locale.languageCode.toLowerCase();

    return Scaffold(
      appBar: AppBar(title: Text(strings.navSettings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.appLanguage,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment<String>(
                value: 'pt',
                icon: const Icon(Icons.language),
                label: Text(strings.portuguese),
              ),
              ButtonSegment<String>(
                value: 'en',
                icon: const Icon(Icons.translate),
                label: Text(strings.english),
              ),
            ],
            selected: {currentCode == 'pt' ? 'pt' : 'en'},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                controller.setLocale(Locale(selection.first));
              }
            },
          ),
          const SizedBox(height: 20),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.localePending
                          ? strings.languageSyncPending
                          : strings.languageSyncNote,
                    ),
                    if (controller.localePending)
                      TextButton(
                        onPressed:
                            controller.favoritesLoadState ==
                                FavoritesLoadState.loading
                            ? null
                            : controller.retryLanguageSync,
                        child: Text(strings.retry),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
