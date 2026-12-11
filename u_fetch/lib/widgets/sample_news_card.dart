import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../idiomas/app_strings.dart';
import '../models/article.dart';
import '../theme/app_theme.dart';

(String label, Color color, IconData icon) categoryStyle(
  String? categoryId,
  AppStrings strings,
) {
  switch (categoryId) {
    case 'technology':
      return (strings.catTech, AppTheme.catTechnology, Icons.memory_outlined);
    case 'business':
      return (
        strings.catBusiness,
        AppTheme.catBusiness,
        Icons.trending_up_rounded,
      );
    case 'sports':
      return (
        strings.catSports,
        AppTheme.catSports,
        Icons.emoji_events_outlined,
      );
    case 'science':
      return (
        strings.ptEn('Ciência', 'Science'),
        AppTheme.catTechnology,
        Icons.science_outlined,
      );
    case 'world':
      return (
        strings.ptEn('Mundo', 'World'),
        AppTheme.primary,
        Icons.public,
      );
    default:
      return (
        strings.ptEn('Geral', 'General'),
        AppTheme.primary,
        Icons.newspaper_outlined,
      );
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 16 / 12,
        ),
      ),
    );
  }
}

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.strings,
    required this.onTap,
  });

  final Article article;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (catLabel, catColor, catIcon) = categoryStyle(article.category, strings);
    final formattedDate = article.publishedAt != null
        ? DateFormat.yMMMd().add_Hm().format(article.publishedAt!)
        : '';
    final meta = formattedDate.isEmpty
        ? article.sourceName
        : '${article.sourceName} · $formattedDate';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ArticleThumb(
                imageUrl: article.imageUrl,
                fallbackColor: catColor,
                fallbackIcon: catIcon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CategoryBadge(label: catLabel, color: catColor),
                        const Spacer(),
                        const Icon(
                          Icons.bookmark_border,
                          size: 20,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 22 / 16,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 16 / 12,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                    if (article.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        article.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 18 / 13,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleThumb extends StatelessWidget {
  const _ArticleThumb({
    required this.imageUrl,
    required this.fallbackColor,
    required this.fallbackIcon,
  });

  final String? imageUrl;
  final Color fallbackColor;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: fallbackColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        fallbackIcon,
        size: 30,
        color: fallbackColor,
      ),
    );

    if (imageUrl == null || imageUrl!.isEmpty) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl!,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
