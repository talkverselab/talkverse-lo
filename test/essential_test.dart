// 「토크버스 필수 회화」 — series 태그가 있는 편은 회화 첫 화면 맨 위 줄에 「★ 필수」로 모이고 주제 목록에서는 빠진다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/screens/dialogue_screen.dart';
import 'package:lao_universe/services/dialogue_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('필수 회화 10편이 맨 위 줄에 모이고 L1 주제 목록과 겹치지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final svc = DialogueService.instance;
    await tester.runAsync(svc.ensureLoaded);
    final es = svc.essentials['토크버스 필수 회화']!;
    expect(es.map((d) => d.id), [for (var i = 1; i <= 10; i++) 'tv_${'$i'.padLeft(2, '0')}']);
    expect(es.every((d) => d.free), isTrue);
    expect(svc.list(region: 'R1').any((d) => d.essential), isFalse);
    expect([for (final r in DialogueService.levels) svc.count(r)].reduce((a, b) => a + b) + es.length, svc.all.length);

    tester.view.physicalSize = const Size(320, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: DialogueHomeScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('★ 토크버스 필수 회화'), findsOneWidget);
    expect(find.byType(EssentialBadge), findsNWidgets(10));
    expect(tester.takeException(), isNull);
  });
}
