import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../services/news_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/news_error_icon.dart';
import '../widgets/sample_news_card.dart';
import 'article_detail_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({
    super.key,
    required this.controller,
    required this.service,
    this.initialCategory,
  });

  final AppController controller;
  final NewsApiService service;
  final String? initialCategory;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final _search = TextEditingController();
  final _filtersKey = GlobalKey();
  late String? _category = widget.initialCategory;
  String? _language;
  String _keywords = '';
  int _selectedIndex = 0;
  bool _refreshing = false;
  late Future<List<FavoriteArticle>> _articles = _load();

  Future<List<FavoriteArticle>> _load({bool refresh = false}) {
    final request = widget.service.load((
      category: _category,
      language: _language,
      keywords: _keywords,
    ), refresh: refresh);
    request.ignore();
    return request;
  }

  void _searchFor(String value) {
    _update(() {
      _keywords = value.trim();
      if (_keywords.isNotEmpty) _category = null;
    });
  }

  void _update(VoidCallback update) {
    setState(() {
      update();
      _reload();
    });
  }

  void _reload({bool refresh = false}) {
    _selectedIndex = 0;
    _refreshing = refresh;
    _articles = _load(refresh: refresh);
  }

  Future<void> _refresh() async {
    setState(() => _reload(refresh: true));
    try {
      await _articles;
    } on NewsFailure {
      return;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
    final categories = <String?, String>{
      null: strings.newsAll,
      'technology': strings.catTech,
      'sports': strings.catSports,
      'business': strings.catBusiness,
      'world': strings.catWorld,
      'nation': strings.catNation,
      'entertainment': strings.catEntertainment,
      'science': strings.catScience,
      'health': strings.catHealth,
    };
    final categoryTitle = _category == null ? null : categories[_category];
    final showFilters =
        MediaQuery.viewInsetsOf(context).bottom == 0 ||
        MediaQuery.orientationOf(context) == Orientation.portrait;

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryTitle ?? strings.navNewsList),
        toolbarHeight: showFilters ? 64 : 48,
        actions: [
          IconButton(
            tooltip: strings.refreshNews,
            onPressed: _refresh,
            icon: SvgPicture.asset('assets/icons/news-refresh.svg'),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              MediaQuery.orientationOf(context) == Orientation.landscape &&
              constraints.maxHeight < 500;
          final header = _filters(
            strings,
            categories,
            showFilters,
            compact
                ? const EdgeInsets.fromLTRB(0, 10, 0, 4)
                : const EdgeInsets.fromLTRB(16, 10, 16, 4),
          );
          final results = FutureBuilder<List<FavoriteArticle>>(
            future: _articles,
            builder: (context, snapshot) {
              final loading = snapshot.connectionState != ConnectionState.done;
              final showPreviousArticles = _refreshing && snapshot.hasData;
              if (loading && !showPreviousArticles) {
                final spinner = Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: strings.loadingNews,
                  ),
                );
                if (!compact) return spinner;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    header,
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: spinner,
                    ),
                  ],
                );
              }
              if (snapshot.hasError) {
                return _status(
                  errorIcon: newsErrorIcon(snapshot.error),
                  body: strings.newsError(snapshot.error),
                  actionLabel: strings.retryNews,
                  action: _refresh,
                  header: compact ? header : null,
                );
              }
              final articles = snapshot.data!;
              if (articles.isEmpty) {
                return _status(
                  title: strings.noNews,
                  body: _keywords.isEmpty ? null : strings.noNewsFor(_keywords),
                  actionLabel: strings.clearNewsFilters,
                  action: () => _update(() {
                    _search.clear();
                    _keywords = '';
                    _category = null;
                    _language = null;
                  }),
                  header: compact ? header : null,
                );
              }
              if (MediaQuery.orientationOf(context) == Orientation.landscape) {
                return _results(
                  articles,
                  categoryTitle,
                  header: compact ? header : null,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    child: Text(
                      strings.newsResults(articles.length),
                      style: _filterLabel,
                    ),
                  ),
                  Expanded(child: _results(articles, categoryTitle)),
                ],
              );
            },
          );
          if (compact) return results;
          return Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * (showFilters ? 0.65 : 1),
                ),
                child: SingleChildScrollView(child: header),
              ),
              Expanded(child: results),
            ],
          );
        },
      ),
    );
  }

  Widget _filters(
    AppStrings strings,
    Map<String?, String> categories,
    bool showFilters,
    EdgeInsets padding,
  ) {
    return Padding(
      key: _filtersKey,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            maxLength: 90,
            onSubmitted: _searchFor,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: strings.searchNews,
              counterText: '',
              filled: true,
              fillColor: AppTheme.surface,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: IconButton(
                tooltip: strings.submitNewsSearch,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  _searchFor(_search.text);
                },
                icon: SvgPicture.asset('assets/icons/news-search.svg'),
              ),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: strings.clearNewsSearch,
                      onPressed: () => _update(() {
                        _search.clear();
                        _keywords = '';
                      }),
                      icon: SvgPicture.asset('assets/icons/news-clear.svg'),
                    ),
            ),
          ),
          if (showFilters) ...[
            const SizedBox(height: 8),
            Text(strings.newsCategory, style: _filterLabel),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in categories.entries)
                    _chip(
                      entry.value,
                      selected: _category == entry.key,
                      onSelected: () => _update(() {
                        _search.clear();
                        _keywords = '';
                        _category = entry.key;
                      }),
                    ),
                ],
              ),
            ),
            Text(strings.newsLanguage, style: _filterLabel),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final language in [null, 'pt', 'en'])
                    _chip(
                      language?.toUpperCase() ?? strings.newsAll,
                      selected: _language == language,
                      onSelected: () => _update(() => _language = language),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static const _filterLabel = TextStyle(
    color: AppTheme.onSurfaceVariant,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  Widget _chip(
    String label, {
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        avatar: selected
            ? SvgPicture.asset('assets/icons/news-selected.svg')
            : null,
        backgroundColor: AppTheme.surface,
        selectedColor: AppTheme.primaryContainer,
        side: BorderSide(
          color: selected ? Colors.transparent : AppTheme.outline,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onSelected: (value) {
          if (value) onSelected();
        },
      ),
    );
  }

  Widget _status({
    String? title,
    String? body,
    IconData? errorIcon,
    required String actionLabel,
    required VoidCallback action,
    Widget? header,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            ?header,
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: const BorderSide(color: AppTheme.surfaceVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppTheme.primaryContainer,
                          child: errorIcon == null
                              ? SvgPicture.asset('assets/icons/news-empty.svg')
                              : Icon(errorIcon, color: AppTheme.primary),
                        ),
                        if (title != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (body != null) ...[
                          const SizedBox(height: 12),
                          Text(body, textAlign: TextAlign.center),
                        ],
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          onPressed: action,
                          child: Text(actionLabel),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(
    List<FavoriteArticle> articles,
    String? categoryTitle, {
    Widget? header,
  }) {
    final controller = widget.controller;
    final strings = AppStrings(controller.locale);
    final categoryColor = _categoryColor();
    return LayoutBuilder(
      builder: (context, constraints) {
        final minDetailHeight =
            120 + 5 * MediaQuery.textScalerOf(context).scale(20);
        final split =
            header == null &&
            MediaQuery.orientationOf(context) == Orientation.landscape &&
            constraints.maxWidth >= 700 &&
            constraints.maxHeight >= minDetailHeight &&
            MediaQuery.viewInsetsOf(context).bottom == 0;
        final selectedIndex = _selectedIndex < articles.length
            ? _selectedIndex
            : 0;
        final list = RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, header == null ? 4 : 0, 16, 16),
            itemCount: articles.length + (header == null ? 0 : 1),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, listIndex) {
              if (header != null && listIndex == 0) return header;
              final index = header == null ? listIndex : listIndex - 1;
              final article = articles[index];
              return SampleNewsCard(
                item: SampleNewsItem(article, strings),
                category: categoryTitle,
                categoryColor: categoryColor,
                controller: controller,
                compact: split,
                selected: split && index == selectedIndex,
                onTap: () {
                  if (split) {
                    setState(() => _selectedIndex = index);
                  } else {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.articleDetail,
                      arguments: article,
                    );
                  }
                },
              );
            },
          ),
        );
        if (!split) return list;

        final selected = articles[selectedIndex];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 10, child: list),
            Expanded(
              flex: 11,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 16, 16),
                child: Card(
                  child: ArticleContent(
                    key: ValueKey(selected.id),
                    controller: controller,
                    article: selected,
                    compact: true,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Color _categoryColor() {
    switch (_category) {
      case 'technology':
        return AppTheme.catTechnology;
      case 'sports':
        return AppTheme.catSports;
      case 'business':
        return AppTheme.catBusiness;
      default:
        return AppTheme.primary;
    }
  }
}
