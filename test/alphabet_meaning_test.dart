import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/core/l10n.dart';
import 'package:lao_universe/screens/alphabet_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 모음 창의 「예시」 줄 — 뜻풀이 묶음에만 있는 뜻도 화면 언어로 나온다(2026-12-26, 한국어가 그대로 나오던 것).
void main() {
  testWidgets('영어 화면의 모음 예시 뜻은 영어', (t) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(() => UiLang.debugSet('ko', const {}));
    UiLang.debugSet('en', const {'모음': 'Vowels'}, content: '{"s":{"~할 것이다":"will"},"t":[]}');
    await t.pumpWidget(const MaterialApp(home: AlphabetScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();
    await t.tap(find.text('Vowels'));
    await t.pumpAndSettle();
    await t.tap(find.text('–ະ').first);
    await t.pumpAndSettle();
    expect(find.text('ຈະ  ·  will'), findsOneWidget);
    expect(find.textContaining('할 것이다'), findsNothing);
  });
}
