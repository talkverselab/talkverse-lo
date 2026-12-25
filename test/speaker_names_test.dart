// 이름표 — 상대 이름은 역할(ພະນັກງານ 같은 말)이 아니라 사람 이름이고, 화면에는 읽을 수 있는 글자로 나온다(사용자 2026-12-25).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/services/dialogue_service.dart';

void main() {
  test('모든 편의 상대 이름에 한국어 표기가 있고 역할 이름이 남지 않는다', () {
    const roles = {'ພະນັກງານ', 'ແມ່ຄ້າ', 'ຫົວໜ້າ', 'ຊ່າງ', 'ໝໍຢາ', 'ທ່ານໝໍ', 'ເຈົ້າຂອງເຮືອນ', 'ໄກ໌', 'ລູກຄ້າ', 'ປ້າ', 'ເດັກນ້ອຍ', 'ເຈົ້າຂອງຮ້ານ', 'ໝໍແຂ້ວ', 'ຊ່າງຕັດຜົມ', 'ຄູຝຶກ', 'ເຈົ້າໜ້າທີ່', 'ຕຳຫຼວດ', 'ນາຍເຮືອ', 'ນັກສຶກສາ', 'ນັກສຶກສາຝຶກງານ'};
    var n = 0;
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>()) {
      if (!RegExp(r'/R[1-4]/.+\.json$').hasMatch(f.path)) continue;
      final d = Dialogue.fromJson(json.decode(f.readAsStringSync()) as Map<String, dynamic>);
      n++;
      for (final e in d.speakers.entries.where((e) => e.key != 'A')) {
        expect(roles.contains(e.value), isFalse, reason: '${d.id} ${e.value}');
        expect(d.speakersKo[e.key], isNotEmpty, reason: d.id);
        expect(d.speakerName(e.key), d.speakersKo[e.key]); // 한국어 화면
      }
    }
    expect(n, 160);
  });

  test('한국어 표기가 없는 옛 편은 라오어 이름 그대로', () {
    final d = Dialogue.fromJson({'id': 'x', 'region': 'R1', 'speakers': {'A': '{name}', 'B': 'ດາວ'}, 'turns': []});
    expect(d.speakerName('B'), 'ດາວ');
  });
}
