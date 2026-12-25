import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 회화 메모의 표현은 그 메모가 달린 줄에 실제로 있다(2026-12-26 — 못 찾은 메모가 마지막 줄에 달려 있던 것).
/// 꼴이 달라 글자로 못 찾는 것은 tools/newconv/note_place.py 의 PLACE 에 턴 번호가 적혀 있다.
void main() {
  test('메모가 표현이 있는 줄에 달려 있다', () {
    final place = {
      for (final m in RegExp(r"\('(\w+)', '([^']+)'\): (\d+)").allMatches(File('tools/newconv/note_place.py').readAsStringSync()))
        '${m[1]}|${m[2]}': int.parse(m[3]!),
    };
    expect(place, isNotEmpty);
    String norm(String s) => s.replaceAll(RegExp(r'[\s?!.,"“”]'), '');
    final bad = <String>[];
    var n = 0;
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>()) {
      if (!RegExp(r'/R\d/.*\.json$').hasMatch(f.path)) continue;
      final d = json.decode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final t in (d['turns'] as List).cast<Map>()) {
        for (final line in (t['note'] as String).split('\n')) {
          if (line.isEmpty) continue;
          n++;
          final lo = line.substring(0, line.lastIndexOf(' = '));
          final at = place['${d['id']}|$lo'];
          final parts = lo.replaceAll(RegExp(r'\([^)]*\)'), '…').split('…').map(norm).where((x) => x.isNotEmpty).map(RegExp.escape);
          final ok = at != null ? at == t['num'] : RegExp(parts.join('.+')).hasMatch(norm(t['th'] as String));
          if (!ok) bad.add('${d['id']} ${t['num']}번 줄 · $lo');
        }
      }
    }
    expect(n, greaterThan(400));
    expect(bad, isEmpty);
  });
}
