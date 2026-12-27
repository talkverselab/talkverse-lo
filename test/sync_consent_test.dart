import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/core/embed_env.dart' as env;
import 'package:lao_universe/core/ui_lang.dart';
import 'package:lao_universe/screens/profile_screen.dart';
import 'package:lao_universe/screens/sync_screen.dart';
import 'package:lao_universe/services/content_sync.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱의 서버 주소를 이 시험의 로컬 서버로 돌린다(pl 본보기).
class _ToLocal extends HttpOverrides {
  final int port;
  _ToLocal(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  final HttpClient real;
  final int port;
  _Client(this.real, this.port);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => real.getUrl(Uri(scheme: 'http', host: '127.0.0.1', port: port, path: url.path, query: url.hasQuery ? url.query : null));
  @override
  void close({bool force = false}) => real.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 「지금 받기」를 누르기 전에는 받지 않고, 「나중에」 뒤에는 다시 묻지 않으며, 설정에서 이어 받는다(uk 12-25). 통합 앱 방식(embedded)으로 돈다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('나중에 = 다시 안 물음 → 설정에서 받다 멈추고 곧바로 다시 받기 → 성별을 바꾸면 그 목소리', (t) async {
    env.embedded = true;
    addTearDown(() => env.embedded = false);
    final dir = Directory.systemTemp.createTempSync('lo_consent');
    addTearDown(() => dir.deleteSync(recursive: true));
    PackageInfo.setMockInitialValues(appName: 'lo', packageName: 'lo', version: '0', buildNumber: '1', buildSignature: '');
    SharedPreferences.setMockInitialValues({});
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);

    const total = 64;
    var files = 0;
    var gate = Completer<void>();
    final server = (await t.runAsync(() => HttpServer.bind('127.0.0.1', 0)))!;
    await t.runAsync(() async => server.listen((r) async {
          try {
            if (r.uri.path.endsWith('/audio/manifest')) {
              r.response.write(json.encode({
                'items': [
                  for (var i = 0; i < total; i++)
                    for (final v in ['m', 'f']) {'episode': 'e', 'turn': i, 'voice': v, 'key': 'audio/lo/e/${i}_$v.mp4?v=a', 'ms': 1, 'text': 'ກ'},
                ],
              }));
            } else if (r.uri.path.endsWith('/manifest')) {
              r.response.write('{"items":[]}');
            } else {
              files++;
              await gate.future;
              r.response.write('x');
            }
            await r.response.close();
          } catch (_) {/* 앱이 끊음 */}
        }));
    addTearDown(() => t.runAsync(() => server.close(force: true)));
    final old = HttpOverrides.current;
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = old);
    Future<void> settle([int ms = 300]) async {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    final sync = ContentSync.instance;
    expect(await t.runAsync(sync.askedBefore), isFalse);
    expect(await t.runAsync(sync.init), isTrue);
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    await settle();
    expect(find.text('파일 64개 · 약 2MB'), findsOneWidget);
    expect(files, 0, reason: '누르기 전에는 받지 않는다');
    await t.runAsync(() => t.tap(find.text('나중에')));
    await settle();
    expect(find.text('HOME'), findsOneWidget);
    expect(await t.runAsync(sync.askedBefore), isTrue);
    expect(await t.runAsync(sync.init), isFalse, reason: '같은 판이면 다시 묻지 않는다');
    expect(files, 0);

    // 프로필 설정의 줄로 열어 받다가 멈춘다
    await t.pumpWidget(MaterialApp(key: UniqueKey(), home: const ProfileScreen()));
    await settle();
    expect(find.text('파일 64개 · 약 2MB'), findsOneWidget);
    Future<void> open() async {
      await t.ensureVisible(find.text('학습 자료 내려받기'));
      await t.tap(find.text('학습 자료 내려받기'));
      await t.pump();
      await settle();
    }

    await open();
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await settle();
    expect(files, 6); // 한 번에 여섯 개
    await t.runAsync(() => t.tap(find.text('그만 받기')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SyncScreen), findsNothing);

    // 멈춘 직후 다시 눌러도 새로 받고, 끝나면 저절로 닫힌다
    gate.complete();
    await open();
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    for (var i = 0; i < 150 && sync.missing > 0; i++) {
      await settle(200);
    }
    await settle();
    expect(sync.missing, 0);
    expect(find.byType(SyncScreen), findsNothing);
    expect(find.text('모두 받았어요'), findsOneWidget);

    // 여성 목소리로 바꾸면 그쪽 파일이 남은 것으로 보인다
    await t.runAsync(() => sync.ensureListed(female: true));
    expect(sync.missing, total);
  });

  testWidgets('작은 화면(320×568)·긴 번역에서도 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(() => UiLang.debugSet('ko', const {}));
    for (final c in ['fil', 'my', 'de']) {
      UiLang.debugSet(c, UiLang.parse(File('assets/data/i18n/$c.json').readAsStringSync()));
      await t.pumpWidget(MaterialApp(key: UniqueKey(), home: const SyncScreen(next: SizedBox())));
      expect(t.takeException(), isNull, reason: c);
    }
  });

  test('내려받기 화면 문구는 20개 언어에 모두 있고, 안내문 속 단추 이름이 단추와 같다', () {
    final src = File('lib/screens/sync_screen.dart').readAsStringSync();
    final keys = {for (final m in RegExp(r"trf?\('([^']+)'").allMatches(src)) m[1]!};
    expect(keys.length, greaterThan(12));
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, 20);
    for (final f in files) {
      final s = ((json.decode(f.readAsStringSync()) as Map)['s'] as Map).cast<String, String>();
      expect([for (final k in keys) if (s[k] == null) k], isEmpty, reason: f.path);
      expect(s['와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.'], contains(s['나중에']!), reason: f.path);
      expect(s['나중에 프로필의 「학습 자료 내려받기」에서 받을 수 있어요.'], contains(s['학습 자료 내려받기']!), reason: f.path);
    }
  });
}
