import 'l10n.dart';

/// 이 앱이 가르치는 언어의 값 — 태국어앱과 라오어앱은 같은 코드를 쓰고 **이 파일만 다르다**(2026-12-27).
/// 공통 파일은 ~/talkverse/th 에서 고치고 그쪽 `tools/sync_lo.py` 로 여기에 옮긴다(여기서 고치면 다음에 덮인다). 이 파일은 옮기지 않는다.
class Lang {
  Lang._();

  // ── 이름·주소 ──
  static const code = 'lo';
  static const packageName = 'lao_universe'; // 통합 앱이 부르는 패키지 이름
  static const storePrefix = 'lo_'; // 설정 키·기기 폴더 접두
  static const legacyStore = 'th'; // 단독 앱은 빌드 7 까지 폴더 이름이 th 였다 — 한 번 옮긴다
  static const scheme = 'talkverse.lo'; // 로그인에서 돌아오는 주소
  static const contentTagKey = 'i18n_content_etag_';
  static const legacyProducts = <String, String>{};
  static const privacy = 'https://talkverse.uk/privacy/'; // 라오어 전용 페이지가 없어 Talkverse 공용 방침
  static const tts = 'lo-LA';

  // ── 메뉴·기능(자료가 없는 것은 끈다) ──
  static const hasReading = false; // 독음 자료가 아직 없다
  static const hasGrammar = false;
  static const minLineHeight = 1.55; // 라오 글자는 위아래 부호가 높다(외부 리뷰 12-13)

  // ── 화면 글 ──
  static String get appName => tr('라오어유니버스');
  static String get langName => tr('라오어');
  static String get inUse => tr('라오어 이용 중');
  static String get loginNote => tr('로그인은 선택입니다. 계정 하나로 라오어유니버스와 Talkverse 언어 앱·한자유니버스, talkverse.uk 를 함께 씁니다.');
  static String get sayIt => tr('이 말을 라오어로 해 보세요');
  static String get noVoice => tr('이 기기에는 라오어 음성이 없어 소리가 나지 않아요. 글로 읽어 주세요.');
  static String get scriptHint => tr('예: 비엔티안 호텔에 늦게 도착해서 체크인');
  static List<String> get paidItems => [tr('회화 2·3단계 전 편')];
  static String get freeItems => tr('L1 회화 절반, L2·L3 회화 네다섯 편씩, 라오 문자는 무료');

  // ── 글자 ──
  static const native = 'ລາວ'; // 자막 단추
  static const startWord = 'ລາວ'; // 켜자마자 보이는 화면
  static const studyWord = 'ຮຽນ'; // 커리큘럼 표지
  static const laugh = 'ຮ່າໆ'; // 555
  static const names = ('ອາເລັກ', 'ສະເຕລລາ'); // 이름을 안 넣은 학습자(남·여)
  static const places = {'country': 'ເກົາຫຼີ', 'city': 'ໂຊລ', 'lang': 'ພາສາເກົາຫຼີ'};
  static final letters = RegExp(r'[\u0E80-\u0EFF]+');

  /// 녹음 글과 원고를 견줄 때 — 문장부호·띄어쓰기는 보지 않는다. 성조·모음 부호와 ໆ 는 본다.
  static String audioNorm(String s) => s.replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}ໆ]', unicode: true), '');

  // ── 낱말 ──
  static int wordIndex(String text, String word, [int from = 0]) => word.isEmpty ? -1 : text.indexOf(word, from);
  static Future<void> loadWords() async {}
  static const renamed = <String, String>{};

  /// 라오어 절벽 기준(2026-12-08 산출, data/cliff/lo_cliff_summary.json 의 plain): 누적 55/60/70/80% 에 닿는 순위가 R1~R4 의 끝, R5 는 1,500위에서 끊는다.
  /// 자료 `lo_cliff_words.json` 의 구간(g)·끝(ends)과 같아야 한다. 경계를 바꾸면 tools/cliff/to_app.py 와 함께.
  static const wordCap = 1500;
  static const cliffs = [306, 408, 716, 1268];
  static const cliffPct = <double>[55, 60, 70, 80];
  static const capPct = 82.7;

  // ── 내려받기 크기 어림(파일 하나의 KB) ── 음성 = 서버 파일 300개를 잰 평균(12-25). 그림은 아직 서버에 없어 재지 못한 값
  static const kbCut = 44.0, kbCutLarge = 120.0, kbWord = 18.0, kbVoiceM = 32.0, kbVoiceF = 32.0;
}
