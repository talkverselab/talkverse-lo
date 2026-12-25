import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/core/lao_scope.dart';
import 'package:lao_universe/screens/main_screen.dart';
import 'package:lao_universe/screens/progress_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 홈 — 폰·태블릿 폭에서 넘치지 않고, 라오어에 있는 메뉴만 보인다(2026-12-25 태국어 화면을 지운 뒤).
void main() {
  for (final size in const [Size(360, 780), Size(1180, 820)]) {
    testWidgets('홈 ${size.width.toInt()}px', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: MainScreen()));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      expect(find.text('라오 문자'), findsOneWidget);
      expect(find.text('절벽 단어'), kLoWords ? findsWidgets : findsNothing);
      if (size.width > 1000) expect(find.text('왼쪽에서 메뉴를 고르면 여기에 열려요'), findsOneWidget);
      await t.tap(find.text('진행'));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      expect(find.byType(ProgressScreen), findsOneWidget);
      await t.tap(find.text('프로필'));
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      expect(find.text('천천히 꾸준히', skipOffstage: false), findsWidgets);
    });
  }
}
