import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../sample_news.dart';
import '../theme/app_theme.dart';
import 'favorite_button.dart';

class SampleNewsItem {
  static final _gnewsTruncation = RegExp(
    r'\s*(?:\.{3}|…)?\s*\[\d+\s+chars\]\s*$',
  );

  const SampleNewsItem._({
    required this.article,
    required this.sample,
    required this.title,
    required this.summary,
    required this.content,
  });

  factory SampleNewsItem(FavoriteArticle article, AppStrings strings) {
    final sample = SampleNews.byId(article.id);
    final pt = sample?.article(const AppStrings(Locale('pt')));
    final en = sample?.article(const AppStrings(Locale('en')));
    final localized = sample?.article(strings);

    String translate(
      String? stored,
      String? pt,
      String? en,
      String? localized,
    ) {
      if (stored != null && (stored == pt || stored == en)) {
        return localized ?? stored;
      }
      return stored ?? '';
    }

    return SampleNewsItem._(
      article: article,
      sample: sample,
      title: translate(article.title, pt?.title, en?.title, localized?.title),
      summary: translate(
        article.description,
        pt?.description,
        en?.description,
        localized?.description,
      ),
      content: translate(
        article.content,
        pt?.content,
        en?.content,
        localized?.content,
      ).replaceFirst(_gnewsTruncation, '…'),
    );
  }

  final FavoriteArticle article;
  final SampleNews? sample;
  final String title;
  final String summary;
  final String content;

  String get summaryOrContent => summary.isNotEmpty ? summary : content;

  String? categoryLabel(AppStrings strings) => switch (sample) {
    SampleNews.quantum => strings.catTech,
    SampleNews.exports => strings.catBusiness,
    SampleNews.football => strings.catSports,
    null => null,
  };

  Color get categoryColor => sample?.color ?? AppTheme.primary;
  IconData get icon => sample?.icon ?? Icons.newspaper_outlined;

  String meta(BuildContext context) {
    final strings = AppStrings(Localizations.localeOf(context));
    final material = MaterialLocalizations.of(context);
    final date = article.publishedAt?.toLocal();
    final author = article.author;
    return [
      ?article.sourceName,
      if (author != null && author.isNotEmpty) strings.authorByline(author),
      if (date != null)
        '${material.formatShortDate(date)}, ${material.formatTimeOfDay(TimeOfDay.fromDateTime(date))}',
    ].where((value) => value.isNotEmpty).join(' · ');
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.label, required this.color});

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

class SampleNewsCard extends StatelessWidget {
  const SampleNewsCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.controller,
    this.selected = false,
    this.compact = false,
    this.inFavorites = false,
    this.category,
    this.categoryColor,
  });

  final AppController controller;
  final SampleNewsItem item;
  final VoidCallback onTap;
  final bool selected;
  final bool compact;
  final bool inFavorites;
  final String? category;
  final Color? categoryColor;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final category = this.category ?? item.categoryLabel(strings);
    final categoryColor = this.categoryColor ?? item.categoryColor;
    final imageUrl = item.article.imageUrl;
    final metadata = item.meta(context);
    return Card(
      color: selected ? AppTheme.primaryContainer : null,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.primary, width: 1.5),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...[
                Container(
                  width: compact ? 56 : 72,
                  height: compact ? 56 : 72,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  child: imageUrl != null
                      ? SizedBox.expand(
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            errorBuilder: (_, _, _) => Icon(
                              item.icon,
                              size: compact ? 24 : 30,
                              color: categoryColor,
                            ),
                          ),
                        )
                      : switch (item.sample) {
                          SampleNews.exports => SvgPicture.asset(
                            'assets/icons/category-business.svg',
                          ),
                          SampleNews.football => SvgPicture.asset(
                            'assets/icons/category-sports.svg',
                          ),
                          _ => Icon(
                            item.icon,
                            size: compact ? 24 : 30,
                            color: categoryColor,
                          ),
                        },
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (category != null) ...[
                      if (compact)
                        Row(
                          children: [
                            CategoryBadge(
                              label: category,
                              color: categoryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                metadata,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        CategoryBadge(label: category, color: categoryColor),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 22 / 16,
                        color: AppTheme.onSurface,
                      ),
                    ),
                    if (metadata.isNotEmpty &&
                        (!compact || category == null)) ...[
                      const SizedBox(height: 4),
                      Text(
                        metadata,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 16 / 12,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (item.summaryOrContent.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.summaryOrContent,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 18 / 13,
                          color: AppTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!compact)
                FavoriteButton(
                  controller: controller,
                  article: item.article,
                  variant: inFavorites
                      ? FavoriteButtonVariant.favoritesBookmark
                      : FavoriteButtonVariant.cardBookmark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
