import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({
    super.key,
    required this.controller,
    required this.item,
  });

  final AppController controller;
  final SampleNewsItem item;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.articleDetail),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          Container(
            height: 170,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [AppTheme.primary, item.categoryColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryBadge(
                  label: item.categoryLabel,
                  color: item.categoryColor,
                ),
                Expanded(
                  child: Center(
                    child: Icon(
                      item.icon,
                      size: 56,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 26 / 20,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.meta,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                item.summary,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            strings.sampleBody,
            style: const TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              icon: const Icon(Icons.arrow_back),
              label: Text(strings.backToList),
            ),
          ),
        ],
      ),
    );
  }
}
