import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../models/article.dart';
import '../services/news_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/news_error_icon.dart';
import '../widgets/sample_news_card.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({
    super.key,
    required this.controller,
    this.initialCategory = 'all',
  });

  final AppController controller;
  final String initialCategory;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  // Keep the search field focused when the header switches between slivers.
  final _filtersKey = GlobalKey();
  late String _selectedCategory;
  String _selectedLanguage = 'all';
  int _latestRequestId = 0;
  List<Article> _articles = const [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
    _fetchNews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchNews({bool forceRefresh = false}) async {
    final requestId = ++_latestRequestId;
    final query = _searchController.text.trim();
    setState(() {
      // GNews supports categories only for top headlines.
      if (query.isNotEmpty) _selectedCategory = 'all';
      _loading = true;
      _error = null;
    });

    try {
      final languageParam = _selectedLanguage == 'all'
          ? null
          : _selectedLanguage;
      final categoryParam = _selectedCategory == 'all'
          ? 'general'
          : _selectedCategory;

      final results = query.isNotEmpty
          ? await widget.controller.newsApiService.searchArticles(
              query: query,
              language: languageParam,
              forceRefresh: forceRefresh,
            )
          : await widget.controller.newsApiService.fetchTopHeadlines(
              category: categoryParam,
              language: languageParam,
              forceRefresh: forceRefresh,
            );
      if (!mounted || requestId != _latestRequestId) return;
      setState(() {
        _articles = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _latestRequestId) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = 'all';
      _selectedLanguage = 'all';
    });
    _fetchNews(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navNewsList),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: () => _fetchNews(forceRefresh: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final filters = _buildFilters(strings);
          return RefreshIndicator(
            onRefresh: () => _fetchNews(forceRefresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                if (orientation == Orientation.portrait)
                  PinnedHeaderSliver(child: filters)
                else
                  SliverToBoxAdapter(child: filters),
                _buildResults(strings),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilters(AppStrings strings) {
    final categories = [
      ('all', strings.allOption),
      ('technology', strings.catTech),
      ('business', strings.catBusiness),
      ('sports', strings.catSports),
      ('science', strings.ptEn('Ciência', 'Science')),
      ('world', strings.ptEn('Mundo', 'World')),
    ];
    final languages = [('all', strings.allOption), ('pt', 'PT'), ('en', 'EN')];

    return Material(
      key: _filtersKey,
      color: AppTheme.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _fetchNews(forceRefresh: true),
              decoration: InputDecoration(
                hintText: strings.searchHint,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppTheme.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.outline),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: strings.clearSearch,
                        onPressed: () {
                          _searchController.clear();
                          _fetchNews(forceRefresh: true);
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              strings.categoryLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final (id, label) = categories[index];
                return FilterChip(
                  selected: _selectedCategory == id,
                  label: Text(label),
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: (_) {
                    _searchController.clear();
                    setState(() => _selectedCategory = id);
                    _fetchNews();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              strings.languageLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: languages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final (id, label) = languages[index];
                return FilterChip(
                  selected: _selectedLanguage == id,
                  label: Text(label),
                  selectedColor: AppTheme.primaryContainer,
                  onSelected: (_) {
                    setState(() => _selectedLanguage = id);
                    _fetchNews();
                  },
                );
              },
            ),
          ),
          if (!_loading && _error == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Text(
                strings.resultsCount(_articles.length),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResults(AppStrings strings) {
    if (_loading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      final message = _error is NewsApiException
          ? (_error as NewsApiException).localizedMessage(strings)
          : strings.errorUnknown;
      return _messageSliver([
        const SizedBox(height: 32),
        Icon(newsErrorIcon(_error), size: 48, color: AppTheme.primary),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: () => _fetchNews(forceRefresh: true),
            icon: const Icon(Icons.refresh),
            label: Text(strings.retry),
          ),
        ),
      ]);
    }

    if (_articles.isEmpty) {
      return _messageSliver([
        const SizedBox(height: 32),
        const Icon(
          Icons.search_off_outlined,
          size: 48,
          color: AppTheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          strings.noResults,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          strings.tryAnotherFilter,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.clear_all),
            label: Text(strings.clearFilters),
          ),
        ),
      ]);
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      sliver: SliverList.separated(
        itemCount: _articles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final article = _articles[index];
          return ArticleCard(
            article: article,
            strings: strings,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.articleDetail,
              arguments: article,
            ),
          );
        },
      ),
    );
  }

  Widget _messageSliver(List<Widget> children) {
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList.list(children: children),
    );
  }
}
