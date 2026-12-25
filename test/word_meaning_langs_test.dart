import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/core/l10n.dart';
import 'package:lao_universe/widgets/lemma_chips.dart';

/// 낱말·표현의 뜻이 화면 언어마다 그 뜻의 번역 그대로 나온다(2026-12-26).
/// 화면 문구 번역이 앞서 나오거나(회사 → Office), 옮긴 글자를 다시 옮기는 일(main → principal)이 생기면 걸린다.
void main() {
  Map<String, dynamic> read(File f) => json.decode(f.readAsStringSync()) as Map<String, dynamic>;

  final alphabet = read(File('assets/data/alphabet/lo_alphabet.json'));
  final words = <String>{
    for (final c in (alphabet['consonants'] as List).cast<Map>()) c['meaning'] as String,
    for (final v in (alphabet['vowels'] as List).cast<Map>()) v['exampleKo'] as String,
  };
  // 회화 메모 「ລາວ = 뜻 · 쓰는 때」 의 뜻
  final phrases = <String>{
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>())
      if (RegExp(r'/R\d/.*\.json$').hasMatch(f.path))
        for (final t in (read(f)['turns'] as List).cast<Map>())
          for (final line in ((t['note'] as String?) ?? '').split('\n'))
            if (line.contains(' = ')) line.substring(line.lastIndexOf(' = ') + 3).split(' · ').first,
  };

  tearDown(() => UiLang.debugSet('ko', const {}));

  for (final (code, _, _) in UiLang.langs) {
    if (code == 'ko') continue;
    test('$code — 뜻 번역이 그대로 나온다', () {
      // 라오어 화면은 뜻풀이 묶음이 없어 영어를 쓴다(ui_lang.dart)
      final dir = Directory('data/i18n/content_tr/${code == 'lo' ? 'en' : code}');
      final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      final content = <String, dynamic>{for (final f in files) ...read(f)};
      UiLang.debugSet(code, UiLang.parse(File('assets/data/i18n/$code.json').readAsStringSync()), content: json.encode({'s': content, 't': []}));
      final bad = <String>[];
      for (final ko in {...words, ...phrases}) {
        final want = content[ko], got = showText(ko);
        if (want == null || got != want || showText(got) != got) bad.add('$ko → $got (뜻 번역: $want)');
      }
      expect(bad, isEmpty);
    });
  }

  test('칩의 짧은 뜻은 먼저 옮기고 나서 자른다', () {
    UiLang.debugSet('ja', const {}, content: '{"s":{"뒤, 후, 등(신체)":"後ろ、後、背中"},"t":[]}');
    expect(shortGloss('뒤, 후, 등(신체)'), '後ろ');
    UiLang.debugSet('ko', const {});
    expect(shortGloss('뒤, 후, 등(신체)'), '뒤');
  });

  test('볼 낱말과 표현이 실제로 있다', () {
    expect(words.length, greaterThan(40));
    expect(phrases.length, greaterThan(400));
  });

  test('낱말 표에 철자만 다른 같은 낱말이 없다', () {
    String norm(String w) => w.replaceAll('ໜ', 'ຫນ').replaceAll('ໝ', 'ຫມ').replaceAll('ຫລ', 'ຫຼ').replaceAll('ໍາ', 'ຳ');
    final seen = <String, String>{}, twice = <String>[];
    for (final w in (read(File('assets/data/wordsets/lo_cliff_words.json'))['words'] as List).cast<Map>()) {
      final k = norm(w['w'] as String);
      if (seen.containsKey(k)) twice.add('${seen[k]} · ${w['w']}');
      seen[k] = w['w'] as String;
    }
    expect(twice, isEmpty);
  });
}
