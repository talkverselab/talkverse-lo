import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/core/embed_env.dart' as env;
import 'package:lao_universe/embed.dart';
import 'package:lao_universe/screens/start_screen.dart';
import 'package:lao_universe/screens/ui_lang_select_screen.dart';
import 'package:lao_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 켤 때 서버 답이 늦어도 첫 화면은 바로 그려지고, 일이 끝나면 다음 화면으로 넘어간다(uk 12-25).
void main() {
  testWidgets('시작 화면은 아무 준비 없이 그려진다', (t) async {
    await t.pumpWidget(const StartScreen());
    expect(find.text('ລາວ'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('통합 앱 — 서버가 답하지 않아도 embedInit 이 끝나고, 3초 뒤 화면 언어 고르기로 넘어간다', (t) async {
    final dir = Directory.systemTemp.createTempSync('startup_gate');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final asked = <String>[];
    ScriptSync.instance = ScriptSync.forTest(
      dir: Directory('${dir.path}/script'),
      fetch: (url) {
        asked.add(url);
        return Completer<String?>().future; // 끝내 답하지 않는 서버
      },
      baseline: const {'rev': 1, 'files': {}},
    );
    await t.runAsync(() async {
      await embedInit().timeout(const Duration(seconds: 3));
      expect(env.embedded, isTrue);
      await t.pumpWidget(embedApp(onSwitchLanguage: () {}));
      expect(find.byType(StartScreen), findsOneWidget);
      expect(find.byType(UiLangSelectScreen), findsNothing);
      await Future<void>.delayed(ScriptSync.startupWait + const Duration(seconds: 1));
    });
    await t.pump();
    expect(asked, hasLength(1));
    expect(find.byType(StartScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));
}
