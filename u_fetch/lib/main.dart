import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';
import 'controllers/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UFetchApp());
}

class UFetchApp extends StatefulWidget {
  const UFetchApp({
    super.key,
    this.controller,
  });

  final AppController? controller;

  @override
  State<UFetchApp> createState() => _UFetchAppState();
}

class _UFetchAppState extends State<UFetchApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AppController();
    final deviceLocale =
        WidgetsBinding.instance.platformDispatcher.locale;
    _controller.initialize(deviceLocale: deviceLocale);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'U-Fetch',
          theme: AppTheme.light,
          locale: _controller.locale,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [
            Locale('en'),
            Locale('pt'),
          ],
          localeResolutionCallback: (deviceLocale, supportedLocales) {
            if (deviceLocale == null) return supportedLocales.first;
            for (final locale in supportedLocales) {
              if (locale.languageCode == deviceLocale.languageCode) {
                return locale;
              }
            }
            return supportedLocales.first;
          },
          initialRoute: AppRoutes.home,
          onGenerateRoute: (settings) =>
              AppRoutes.onGenerateRoute(settings, _controller),
        );
      },
    );
  }
}
