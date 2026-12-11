import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../models/article.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({
    super.key,
    required this.controller,
    required this.article,
  });

  final AppController controller;
  final Article article;

  Future<void> _openOriginal(BuildContext context, AppStrings strings) async {
    final uri = Uri.tryParse(article.url);
    final launched = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.cannotOpenUrl)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final (catLabel, catColor, catIcon) = categoryStyle(article.category, strings);
    final formattedDate = article.publishedAt != null
        ? DateFormat.yMMMd().add_Hm().format(article.publishedAt!)
        : null;

    final metaParts = [
      article.sourceName,
      if (article.author != null && article.author!.isNotEmpty)
        '${strings.authorLabel} ${article.author!}',
      ?formattedDate,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.articleDetail),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
                  Image.network(
                    article.imageUrl!,
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        _fallbackBanner(catColor, catIcon),
                  )
                else
                  _fallbackBanner(catColor, catIcon),
                Positioned(
                  top: 12,
                  left: 12,
                  child: CategoryBadge(label: catLabel, color: catColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            article.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 26 / 20,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            metaParts.join(' · '),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
          if (article.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  article.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppTheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
          if (article.cleanContent.isNotEmpty &&
              article.cleanContent != article.description) ...[
            const SizedBox(height: 12),
            Text(
              article.cleanContent,
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: AppTheme.onSurface,
              ),
            ),
          ],
          if (article.hasPartialContent) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppTheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.partialContentNotice,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        color: AppTheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (article.url.isNotEmpty)
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _openOriginal(context, strings),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                icon: const Icon(Icons.open_in_new, size: 20),
                label: Text(strings.openOriginalArticle),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(strings.backToList),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackBanner(Color catColor, IconData catIcon) {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, catColor],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Center(
        child: Icon(
          catIcon,
          size: 56,
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}
