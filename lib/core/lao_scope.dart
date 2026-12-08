/// 라오어 내용이 아직 없는 메뉴를 가리는 스위치(2026-12-08).
///
/// 이 앱은 태국어앱에서 갈라 왔다. 지금 라오어로 들어 있는 것은 **회화 150편과 커리큘럼**뿐이고,
/// 글자와 발음 · L0 자주 쓰는 문장 · 낱말 · 문법/언어감각 · 성조 · 말하기 시험 · 옛 스토리(학습 탭) ·
/// 바로 문장 · 복습 · 청크 검색 · 키보드연습 · 부록은 태국어 자료다 → 메뉴 자체를 뺀다(빈 화면·「준비 중」으로 남기지 않음).
/// 라오어 자료가 들어가는 대로 해당 스위치를 true 로.
const bool kLoStory = false; // 학습 탭 · 홈 「오늘의 학습」 카드 · 복습(옛 스토리 L1~L3 턴)
const bool kLoBasics = false; // L0 문장 · 문자와 발음 · 문자 · 성조 · 성조연습 · 바로 문장
const bool kLoGrammar = false; // 문법 · 언어감각
const bool kLoWords = false; // 절벽 단어 · 단어장
const bool kLoSpeaking = false; // 문장 말하기 · OPI
const bool kLoExtras = false; // 청크 검색 · 키보드연습 · 부록 · 내 코스
const bool kLoReading = false; // 한글 독음 표시 설정(독음 자료가 아직 없음)
const bool kLoFonts = false; // 글꼴 고르기(묶인 글꼴이 태국 글자용)
const bool kLoLetters = true; // 라오 문자(자음 27 · 모음) — assets/data/alphabet/lo_alphabet.json
