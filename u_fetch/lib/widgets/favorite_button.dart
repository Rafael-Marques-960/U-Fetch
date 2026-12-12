import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/app_controller.dart';
import '../idiomas/app_strings.dart';
import '../repositories/user_data_repository.dart';
import '../theme/app_theme.dart';

enum FavoriteButtonVariant {
  cardBookmark,
  detailBookmark,
  favoritesBookmark,
  labeledRemove,
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.controller,
    required this.article,
    this.variant = FavoriteButtonVariant.cardBookmark,
  });

  final AppController controller;
  final FavoriteArticle article;
  final FavoriteButtonVariant variant;

  static const _cardBookmarkAsset = 'assets/icons/card-bookmark.svg';
  static const _detailBookmarkAsset = 'assets/icons/saved-bookmark.svg';
  static const _removeFavoriteAsset = 'assets/icons/remove-favorite.svg';

  bool get _offersUndo =>
      variant == FavoriteButtonVariant.favoritesBookmark ||
      variant == FavoriteButtonVariant.labeledRemove;

  Future<void> _updateFavorite(
    ScaffoldMessengerState messenger, {
    required bool saved,
  }) async {
    try {
      final updated = await controller.setFavorite(article, saved: saved);
      if (!updated || saved || !_offersUndo || !messenger.mounted) {
        return;
      }
      final strings = AppStrings(controller.locale);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          persist: false,
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
          closeIconColor: AppTheme.primaryContainer,
          backgroundColor: AppTheme.onSurface,
          content: Text(strings.favoriteRemoved),
          action: SnackBarAction(
            label: strings.undo,
            textColor: AppTheme.primaryContainer,
            onPressed: () => _updateFavorite(messenger, saved: true),
          ),
        ),
      );
    } catch (_) {
      if (!messenger.mounted) return;
      final strings = AppStrings(controller.locale);
      messenger.showSnackBar(
        SnackBar(content: Text(strings.favoriteUpdateError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final strings = AppStrings(controller.locale);
        final spinner = SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            semanticsLabel: strings.loadingNews,
          ),
        );
        final saved = controller.isFavorite(article.id);
        final pending = controller.isFavoritePending(article.id);
        final loadState = controller.favoritesLoadState;
        final loadFailed = loadState == FavoritesLoadState.error;
        final offline = loadState == FavoritesLoadState.offline;
        final canUpdate = loadState == FavoritesLoadState.ready && !pending;
        final VoidCallback? onPressed;
        if (loadFailed) {
          onPressed = controller.loadFavorites;
        } else if (canUpdate) {
          onPressed = () =>
              _updateFavorite(ScaffoldMessenger.of(context), saved: !saved);
        } else {
          onPressed = null;
        }
        if (variant == FavoriteButtonVariant.labeledRemove) {
          const error = Color(0xFFB3261E);
          return FilledButton.icon(
            onPressed: saved ? onPressed : null,
            style: FilledButton.styleFrom(
              foregroundColor: error,
              backgroundColor: const Color(0xFFF9DEDC),
              side: const BorderSide(color: error),
            ),
            icon: pending ? spinner : SvgPicture.asset(_removeFavoriteAsset),
            label: Text(strings.remove),
          );
        }
        final String tooltip;
        if (loadFailed) {
          tooltip = strings.retry;
        } else if (offline) {
          tooltip = strings.favoritesOffline;
        } else {
          tooltip = saved ? strings.removeFavorite : strings.saveFavorite;
        }

        final isDetail = variant == FavoriteButtonVariant.detailBookmark;
        final showSpinner = pending || loadState == FavoritesLoadState.loading;
        final Widget icon;
        if (showSpinner) {
          icon = spinner;
        } else if (saved) {
          final asset = isDetail ? _detailBookmarkAsset : _cardBookmarkAsset;
          icon = SvgPicture.asset(asset);
        } else {
          final double iconSize = isDetail ? 22 : 20;
          icon = Icon(Icons.bookmark_border, size: iconSize);
        }
        return IconButton(
          tooltip: tooltip,
          color: saved ? AppTheme.primary : AppTheme.onSurfaceVariant,
          onPressed: onPressed,
          icon: icon,
        );
      },
    );
  }
}
