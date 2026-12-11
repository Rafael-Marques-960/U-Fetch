import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_routes.dart';
import 'controllers/app_controller.dart';
import 'repositories/user_data_repository.dart';
import 'services/news_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DatabaseStartup());
}

class DatabaseStartup extends StatefulWidget {
  const DatabaseStartup({super.key});
  @override
  State<DatabaseStartup> createState() => _DatabaseStartupState();
}

class _DatabaseStartupState extends State<DatabaseStartup> {
  static const _urlDefine = String.fromEnvironment('SUPABASE_URL');
  static const _keyDefine = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  bool _supabaseInitialized = false;
  late Future<void> startup = connect();

  Future<void> connect() async {
    final config = await _loadConfig();
    if (config.url.trim().isEmpty || config.key.trim().isEmpty) {
      throw const FormatException(
        'Configuração Supabase incompleta: preencha SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY.',
      );
    }
    if (!_supabaseInitialized) {
      await Supabase.initialize(url: config.url, publishableKey: config.key);
      _supabaseInitialized = true;
    }
    final auth = Supabase.instance.client.auth;
    if (auth.currentSession == null) await auth.signInAnonymously();
  }

  Future<_SupabaseConfig> _loadConfig() async {
    if (_urlDefine.isNotEmpty || _keyDefine.isNotEmpty) {
      return _SupabaseConfig(url: _urlDefine, key: _keyDefine);
    }

    try {
      final contents = await rootBundle.loadString(
        'assets/config/supabase.local.json',
      );
      final decoded = jsonDecode(contents);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'O ficheiro de configuração não é um objeto JSON.',
        );
      }
      return _SupabaseConfig(
        url: decoded['SUPABASE_URL'] as String? ?? '',
        key: decoded['SUPABASE_PUBLISHABLE_KEY'] as String? ?? '',
      );
    } on FlutterError {
      throw StateError(
        'Configuração Supabase ausente: adicione assets/config/supabase.local.json ou os defines SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY.',
      );
    } on FormatException catch (error) {
      throw FormatException('Configuração Supabase inválida: ${error.message}');
    } on TypeError {
      throw const FormatException(
        'Configuração Supabase inválida: SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY devem ser texto.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: startup,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Falha ao iniciar: ${snapshot.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => setState(() {
                          startup = connect();
                        }),
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          final client = Supabase.instance.client;
          return StreamBuilder<AuthState>(
            stream: client.auth.onAuthStateChange,
            builder: (context, _) {
              final userId = client.auth.currentUser?.id;
              if (userId == null) {
                return MaterialApp(
                  home: Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () => setState(() {
                          startup = connect();
                        }),
                        child: const Text('Tentar novamente'),
                      ),
                    ),
                  ),
                );
              }
              return UFetchApp(
                key: ValueKey(userId),
                repository: UserDataRepository(client),
              );
            },
          );
        }
        return const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      },
    );
  }
}

class _SupabaseConfig {
  const _SupabaseConfig({required this.url, required this.key});

  final String url;
  final String key;
}

class UFetchApp extends StatefulWidget {
  const UFetchApp({
    super.key,
    this.controller,
    this.repository,
    this.newsService,
  });

  final AppController? controller;
  final UserDataRepository? repository;
  final NewsApiService? newsService;

  @override
  State<UFetchApp> createState() => _UFetchAppState();
}

class _UFetchAppState extends State<UFetchApp> {
  late final AppController _controller;
  late final _newsService = widget.newsService ?? NewsApiService();

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? AppController(repository: widget.repository);
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    _controller.initialize(deviceLocale: deviceLocale);
    _controller.loadFavorites();
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    if (widget.newsService == null) _newsService.close();
    super.dispose();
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
          supportedLocales: const [Locale('en'), Locale('pt')],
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
              AppRoutes.onGenerateRoute(settings, _controller, _newsService),
        );
      },
    );
  }
}
