import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../models/article.dart';
import '../services/news_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/news_error_icon.dart';
import '../widgets/sample_news_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
  });

  final AppController controller;
  final ValueChanged<int> onSelectTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Article> _articles = const [];
  bool _loading = true;
  Object? _error;
  String? _loadedLang;

  @override
  void initState() {
    super.initState();
    _loadHeadlines();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentLang = widget.controller.locale.languageCode;
    if (_loadedLang != null && _loadedLang != currentLang) {
      _loadHeadlines();
    }
  }

  Future<void> _loadHeadlines({bool forceRefresh = false}) async {
    final lang = widget.controller.locale.languageCode;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await widget.controller.newsApiService.fetchTopHeadlines(
        category: 'general',
        language: lang,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _articles = results;
        _loadedLang = lang;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loadedLang = lang;
        _loading = false;
      });
    }
  }

  void _toggleLanguage() {
    final isPt = widget.controller.locale.languageCode.toLowerCase() == 'pt';
    widget.controller.setLocale(Locale(isPt ? 'en' : 'pt'));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
    final heroArticle = _articles.isNotEmpty ? _articles.first : null;
    final recentArticles = _articles.length > 1
        ? _articles.skip(1).toList(growable: false)
        : const <Article>[];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icon/icon.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              strings.appTitle,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurface,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: () => _loadHeadlines(forceRefresh: true),
            icon: const Icon(Icons.refresh, color: AppTheme.onSurface),
          ),
          IconButton(
            tooltip: strings.seeAllNews,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.newsList),
            icon: const Icon(Icons.search, color: AppTheme.onSurface),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _toggleLanguage,
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  strings.langCode,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadHeadlines(forceRefresh: true),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorCard(
                icon: newsErrorIcon(_error),
                message: _error is NewsApiException
                    ? (_error as NewsApiException).localizedMessage(strings)
                    : strings.errorUnknown,
                retryLabel: strings.retry,
                onRetry: () => _loadHeadlines(forceRefresh: true),
              )
            else if (heroArticle == null)
              _ErrorCard(
                icon: Icons.search_off_outlined,
                message: strings.noResults,
                retryLabel: strings.retry,
                onRetry: () => _loadHeadlines(forceRefresh: true),
              )
            else ...[
              Text(
                strings.featuredSection,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              _FeaturedHeroCard(
                article: heroArticle,
                strings: strings,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.articleDetail,
                  arguments: heroArticle,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(21),
                    onTap: () => widget.onSelectTab(1),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.grid_view_rounded,
                            size: 18,
                            color: AppTheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.navCategories,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(21),
                    onTap: () => widget.onSelectTab(2),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(21),
                        border: Border.all(color: AppTheme.outline),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.bookmark_outline,
                            size: 18,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            strings.navFavorites,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (!_loading && _error == null && recentArticles.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.recentSection,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.newsList),
                    child: Text(strings.seeAllNews),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final article in recentArticles) ...[
                ArticleCard(
                  article: article,
                  strings: strings,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.articleDetail,
                    arguments: article,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.icon,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppTheme.primary),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedHeroCard extends StatelessWidget {
  const _FeaturedHeroCard({
    required this.article,
    required this.strings,
    required this.onTap,
  });

  final Article article;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (catLabel, catColor, _) = categoryStyle(article.category, strings);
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
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
                      Image.network(
                        article.imageUrl!,
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _heroGradientBanner(),
                      )
                    else
                      _heroGradientBanner(),
                    Positioned(
                      top: 10,
                      left: 12,
                      child: Row(
                        children: [
                          CategoryBadge(label: catLabel, color: catColor),
                          const SizedBox(width: 8),
                          Container(
                            height: 22,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppTheme.highlightAmber,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              strings.featuredPill,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 22 / 16,
                  color: AppTheme.onSurface,
                ),
              ),
              if (article.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  article.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 18 / 13,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 44,
                    height: 36,
                    child: Icon(
                      Icons.bookmark_border,
                      size: 22,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroGradientBanner() {
    return Container(
      height: 84,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }
}
