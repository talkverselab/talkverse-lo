import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lao_universe/core/embed_env.dart';
import 'package:lao_universe/core/prefs.dart';
import 'package:lao_universe/core/ui_lang.dart';

/// 첫 실행 = 내려받기 → 화면 언어 → 홈(uk 12-25). 고르기 전에 나오는 내려받기 화면도 기기 언어로 보여야 한다(vi 본보기).
/// 고르기 화면 제목은 한국어·영어 두 줄 그대로(제목이 번역되지 않아 겹치지 않음).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('ui_lang_first');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() => dir.deleteSync(recursive: true));

  test('첫 실행 — 고른 값이 없으면 기기 언어로 짐작하고 고르기 화면은 그대로 나온다', () async {
    SharedPreferences.setMockInitialValues({'${storePrefix}_migrated_v1': true});
    await UiLang.init();
    expect(UiLang.guess(), 'en'); // 시험 기기 = en_US
    expect(UiLang.code, 'en');
    expect(UiLang.chosen, isFalse);
    for (final s in ['라오어유니버스', '학습 자료 내려받기', '내려받는 중', '회화 음성 같은 학습 파일이에요. 받아 두면 인터넷이 없어도 들을 수 있어요.', '파일 {0}개 · 약 {1}MB', '와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.', '지금 받기', '나중에', '그만 받고 앱 열기']) {
      expect(UiLang.lookup(s) ?? s, isNot(matches(RegExp('[가-힣]'))), reason: s);
    }
  });

  test('고른 값이 있으면 기기 언어와 상관없이 그것을 쓴다', () async {
    await (await Prefs.getInstance()).setString('ui_lang', 'ko'); // Prefs 는 처음 만든 것을 계속 쓴다 — 그 안에 넣는다
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isTrue);
  });

  test('기기 언어 짐작 — 한국어는 한국어, 없는 말은 영어', () {
    expect(UiLang.guess(const Locale('ko', 'KR')), 'ko');
    expect(UiLang.guess(const Locale('ja', 'JP')), 'ja');
    expect(UiLang.guess(const Locale('tl', 'PH')), 'fil');
    expect(UiLang.guess(const Locale('sv', 'SE')), 'en');
  });
}
