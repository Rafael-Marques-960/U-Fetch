import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../services/news_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/news_error_icon.dart';
import '../widgets/sample_news_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.service,
    required this.onSelectTab,
  });

  final AppController controller;
  final NewsApiService service;
  final ValueChanged<int> onSelectTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _language;
  Future<List<FavoriteArticle>>? _articles;

  Future<List<FavoriteArticle>> _load({bool refresh = false}) {
    final articles = widget.service.load((
      category: null,
      language: _language,
      keywords: '',
    ), refresh: refresh);
    articles.ignore();
    return articles;
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _loadForLanguage();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _loadForLanguage() {
    final controller = widget.controller;
    final language = controller.locale.languageCode;
    if (!controller.initialized || language == _language) return;
    _language = language;
    _articles = _load();
  }

  void _onControllerChanged() {
    setState(_loadForLanguage);
  }

  Future<void> _refresh() async {
    if (_language == null) return;
    final articles = _load(refresh: true);
    setState(() {
      _articles = articles;
    });
    try {
      await articles;
    } on NewsFailure {
      return;
    }
  }

  void _toggleLanguage() {
    final isPt = widget.controller.locale.languageCode.toLowerCase() == 'pt';
    widget.controller.setLocale(Locale(isPt ? 'en' : 'pt'));
  }

  void _openArticle(FavoriteArticle article) {
    Navigator.pushNamed(context, AppRoutes.articleDetail, arguments: article);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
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
            Flexible(
              child: Text(
                strings.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: strings.refreshNews,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh, color: AppTheme.onSurface),
          ),
          IconButton(
            tooltip: strings.seeAllNews,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.newsList),
            icon: const Icon(Icons.search, color: AppTheme.onSurface),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _toggleLanguage,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: AppTheme.primaryContainer,
                foregroundColor: AppTheme.onPrimaryContainer,
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              child: Text(strings.langCode),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<FavoriteArticle>>(
          future: _articles,
          builder: (context, snapshot) {
            final articles = snapshot.data ?? const <FavoriteArticle>[];
            final loading = snapshot.connectionState != ConnectionState.done;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (loading && articles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: strings.loadingNews,
                      ),
                    ),
                  )
                else if (snapshot.hasError)
                  _ErrorCard(
                    icon: newsErrorIcon(snapshot.error),
                    message: strings.newsError(snapshot.error),
                    retryLabel: strings.retryNews,
                    onRetry: _refresh,
                  )
                else if (articles.isEmpty)
                  _ErrorCard(
                    message: strings.noNews,
                    retryLabel: strings.retryNews,
                    onRetry: _refresh,
                  )
                else ...[
                  Text(strings.featuredSection, style: _sectionStyle),
                  const SizedBox(height: 8),
                  _FeaturedHeroCard(
                    controller: widget.controller,
                    article: articles.first,
                    onTap: () => _openArticle(articles.first),
                  ),
                ],
                const SizedBox(height: 12),
                _shortcuts(strings),
                if (articles.length > 1) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.recentSection,
                          style: _sectionStyle,
                        ),
                      ),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.newsList,
                            ),
                            child: Text(
                              strings.seeAllNews,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final article in articles.skip(1)) ...[
                    SampleNewsCard(
                      controller: widget.controller,
                      item: SampleNewsItem(article, strings),
                      onTap: () => _openArticle(article),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  static const _sectionStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppTheme.primary,
  );

  Widget _shortcuts(AppStrings strings) {
    return Row(
      children: [
        Expanded(
          child: TextButton.icon(
            onPressed: () => widget.onSelectTab(1),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.onPrimaryContainer,
              backgroundColor: AppTheme.primaryContainer,
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            icon: const Icon(Icons.grid_view_rounded, size: 18),
            label: Text(strings.navCategories, textAlign: TextAlign.center),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => widget.onSelectTab(2),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              backgroundColor: AppTheme.surface,
              side: const BorderSide(color: AppTheme.outline),
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            icon: const Icon(Icons.bookmark_outline, size: 18),
            label: Text(strings.navFavorites, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    this.icon = Icons.search_off_outlined,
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
    required this.controller,
    required this.article,
    required this.onTap,
  });

  final AppController controller;
  final FavoriteArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(controller.locale);
    final item = SampleNewsItem(article, strings);
    final imageUrl = article.imageUrl;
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
                    if (imageUrl != null)
                      Image.network(
                        imageUrl,
                        height: 140,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) => _banner(),
                      )
                    else
                      _banner(),
                    Positioned(
                      top: 10,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.highlightAmber,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.featuredPill,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 22 / 16,
                  color: AppTheme.onSurface,
                ),
              ),
              if (item.summaryOrContent.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  item.summaryOrContent,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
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
                      item.meta(context),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FavoriteButton(controller: controller, article: article),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner() {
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
