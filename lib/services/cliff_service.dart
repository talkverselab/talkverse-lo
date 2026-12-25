import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/embed_env.dart';

/// 라오어 절벽 기준(2026-12-08 산출, data/cliff/lo_cliff_summary.json 의 plain): 누적 55/60/70/80% 에 닿는 순위가 R1~R4 의 끝, R5 는 1,500위에서 끊는다.
/// 자료 `lo_cliff_words.json` 의 구간(g)·끝(ends)과 같아야 한다 — 시험 cliff_test 가 맞춰 본다. 경계를 바꾸면 tools/cliff/to_app.py 와 함께.
const int kWordCap = 1500;
const List<int> kWordCliffs = [306, 408, 716, 1268];
const List<double> kWordCliffPct = [55, 60, 70, 80];
const double kWordCapPct = 82.7;

/// 화면 이름(사용자 2026-12-01): R1~R5 → L0·L0·L1·L2·L3(사용자 2026-12-03 「L0~L4 로 합침」 — L0A·L0B 구분을 없앰, 구간 끝값은 그대로). 내부 키는 R1~R5 그대로(저장된 학습 기록).
const List<String> kCliffNames = ['L0', 'L1', 'L2', 'L3', 'L4']; 

/// 단어 → 절벽구간(R1~R5) 조회. 데이터 = assets/data/wordsets/lo_cliff_words.json(`tools/cliff/to_app.py`).
/// 순위 밖이면서 회화에 있는 단어는 'C'(회화) 로 본다.
class CliffService {
  CliffService._();
  static final CliffService instance = CliffService._();

  final Map<String, int> _rank = {};
  final Set<String> _conv = {};
  Future<void>? _loading;

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final j = json.decode(await tvBundle.loadString('assets/data/wordsets/lo_cliff_words.json')) as Map<String, dynamic>;
      for (final m in (j['words'] as List).cast<Map<String, dynamic>>()) {
        _rank[m['w'] as String] = m['r'] as int;
      }
      for (final m in (j['conv'] as List).cast<Map<String, dynamic>>()) {
        _conv.add(m['w'] as String);
      }
    } catch (_) {}
  }

  int? rankOf(String word) => _rank[word.trim()];

  /// 'R1'~'R5' · 'C'(2,000위 밖 회화 단어) · null(모름).
  String? regionOf(String word) {
    final r = _rank[word.trim()];
    if (r != null) return regionOfRank(r);
    return _conv.contains(word.trim()) ? 'C' : null;
  }

  static String regionOfRank(int rank) {
    for (var i = 0; i < kWordCliffs.length; i++) {
      if (rank <= kWordCliffs[i]) return 'R${i + 1}';
    }
    return 'R5';
  }

  static const regions = ['R1', 'R2', 'R3', 'R4', 'R5', 'C'];

  static Color colorOf(String region) => switch (region) {
        'R1' => AppColors.badges[8],
        'R2' => AppColors.badges[1],
        'R3' => AppColors.badges[4],
        'R4' => AppColors.morakot,
        'R5' => AppColors.thongDeep,
        _ => AppColors.thai,
      };

  static String labelOf(String region) => region == 'C' ? tr('회화') : kCliffNames[int.parse(region.substring(1)) - 1];

  /// 「L0 · 1-109」 식 구간 이름.
  static String rangeLabel(String region) {
    if (region == 'C') return tr('회화');
    final i = int.parse(region.substring(1)) - 1;
    final start = i == 0 ? 1 : kWordCliffs[i - 1] + 1;
    final end = i < kWordCliffs.length ? kWordCliffs[i] : kWordCap;
    return '${kCliffNames[i]} · $start-$end';
  }
}

/// 구간 배지(R1~R5·회화) — 단어 타일·루트 카드 공용.
class RegionBadge extends StatelessWidget {
  final String region;
  final double fontSize;
  const RegionBadge(this.region, {super.key, this.fontSize = 9});

  @override
  Widget build(BuildContext context) {
    final c = CliffService.colorOf(region);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
      child: Text(CliffService.labelOf(region), style: TextStyle(color: AppColors.onFill(c), fontSize: fontSize, fontWeight: FontWeight.w800)),
    );
  }
}
