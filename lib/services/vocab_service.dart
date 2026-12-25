import 'dart:convert';

import '../core/embed_env.dart';
import '../core/lao_scope.dart';

/// 낱말 하나 — 라오어 절벽 낱말(`lo_cliff_words.json`).
class VocabEntry {
  final String th; // 라오 글자(칸 이름은 모든 언어앱 공통)
  final String reading;
  final String ko;
  final int rank; // 빈도 순위
  const VocabEntry({required this.th, required this.reading, required this.ko, required this.rank});
}

/// 낱말 찾기 — 회화 문장의 낱말 누르기 · 「새 단어」 · 라오 문자의 예시 단어가 쓴다.
/// 낱말 메뉴를 열기 전(kLoWords=false)에는 비어 있다(뜻을 화면 언어로 옮긴 자료가 아직 앱에 없음).
class VocabService {
  VocabService._();
  static final VocabService instance = VocabService._();

  final Map<String, VocabEntry> _byWord = {};
  Future<void>? _loading;

  Iterable<VocabEntry> get entries => _byWord.values;
  VocabEntry? byLemma(String base) => _byWord[base.trim()];

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    if (!kLoWords) return;
    try {
      final j = json.decode(await tvBundle.loadString('assets/data/wordsets/lo_cliff_words.json')) as Map<String, dynamic>;
      for (final m in (j['words'] as List).cast<Map<String, dynamic>>()) {
        final w = m['w'] as String, ko = (m['ko'] as String?) ?? '';
        if (ko.isNotEmpty) _byWord[w] = VocabEntry(th: w, reading: (m['rd'] as String?) ?? '', ko: ko, rank: m['r'] as int);
      }
    } catch (_) {
      // 자료가 없어도 화면은 뜬다
    }
  }
}
