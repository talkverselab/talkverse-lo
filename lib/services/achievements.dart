import 'package:flutter/foundation.dart';

import '../core/prefs.dart';
import 'dialogue_service.dart';

/// 한 갈래의 달성률 — 한 것 / 전체.
class AchArea {
  final String key, emoji, title, unit;
  final int done, total;
  const AchArea(this.key, this.emoji, this.title, this.done, this.total, this.unit);
  double get rate => total <= 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get pct => (rate * 100).round();
  bool get complete => total > 0 && done >= total;
}

class AchBadge {
  final String id, emoji, title, how;
  final bool earned;
  const AchBadge(this.id, this.emoji, this.title, this.how, this.earned);
}

class AchSnapshot {
  final List<AchArea> areas;
  final List<AchBadge> badges;
  final int streak, studyDays;
  const AchSnapshot(this.areas, this.badges, this.streak, this.studyDays);
  int get earned => badges.where((b) => b.earned).length;

  /// 전체 달성률 — 갈래마다 같은 무게.
  int get overall => areas.isEmpty ? 0 : (areas.fold<double>(0, (s, a) => s + a.rate) / areas.length * 100).round();
}

/// 달성률과 배지(사용자 2026-12-03, 베트남어앱 `achievements.dart` 를 옮김).
/// 기록은 회화 저장소를 그대로 읽는다. 공부한 날은 여기 [touch] 로 적는다.
class Achieve {
  Achieve._();

  /// 기록이 바뀔 때마다 오른다 — 화면이 이걸 듣고 다시 그린다.
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);
  static const _kDays = 'ach_days';

  static String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 오늘 공부했음을 적는다 — 어떤 연습이든 한 번 끝내면 부른다.
  static Future<void> touch({DateTime? now}) async {
    try {
      final p = await Prefs.getInstance();
      final s = {...?p.getStringList(_kDays)};
      if (s.add(_day(now ?? DateTime.now()))) await p.setStringList(_kDays, s.toList());
    } catch (_) {}
    tick.value++;
  }

  /// 오늘(또는 어제)까지 이어진 날 수.
  static int streakOf(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      return fallback;
    }
  }

  static Future<AchSnapshot> snapshot({DateTime? now}) async {
    final p = await Prefs.getInstance();

    // 회화 — 끝까지 들은 편(화면 단계별, R0·R1 = L1)
    final svc = DialogueService.instance;
    await _safe(() => svc.ensureLoaded(), null);
    final byLv = <String, List<bool>>{};
    for (final d in svc.all) {
      byLv.putIfAbsent(DialogueService.levelLabel(d.region), () => []).add(svc.isDone(d.id));
    }
    int dn(String lv) => byLv[lv]?.where((x) => x).length ?? 0;
    int tt(String lv) => byLv[lv]?.length ?? 0;
    final dlgDone = byLv.values.fold<int>(0, (s, l) => s + l.where((x) => x).length);
    final dlgAll = byLv.values.fold<int>(0, (s, l) => s + l.length);

    final days = {...?p.getStringList(_kDays)};
    final streak = streakOf(days, now ?? DateTime.now());

    return build(dlg: {for (final lv in ['L1', 'L2', 'L3', 'L4']) lv: (dn(lv), tt(lv))},
        dlgDone: dlgDone, dlgAll: dlgAll, streak: streak, studyDays: days.length);
  }

  /// 숫자 → 갈래·배지(시험하기 쉽게 따로 뗌).
  static AchSnapshot build({
    required Map<String, (int, int)> dlg,
    required int dlgDone,
    required int dlgAll,
    required int streak,
    required int studyDays,
  }) {
    final areas = [
      for (final e in dlg.entries)
        if (e.value.$2 > 0) AchArea('dlg_${e.key}', '💬', '${e.key} 회화', e.value.$1, e.value.$2, '편'),
    ];
    bool has(String k) => areas.any((a) => a.key == k && a.complete);
    final badges = [
      AchBadge('dlg1', '💬', '첫 회화', '회화 한 편 끝까지 듣기', dlgDone >= 1),
      AchBadge('dlg10', '🗨️', '회화 10편', '회화 10편 끝까지 듣기', dlgDone >= 10),
      AchBadge('dlg30', '📗', '회화 30편', '회화 30편 끝까지 듣기', dlgDone >= 30),
      AchBadge('dlg50', '📚', '회화 50편', '회화 50편 끝까지 듣기', dlgDone >= 50),
      AchBadge('dlg100', '🗂️', '회화 100편', '회화 100편 끝까지 듣기', dlgDone >= 100),
      AchBadge('dlgL1', '🥉', 'L1 정복', 'L1 회화를 모두 듣기', has('dlg_L1')),
      AchBadge('dlgL2', '🥈', 'L2 정복', 'L2 회화를 모두 듣기', has('dlg_L2')),
      AchBadge('dlgAll', '🏆', '회화 정복', '회화를 모두 듣기', dlgAll > 0 && dlgDone >= dlgAll),
      AchBadge('streak3', '✨', '3일 연속', '3일 이어서 공부하기', streak >= 3),
      AchBadge('streak7', '🔥', '7일 연속', '7일 이어서 공부하기', streak >= 7),
      AchBadge('streak30', '🌟', '30일 연속', '30일 이어서 공부하기', streak >= 30),
      AchBadge('all', '👑', '라오어 유니버스', '모든 갈래를 100% 채우기', areas.isNotEmpty && areas.every((a) => a.complete)),
    ];
    return AchSnapshot(areas, badges, streak, studyDays);
  }
}
