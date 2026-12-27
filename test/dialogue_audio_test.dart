import 'package:flutter_test/flutter_test.dart';
import 'package:lao_universe/services/content_sync.dart';
import 'package:lao_universe/services/dialogue_audio.dart';
import 'package:lao_universe/services/dialogue_service.dart';

void main() {
  test('녹음 글 ↔ 원고 — 부호·빈칸·이름 자리는 무시, 말이 바뀌면 안 맞음', () {
    expect(audioFitsScript('ໂອ້, ອາເລັກ! ມາຊື້ເຂົ້າໜຽວ.', 'ໂອ້, {name}! ມາຊື້ເຂົ້າໜຽວ.'), isTrue);
    expect(audioFitsScript('ໄດ້ ແຕ່ຢ່າຊື້ດົນ', 'ໄດ້. ແຕ່ຢ່າ ຊື້ດົນ…'), isTrue);
    expect(audioFitsScript('ໂອ້, ອາເລັກ! ມາຊື້ເຂົ້າໜຽວ.', 'ໂອ້, {name}! ມາຊື້ໝາກໄມ້.'), isFalse);
    expect(audioFitsScript('ເຂົ້າ', 'ເຂົາ'), isFalse, reason: '성조 부호가 다르면 다른 말');
    expect(audioFitsScript('ໄວໆ', 'ໄວ'), isFalse);
  });

  test('대사가 바뀐 줄은 새 글을 보이고 옛 녹음을 쓰지 않는다', () {
    addTearDown(() => ContentSync.instance.audioIndex = {});
    Map<String, AudioLine> v(String s, String ko) => {for (final k in ['m', 'f']) k: AudioLine('k', 1000, s, '', '', ko)};
    ContentSync.instance.audioIndex = {
      'x': {1: v('ຂ້ອຍມັກເຈົ້າ.', '좋아해.'), 2: v('ຂອບໃຈ, ອາເລັກ!', '고마워, 알렉스!'), 3: v('ໄປ!', '갑시다!')},
    };
    final d = Dialogue.fromJson({
      'id': 'x', 'title': 't', 'speakers': {'A': '{name}', 'B': 'ນິດ'},
      'turns': [
        {'num': 1, 'speaker': 'A', 'th': 'ຂ້ອຍຮັກເຈົ້າ.', 'ko': '사랑해.'},
        {'num': 2, 'speaker': 'B', 'th': 'ຂອບໃຈ, {name}!', 'ko': '고마워, {name}!'},
        {'num': 3, 'speaker': 'B', 'th': 'ໄປ!', 'ko': '가자!'},
      ],
    });
    final a = DialogueAudio.instance;
    expect([for (final t in d.turns) a.line('x', t.num, scripts: [t.th]) != null], [false, true, true]);
    expect([for (final t in d.turns) a.line('x', t.num, scripts: [d.view(t).th]) != null], [false, true, true]);
    expect([for (final t in d.turns) d.view(t).th], ['ຂ້ອຍຮັກເຈົ້າ.', 'ຂອບໃຈ, ອາເລັກ!', 'ໄປ!']);
    expect([for (final t in d.turns) d.view(t).ko], ['사랑해.', '고마워, 알렉스!', '가자!']);
  });
}
