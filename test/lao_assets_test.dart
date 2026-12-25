import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/services/cliff_service.dart';
import 'package:lao_universe/services/dialogue_service.dart';

/// 앱에 싣는 자료는 라오어뿐 — 태국어앱에서 갈라 온 자료가 다시 섞이지 않게(2026-12-25).
void main() {
  final thai = RegExp(r'[\u0E01-\u0E5B]'); // 태국 글자(바트 표시 ฿ U+0E3F 포함)

  test('라오 문자 — 자음 27자, 3분류', () {
    final c = ((json.decode(File('assets/data/alphabet/lo_alphabet.json').readAsStringSync()) as Map)['consonants'] as List).cast<Map>();
    expect(c.length, 27);
    expect(c.every((x) => ['high', 'mid', 'low'].contains(x['cls'])), isTrue);
  });

  test('절벽 구간 — 코드의 경계가 낱말 자료의 구간과 같다', () {
    final j = json.decode(File('assets/data/wordsets/lo_cliff_words.json').readAsStringSync()) as Map;
    expect(j['ends'], [...kWordCliffs, kWordCap]);
    for (final w in (j['words'] as List).cast<Map>()) {
      expect(CliffService.regionOfRank(w['r'] as int), w['g'], reason: '${w['w']}');
    }
    expect([for (var i = 1; i <= 5; i++) CliffService.labelOf('R$i')], ['L0', 'L1', 'L2', 'L3', 'L4']);
    expect(CliffService.rangeLabel('R1'), 'L0 · 1-306');
    expect([for (var i = 0; i <= 4; i++) DialogueService.levelLabel('R$i')], ['L1', 'L1', 'L2', 'L3', 'L4']);
  });

  test('앱에 싣는 자료와 화면 코드에 태국 글자가 없다(화면 언어 번역 묶음은 다른 언어 글자라 뺀다)', () {
    final files = [
      for (final f in Directory('assets').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.json') && !f.path.contains('/i18n/')) f,
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart')) f,
    ];
    final bad = <String>[];
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (thai.hasMatch(lines[i].replaceAll('ภาษาไทย', ''))) bad.add('${f.path}:${i + 1}');
      }
    }
    expect(bad, isEmpty);
  });

  test('화면 문구에 태국 이야기가 남아 있지 않다(방콕·th-TH·자음 44)', () {
    final old = RegExp('방콕|시스템 th-TH|자음 44|Bangkok|バンコク|曼谷|บางกอก|ບາງກອກ');
    final files = [
      for (final f in Directory('assets/data/i18n').listSync().whereType<File>()) f,
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart')) f,
    ];
    expect([for (final f in files) if (old.hasMatch(f.readAsStringSync())) f.path], isEmpty);
  });
}
