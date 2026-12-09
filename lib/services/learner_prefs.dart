import '../core/l10n.dart';
import '../core/ui_lang.dart';
import 'package:flutter/foundation.dart';
import '../core/prefs.dart';

/// 학습자 프로필(「나」) — 일본어앱 learner_prefs.dart 이식(2026-11-02). 글로벌 버전이라 인물 이름을 고정하지 않는다(사용자 지시).
/// 회화의 화자 A = 학습자. 성별 → A 의 목소리(나중엔 장면 그림의 A 도), 이름 → `{name}` 자리.
class LearnerPrefs {
  LearnerPrefs._();
  static const _kName = 'learner_name';
  static const _kGender = 'learner_gender'; // male | female

  static final ValueNotifier<String> name = ValueNotifier('');
  static final ValueNotifier<String> gender = ValueNotifier('male');

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    name.value = p.getString(_kName) ?? '';
    gender.value = p.getString(_kGender) ?? 'male';
  }

  static Future<void> setName(String v) async {
    name.value = v.trim();
    (await Prefs.getInstance()).setString(_kName, name.value);
  }

  static Future<void> setGender(String v) async {
    gender.value = v == 'female' ? 'female' : 'male';
    (await Prefs.getInstance()).setString(_kGender, gender.value);
  }

  static bool get isFemale => gender.value == 'female';

  /// 화자 코드 → 목소리 성별. A = 학습자(프로필), C = 남성 조연, 그 밖(B·D) = 여성.
  static String voiceGender(String speaker) => speaker == 'A' ? gender.value : (speaker == 'C' ? 'male' : 'female');

  /// 본문의 `{name}` 치환. 이름이 없으면 자리표시 「○○」.
  /// [ko] = 뜻풀이 줄(화면 언어로 옮긴 뒤 부른다) — 이름이 없으면 한국어 화면은 「나」(조사 맞춤), 다른 언어는 「학습자」 번역.
  static String fill(String text, {bool ko = false}) {
    if (!text.contains('{')) return text;
    final has = name.value.trim().isNotEmpty;
    String n = has ? name.value.trim() : '○○';
    if (ko && UiLang.code == 'ko') {
      text = text.replaceAllMapped(RegExp(r'\{name\}(이에요|이야|이|가|은|는|을|를|과|와|의)?'), (m) => _withParticle(has ? n : null, m[1] ?? ''));
    } else if (ko && !has) {
      n = tr('학습자');
    }
    return text.replaceAll('{name}', n).replaceAll(RegExp(r'\{(country|city|lang)\}'), '○○');
  }

  /// 한국어 조사 맞춤 — 이름이 없으면(null) 「나」 꼴(내가·나는·나를·나와·내).
  static String _withParticle(String? n, String p) {
    if (n == null) {
      const me = {'이': '내가', '가': '내가', '은': '나는', '는': '나는', '을': '나를', '를': '나를', '과': '나와', '와': '나와', '의': '내', '이에요': '나예요', '이야': '나야'};
      return me[p] ?? '나$p';
    }
    if (p.isEmpty) return n;
    final c = n.codeUnitAt(n.length - 1);
    final bat = c >= 0xAC00 && c <= 0xD7A3 && (c - 0xAC00) % 28 != 0;
    const pair = {'이': ['이', '가'], '가': ['이', '가'], '은': ['은', '는'], '는': ['은', '는'], '을': ['을', '를'], '를': ['을', '를'], '과': ['과', '와'], '와': ['과', '와'], '이에요': ['이에요', '예요'], '이야': ['이야', '야']};
    final q = pair[p];
    return n + (q == null ? p : (bat ? q[0] : q[1]));
  }
}
