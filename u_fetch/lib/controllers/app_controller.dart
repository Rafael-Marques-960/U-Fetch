import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/news_api_service.dart';

/// Shared application state (locale & NewsApiService).
class AppController extends ChangeNotifier {
  AppController({
    NewsApiService? newsApiService,
  }) : newsApiService = newsApiService ?? NewsApiService();

  static const _localeStorageKey = 'u_fetch_locale_code';

  final NewsApiService newsApiService;

  Locale _locale = const Locale('pt');
  bool _initialized = false;

  Locale get locale => _locale;
  bool get initialized => _initialized;

  Future<void> initialize({Locale? deviceLocale}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_localeStorageKey);
    if (savedCode == 'pt' || savedCode == 'en') {
      _locale = Locale(savedCode!);
    } else if (deviceLocale != null &&
        (deviceLocale.languageCode.toLowerCase() == 'pt' ||
            deviceLocale.languageCode.toLowerCase() == 'en')) {
      _locale = Locale(deviceLocale.languageCode.toLowerCase());
    } else {
      _locale = const Locale('en');
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale newLocale) async {
    final code = newLocale.languageCode.toLowerCase() == 'pt' ? 'pt' : 'en';
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeStorageKey, code);
  }
}
