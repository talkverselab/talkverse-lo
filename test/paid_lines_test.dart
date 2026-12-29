import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lao_universe/data/entitlement.dart';
import 'package:lao_universe/data/purchase.dart';
import 'package:lao_universe/screens/curriculum_screen.dart' show openPool;
import 'package:lao_universe/screens/dialogue_screen.dart' show TodayCut;
import 'package:lao_universe/services/curriculum_service.dart';
import 'package:lao_universe/services/dialogue_service.dart';

/// 이용권이 없을 때 유료 회화의 문장이 다른 화면으로 새지 않는다(2026-12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final svc = DialogueService.instance;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await svc.ensureLoaded();
  });
  tearDown(() => Purchase.owned.value = const {});

  Set<String> regionsNow() => {for (final d in svc.all) if (!d.essential) d.region};

  test('첫 화면의 「오늘의 컷」 — 잠긴 편의 첫 대사를 보이지 않는다', () async {
    final paid = svc.all.firstWhere((d) => !d.free);
    svc.setLastOpened(paid.id); // 이용권이 있을 때 읽던 편
    Purchase.owned.value = const {};
    expect(TodayCut.lastOpen(svc), isNull);
    for (final r in regionsNow()) {
      expect(TodayCut.pick(svc, r)!.free, isTrue, reason: r);
    }
    Purchase.owned.value = const {'lang_lo_1m': 0};
    expect(TodayCut.pick(svc, paid.region)!.id, paid.id);
  });

  test('확인 문제의 틀린 보기 — 잠긴 편의 뜻이 섞이지 않고, 문제 수는 그대로', () {
    for (final r in regionsNow()) {
      Purchase.owned.value = const {};
      final pool = openPool(r);
      expect(pool.every(Entitlement.dialogueFree), isTrue);
      for (final d in pool) {
        final ok = {for (final p in [d, ...pool]) for (final t in p.turns) t.ko.trim()};
        final qs = buildQuestions(d, limit: 10, pool: pool, seed: 1);
        expect(qs.length, buildQuestions(d, limit: 10, pool: svc.list(region: r), seed: 1).length, reason: d.id);
        for (final q in qs.where((q) => q.kind == 'meaning')) {
          expect(q.choices.every(ok.contains), isTrue, reason: d.id);
        }
      }
      Purchase.owned.value = const {'lang_lo_1m': 0};
      expect(openPool(r).length, svc.list(region: r).length);
    }
  });
}
