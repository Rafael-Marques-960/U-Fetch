import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../sample_news.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/sample_news_card.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({
    super.key,
    required this.controller,
    required this.article,
  });

  final AppController controller;
  final FavoriteArticle article;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.articleDetail),
        toolbarHeight: 64,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
          icon: SvgPicture.asset('assets/icons/article-back.svg'),
        ),
        actions: [
          FavoriteButton(
            controller: controller,
            article: article,
            variant: FavoriteButtonVariant.detailBookmark,
          ),
        ],
      ),
      body: ArticleContent(controller: controller, article: article),
    );
  }
}

class ArticleContent extends StatelessWidget {
  const ArticleContent({
    super.key,
    required this.controller,
    required this.article,
    this.compact = false,
    this.inFavorites = false,
  });

  final AppController controller;
  final FavoriteArticle article;
  final bool compact;
  final bool inFavorites;

  Future<void> _openOriginal(BuildContext context, Uri url) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      if (!context.mounted) return;
    }
    if (!context.mounted) return;
    final strings = AppStrings(controller.locale);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.originalOpenError)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final item = SampleNewsItem(article, strings);
    final category = item.categoryLabel(strings);
    final metadata = item.meta(context);
    final imageUrl = article.imageUrl;
    final url = Uri.tryParse(article.url);
    final originalButton =
        url != null &&
            (url.scheme == 'https' || url.scheme == 'http') &&
            url.host.isNotEmpty &&
            url.host != 'example.com'
        ? FilledButton.icon(
            onPressed: () => _openOriginal(context, url),
            icon: SvgPicture.asset(
              compact
                  ? 'assets/icons/external-link-compact.svg'
                  : 'assets/icons/external-link.svg',
            ),
            label: Text(
              compact ? strings.openOriginalShort : strings.openOriginal,
            ),
          )
        : null;
    final content = ListView(
      padding: compact
          ? const EdgeInsets.all(12)
          : const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        if (compact)
          Row(
            children: [
              if (category != null)
                CategoryBadge(label: category, color: item.categoryColor),
              const Spacer(),
              FavoriteButton(
                controller: controller,
                article: article,
                variant: inFavorites
                    ? FavoriteButtonVariant.favoritesBookmark
                    : FavoriteButtonVariant.cardBookmark,
              ),
            ],
          )
        else ...[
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
                if (category != null)
                  CategoryBadge(label: category, color: item.categoryColor),
                Expanded(
                  child: Center(
                    child: imageUrl == null
                        ? _heroIcon(item)
                        : Image.network(
                            imageUrl,
                            semanticLabel: item.title,
                            fit: BoxFit.contain,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            errorBuilder: (_, _, _) => _heroIcon(item),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (compact && imageUrl != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              semanticLabel: item.title,
              height: 140,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          item.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 26 / 20,
            color: AppTheme.onSurface,
          ),
        ),
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            metadata,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ],
        if (item.summary.isNotEmpty) ...[
          const SizedBox(height: 12),
          if (compact)
            Text(item.summary, style: _bodyStyle)
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(item.summary, style: _bodyStyle),
              ),
            ),
        ],
        if (item.content.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(item.content, style: _bodyStyle),
        ],
        if (inFavorites || item.sample != null || originalButton != null) ...[
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final loadState = controller.favoritesLoadState;
              final savedOnline =
                  inFavorites && loadState == FavoritesLoadState.ready;
              final String label;
              if (savedOnline) {
                label = strings.favoritesSavedOnline;
              } else if (inFavorites &&
                  loadState == FavoritesLoadState.offline) {
                label = strings.favoritesSavedLocally;
              } else if (originalButton != null) {
                label = strings.articleSourceNotice;
              } else {
                label = strings.sampleArticleNotice;
              }
              return _notice(
                label: label,
                asset: savedOnline
                    ? 'assets/icons/cloud-detail.svg'
                    : 'assets/icons/information.svg',
              );
            },
          ),
        ],
        if (!compact && originalButton != null) ...[
          const SizedBox(height: 12),
          SizedBox(height: 48, child: originalButton),
        ],
      ],
    );
    if (!compact) return content;

    return Column(
      children: [
        Expanded(child: content),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              if (originalButton != null) Expanded(child: originalButton),
              if (originalButton != null && inFavorites)
                const SizedBox(width: 8),
              if (inFavorites)
                Expanded(
                  child: FavoriteButton(
                    controller: controller,
                    article: article,
                    variant: FavoriteButtonVariant.labeledRemove,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notice({required String label, required String asset}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(asset),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _bodyStyle = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    color: AppTheme.onSurface,
  );

  Widget _heroIcon(SampleNewsItem item) => item.sample == SampleNews.quantum
      ? SvgPicture.asset('assets/icons/hero-technology.svg')
      : Icon(item.icon, size: 56, color: Colors.white.withValues(alpha: 0.9));
}
