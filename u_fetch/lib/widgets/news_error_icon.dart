import 'package:material_ui/material_ui.dart';

import '../services/news_api_service.dart';

IconData newsErrorIcon(Object? error) {
  if (error is! NewsApiException) return Icons.error_outline;
  return switch (error.type) {
    NewsApiErrorType.dailyQuotaExceeded ||
    NewsApiErrorType.rateLimited => Icons.schedule,
    NewsApiErrorType.unverifiedEmail => Icons.mail_outline,
    NewsApiErrorType.accessDenied => Icons.lock_outline,
    NewsApiErrorType.noInternet => Icons.wifi_off_outlined,
    _ => Icons.cloud_off_outlined,
  };
}
