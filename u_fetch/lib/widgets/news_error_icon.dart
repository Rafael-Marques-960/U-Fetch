import 'package:material_ui/material_ui.dart';

import '../services/news_api_service.dart';

IconData newsErrorIcon(Object? error) => switch (error) {
  NewsFailure.dailyLimit || NewsFailure.tooManyRequests => Icons.schedule,
  NewsFailure.unverifiedEmail => Icons.mail_outline,
  NewsFailure.accessDenied => Icons.lock_outline,
  NewsFailure.network => Icons.wifi_off_outlined,
  _ => Icons.cloud_off_outlined,
};
