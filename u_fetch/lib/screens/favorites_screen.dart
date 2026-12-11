import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app_routes.dart';
import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/sample_news_card.dart';
import 'article_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final strings = AppStrings(controller.locale);
        final articles = controller.favorites;
        final state = controller.favoritesLoadState;
        final offline = state == FavoritesLoadState.offline;
        final showStatus =
            offline ||
            (state == FavoritesLoadState.ready &&
                controller.favoritesCacheFailed);
        return LayoutBuilder(
          builder: (context, constraints) {
            if ((state == FavoritesLoadState.ready || offline) &&
                articles.isNotEmpty &&
                MediaQuery.orientationOf(context) == Orientation.landscape &&
                constraints.maxWidth >= 620) {
              final selected =
                  articles
                      .where((article) => article.id == _selectedId)
                      .firstOrNull ??
                  articles.first;
              return Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _title(
                                strings,
                                articles.length,
                                compact: !showStatus,
                              ),
                              if (showStatus) ...[
                                const SizedBox(height: 12),
                                _syncStatus(strings, offline: offline),
                              ],
                              const SizedBox(height: 12),
                              Expanded(
                                child: _list(
                                  articles,
                                  strings,
                                  selectedId: selected.id,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 11,
                          child: Card(
                            child: ArticleContent(
                              key: ValueKey(selected.id),
                              controller: controller,
                              article: selected,
                              compact: true,
                              inFavorites: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final Widget body;
            if (state == FavoritesLoadState.loading) {
              body = const Center(child: CircularProgressIndicator());
            } else if (state == FavoritesLoadState.error) {
              body = _message(
                title: strings.favoritesLoadError,
                buttonLabel: strings.retry,
                onPressed: controller.loadFavorites,
              );
            } else if (articles.isEmpty) {
              body = _message(
                emptyFavorites: true,
                title: strings.noFavorites,
                description: strings.emptyFavoritesHint,
                buttonLabel: strings.exploreNews,
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.newsList),
              );
            } else {
              body = Padding(
                padding: const EdgeInsets.all(16),
                child: _list(articles, strings, showCloud: !showStatus),
              );
            }
            return Scaffold(
              appBar: AppBar(
                title: _title(strings, articles.length),
                toolbarHeight: 64,
              ),
              body: showStatus
                  ? Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: _syncStatus(strings, offline: offline),
                        ),
                        Expanded(child: body),
                      ],
                    )
                  : body,
            );
          },
        );
      },
    );
  }

  Widget _syncStatus(AppStrings strings, {required bool offline}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.primaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.cloud_off_outlined,
          color: AppTheme.onPrimaryContainer,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            offline
                ? strings.favoritesSavedLocally
                : strings.favoritesLocalError,
            style: const TextStyle(
              color: AppTheme.onPrimaryContainer,
              fontSize: 13,
            ),
          ),
        ),
        IconButton(
          tooltip: strings.retry,
          icon: const Icon(Icons.refresh),
          onPressed: widget.controller.loadFavorites,
        ),
      ],
    ),
  );

  Widget _title(AppStrings strings, int count, {bool compact = false}) => Row(
    children: [
      Flexible(
        child: Text(
          strings.navFavorites,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
        ),
      ),
      if (count > 0) ...[
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: AppTheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
      if (compact) ...[
        const Spacer(),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('assets/icons/cloud-chip.svg'),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    strings.favoritesCloud,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.onPrimaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  Widget _list(
    List<FavoriteArticle> articles,
    AppStrings strings, {
    String? selectedId,
    bool showCloud = true,
  }) {
    return ListView(
      children: [
        if (selectedId == null && showCloud) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                SvgPicture.asset('assets/icons/cloud-synced.svg'),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.favoritesSavedOnline,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        for (final article in articles)
          Padding(
            key: ValueKey(article.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: SampleNewsCard(
              controller: widget.controller,
              item: SampleNewsItem(article, strings),
              selected: article.id == selectedId,
              compact: selectedId != null,
              inFavorites: true,
              onTap: selectedId != null
                  ? () => setState(() => _selectedId = article.id)
                  : () => Navigator.pushNamed(
                      context,
                      AppRoutes.articleDetail,
                      arguments: article,
                    ),
            ),
          ),
      ],
    );
  }

  Widget _message({
    bool emptyFavorites = false,
    required String title,
    String? description,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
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
                    child: emptyFavorites
                        ? SvgPicture.asset('assets/icons/favorites-empty.svg')
                        : const Icon(
                            Icons.cloud_off_outlined,
                            size: 32,
                            color: AppTheme.primary,
                          ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: onPressed,
                      child: Text(buttonLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
