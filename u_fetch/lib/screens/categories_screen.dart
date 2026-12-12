import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../theme/app_theme.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  UserDataRepository? _repository;
  Future<List<Map<String, dynamic>>>? _categories;
  late String _languageCode = widget.controller.locale.languageCode;

  @override
  void initState() {
    super.initState();
    _updateRepository();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _updateRepository() {
    final repository = widget.controller.repository;
    _repository = repository;
    _categories = repository == null
        ? null
        : (Future.sync(repository.categories)..ignore());
  }

  void _onControllerChanged() {
    final languageCode = widget.controller.locale.languageCode;
    if (identical(_repository, widget.controller.repository) &&
        _repository != null &&
        languageCode == _languageCode) {
      return;
    }
    setState(() {
      _languageCode = languageCode;
      if (!identical(_repository, widget.controller.repository)) {
        _updateRepository();
      }
    });
  }

  void _reload() {
    if (_repository == null) {
      widget.controller.loadFavorites();
    } else {
      setState(_updateRepository);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.controller.locale);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navCategories),
        toolbarHeight: 64,
        actions: [
          IconButton(
            tooltip: strings.refreshCategories,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _categories,
        builder: (context, snapshot) {
          final connecting =
              _repository == null &&
              widget.controller.favoritesLoadState ==
                  FavoritesLoadState.loading;
          if (connecting ||
              snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                semanticsLabel: strings.loadingNews,
              ),
            );
          }
          if (_repository == null || snapshot.hasError) {
            return _message(
              strings.categoriesError,
              icon: Icons.cloud_off_outlined,
              action: FilledButton.tonal(
                onPressed: _reload,
                child: Text(strings.retry),
              ),
            );
          }
          final categories = snapshot.data!;
          if (categories.isEmpty) {
            return _message(strings.noCategories, icon: Icons.grid_view);
          }
          return _list(categories, strings);
        },
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> categories, AppStrings strings) {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.cloud_done, color: AppTheme.primaryDark),
              const SizedBox(width: 10),
              Expanded(
                child: Text(strings.categoriesAvailable(categories.length)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: landscape ? 2 : 1,
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(80),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemBuilder: (context, index) =>
              _categoryCard(categories[index], strings),
        ),
      ],
    );
  }

  Widget _categoryCard(Map<String, dynamic> category, AppStrings strings) {
    final slug = category['slug'] as String;
    final name = strings.ptEn(
      category['name_pt'] as String,
      category['name_en'] as String,
    );
    final color = _color(slug);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.surfaceVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minTileHeight: 80,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(_icon(slug), color: color),
        ),
        title: Text(
          name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.newsList, arguments: slug),
      ),
    );
  }

  Widget _message(String text, {required IconData icon, Widget? action}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppTheme.primary),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }

  static IconData _icon(String slug) {
    switch (slug) {
      case 'sports':
        return Icons.emoji_events;
      case 'business':
        return Icons.trending_up;
      case 'science':
        return Icons.science;
      case 'technology':
        return Icons.memory;
      default:
        return Icons.article;
    }
  }

  static Color _color(String slug) {
    switch (slug) {
      case 'sports':
        return AppTheme.catSports;
      case 'business':
        return AppTheme.catBusiness;
      case 'science':
        return const Color(0xFF7C3AED);
      case 'technology':
        return AppTheme.catTechnology;
      default:
        return AppTheme.primary;
    }
  }
}
