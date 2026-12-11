import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_fetch/controllers/app_controller.dart';
import 'package:u_fetch/repositories/user_data_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'u_fetch_locale_code': 'pt'});
  });

  test('a failed language change is sent on the next launch', () async {
    final repository = _LanguageRepository()..failWrites = true;
    final first = AppController(repository: repository);
    await first.initialize();
    await first.setLocale(const Locale('en'));
    expect(first.locale, const Locale('en'));
    expect(first.localePending, isTrue);
    expect(repository.code, 'pt');
    first.dispose();

    repository.failWrites = false;
    final reopened = AppController(repository: repository);
    addTearDown(reopened.dispose);
    await reopened.initialize();
    expect(reopened.locale, const Locale('en'));
    expect(reopened.localePending, isFalse);
    expect(repository.code, 'en');
    expect(repository.reads, 1);
  });

  test('a delayed cloud read cannot overwrite two local switches', () async {
    final remoteLanguage = Completer<String?>();
    final repository = _LanguageRepository()..nextRead = remoteLanguage.future;
    final controller = AppController(repository: repository);
    addTearDown(controller.dispose);
    final initial = controller.initialize();
    await repository.readStarted.future;

    final english = controller.setLocale(const Locale('en'));
    final portuguese = controller.setLocale(const Locale('pt'));
    remoteLanguage.complete('en');
    await Future.wait([initial, english, portuguese]);

    expect(controller.locale, const Locale('pt'));
    expect(repository.writes, ['pt']);
    expect(controller.localePending, isFalse);
  });
}

class _LanguageRepository implements UserDataRepository {
  String code = 'pt';
  bool failWrites = false;
  Future<String?>? nextRead;
  int reads = 0;
  final readStarted = Completer<void>();
  final writes = <String>[];

  @override
  String get favoriteUserId => 'test-user';

  @override
  Future<String?> language() async {
    reads++;
    if (!readStarted.isCompleted) readStarted.complete();
    final pending = nextRead;
    nextRead = null;
    return pending == null ? code : await pending;
  }

  @override
  Future<void> saveLanguage(String language) async {
    if (failWrites) throw TimeoutException('Network unavailable');
    writes.add(language);
    code = language;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
