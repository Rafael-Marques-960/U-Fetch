import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _selectedLanguage = 'all';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SampleNewsItem> _allItems(AppStrings strings) {
    return [
      SampleNewsItem(
        title: strings.sampleHeroTitle,
        summary: strings.sampleHeroSummary,
        meta: strings.sampleHeroMeta,
        categoryLabel: strings.catTech,
        categoryColor: AppTheme.catTechnology,
        icon: Icons.memory_outlined,
        categoryId: 'technology',
        language: 'pt',
      ),
      SampleNewsItem(
        title: strings.sampleCard1Title,
        summary: strings.sampleCard1Summary,
        meta: strings.sampleCard1Meta,
        categoryLabel: strings.catBusiness,
        categoryColor: AppTheme.catBusiness,
        icon: Icons.trending_up_rounded,
        categoryId: 'business',
        language: 'pt',
      ),
      SampleNewsItem(
        title: strings.sampleCard2Title,
        summary: strings.sampleCard2Summary,
        meta: strings.sampleCard2Meta,
        categoryLabel: strings.catSports,
        categoryColor: AppTheme.catSports,
        icon: Icons.emoji_events_outlined,
        categoryId: 'sports',
        language: 'pt',
      ),
      SampleNewsItem(
        title: 'AI chips cut datacenter power consumption by 40%',
        summary: 'Photonic interconnects reduce thermal load in training clusters.',
        meta: 'TechCrunch · 2h ago',
        categoryLabel: strings.catTech,
        categoryColor: AppTheme.catTechnology,
        icon: Icons.memory_outlined,
        categoryId: 'technology',
        language: 'en',
      ),
    ];
  }

  List<SampleNewsItem> _filteredItems(AppStrings strings) {
    final query = _searchController.text.trim().toLowerCase();
    return _allItems(strings).where((item) {
      final matchesCategory =
          _selectedCategory == 'all' || item.categoryId == _selectedCategory;
      final matchesLanguage =
          _selectedLanguage == 'all' || item.language == _selectedLanguage;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.summary.toLowerCase().contains(query) ||
          item.meta.toLowerCase().contains(query);
      return matchesCategory && matchesLanguage && matchesQuery;
    }).toList(growable: false);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = 'all';
      _selectedLanguage = 'all';
    });
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
    final items = _filteredItems(strings);

    final categories = [
      ('all', strings.allOption),
      ('technology', strings.catTech),
      ('business', strings.catBusiness),
      ('sports', strings.catSports),
    ];
    final languages = [
      ('all', strings.allOption),
      ('pt', 'PT'),
      ('en', 'EN'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navNewsList),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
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
                        onPressed: _searchController.clear,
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
                  onSelected: (_) => setState(() => _selectedCategory = id),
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
                  onSelected: (_) => setState(() => _selectedLanguage = id),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Text(
              strings.resultsCount(items.length),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: items.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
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
                          style: const TextStyle(
                            color: AppTheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.clear_all),
                            label: Text(strings.clearFilters),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return SampleNewsCard(
                          item: item,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.articleDetail,
                            arguments: item,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
