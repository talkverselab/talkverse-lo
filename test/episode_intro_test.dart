import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/data/entitlement.dart';
import 'package:lao_universe/data/purchase.dart';
import 'package:lao_universe/services/dialogue_service.dart';
import 'package:lao_universe/widgets/episode_grammar_intro.dart';
import 'package:lao_universe/widgets/episode_word_intro.dart';

void main() {
  DialogueTurn turn(int n, String th) => DialogueTurn.fromJson({'num': n, 'th': th});

  test('문법 한 장 — 대사에 나온 항목만, 많이 나온 것부터 다섯 개까지', () {
    final pts = EpisodeGrammarIntro.parse({
      'lessons': [
        {
          'items': [
            {'form': 'ເດີ້', 'nameKo': '남자의 존댓말 끝', 'desc': ''},
            {'form': 'ຂ້ອຍ / ຂ້າພະເຈົ້າ', 'nameKo': '나', 'desc': ''},
            {'form': '…ແມ່ນບໍ', 'nameKo': '~맞죠?', 'desc': ''}, // 틀은 그대로 못 찾으니 뺀다
            {'form': '명사 + 숫자 + 분류사', 'nameKo': '세는 순서', 'desc': ''},
            {'form': 'ຢາກ', 'nameKo': '~하고 싶다', 'desc': ''},
          ],
        },
      ],
    });
    expect([for (final p in pts) p.words.first], ['ເດີ້', 'ຂ້ອຍ', 'ຢາກ']);
    final hits = EpisodeGrammarIntro.hitsOf([turn(1, 'ຂ້ອຍຫິວ'), turn(2, 'ໄປກິນເຂົ້າເດີ້'), turn(3, 'ໄດ້ເດີ້')], pts);
    expect([for (final h in hits) '${h.point.words.first}:${h.count}:${h.turn.num}'], ['ເດີ້:2:2', 'ຂ້ອຍ:1:1']);
  });

  test('L0 낱말은 새 단어에서 빠진다(내부 구간 R1 = 306위까지)', () {
    expect([EpisodeWordIntro.isL0(1), EpisodeWordIntro.isL0(306), EpisodeWordIntro.isL0(307), EpisodeWordIntro.isL0(null)], [true, true, false, false]);
  });

  test('편 잠금 — 무료 표시가 없고 이용권도 없으면 닫힘', () {
    Dialogue d(bool free) => Dialogue.fromJson({'id': 'x', if (free) 'free': true, 'turns': []});
    Purchase.owned.value = const {};
    expect([Entitlement.dialogueOpen(d(true)), Entitlement.dialogueOpen(d(false))], [true, false]);
    Purchase.owned.value = const {'lang_lo_life': 0};
    expect(Entitlement.dialogueOpen(d(false)), isTrue);
    Purchase.owned.value = const {};
  });
}
