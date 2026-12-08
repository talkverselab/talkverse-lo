# 라오어앱(lo) HANDOFF

_2026-12-08 새 세션. 사용자 지시 「태국어를 그대로 가져와 근데 소수언어 수준으로 만들어」 → 태국어앱 `talkverse-th` f70ca16 을 그대로 복제._

## 정해진 것 (사용자 12-08)
- **바탕 = 태국어앱**(라오어와 문자·성조 체계가 가까움 — 글자표·성조연습·글꼴 구조를 그대로 살릴 수 있다).
- **범위 = 소수언어 수준**(NOTICES 12-03 그리스어 추가 공지 기준): 절벽 낱말 약 1,500 · 회화 150편 · R3(L3)까지 · 내용 검수에 Gemini 단계. 회화 목표는 소수언어 묶음과 같게(L1 40 · L2 30 · L3 나머지 — uz·el 진행을 참고).
- 저장소 `talkverselab/talkverse-lo`(사용자 「깃도 만들어서 푸쉬해놔」). 공개 저장소 — 비밀·개인 정보·전자책 본문·written_by 목록(`~/talkverse/train/`)은 커밋하지 않는다.
- 저장소 안에 CLAUDE.md 를 만들지 않는다 — 운영 사실은 이 파일에.

## 앱 운영 사실
- 이름: Dart 패키지 `lao_universe` · applicationId·번들 ID `com.talkverse.lo` · 폰 이름 「라오어유니버스」 · 로그인 client_id `lo`(통합 모드 `talkverse`) · 딥링크 `talkverse.lo://auth` · 저장 접두 `lo_` · 이용권 언어 `lo`, 상품 `lang_lo_*`(**스토어 미등록**).
- Zealot 앱 이름 **「라오어유니버스」**. **빌드 1(0.1.0+1, 커밋 8ac72f9) https://apps.talkverse.uk/hAfK1/1019 (2026-12-08)** — 태국어 내용 그대로. PC 백업 `D:\OneDrive\app project\lo\lo-latest.apk`, `~/talkverse/BUILD_DONE.tsv` 에 적음, 올린 뒤 flutter clean. 실제 기기에서 켜 보지는 않음.
- 빌드: `flutter build apk --release --build-number=<이전+1>` → `~/bin/zealot-upload build/app/outputs/flutter-apk/app-release.apk "라오어유니버스" -c "<한 줄>"` → PC 백업(scp) → flutter clean. iOS 는 `bash tools/ios_release.sh`(다른 세션 xcodebuild 가 없을 때만).
- uk 에 리뷰 요청 보냄(12-08, 빌드 1 · 서버 lo 자리·client_id 등록·ICON_SPEC·통합 앱 포함 여부).
- 서명: 키 파일 없음 → M6 debug 키 폴백(`~/.android/debug.keystore`, Doppler `ANDROID_DEBUG_KEYSTORE_B64`). 다른 키로 빌드하면 덮어 설치 안 됨. 서명 키는 새로 만들지 않는다.
- 아이콘: 공용 생성기 `~/talkverse/branding/make_icon.py ລ --font "/System/Library/Fonts/Supplemental/Lao Sangam MN.ttf" --index 0`(라오어 이름 ລາວ 의 첫 글자). uk 의 ICON_SPEC 표에 lo 줄 추가를 uk 에 알릴 것.
- 로그인: 서버에 client_id `lo`·`talkverse.lo` 가 등록돼야 됨(uk 확인 필요).
- GitHub Actions: 태국어의 `.github/workflows/`(release·ios-testflight)는 서명 secret 없이는 실패해 첫 푸시 전에 뺐다(필요하면 `git -C ~/talkverse/th show f70ca16:.github/workflows/release.yml` 로 되살리고 secret 등록).

## 아직 태국어 그대로인 것 (복제 직후)
- **화면 내용 전부**: 회화(R0~R4 250편)·낱말·글자표·성조연습·L0 문장·언어감각·문법·말하기 시험·외래어, 글꼴(`thai_font.dart`), 사전(`thai_dict_service`), 기기 음성·음성 인식 `th-TH`, 화면 문구 속 「태국어」.
- **서버 주소는 태국어 자리를 읽기만 한다**: `art/th`(그림·음성·장면), `art/script/th`(원고), `api/curriculum/th`, `api/script/th`. 라오어 자료를 넣을 때 함께 `lo` 로 돌린다.
- 올리기 도구는 막아 둠(태국어 서버 자료를 덮지 않게): `tools/script_publish.py`(PREFIX `script/lo` + `LAO_READY = False`), `tools/tts/pack.py`(맨 위 sys.exit), `tools/i18n/pack_content.py`(`script/lo` 로 바꿈). `tools/tts/run_all.py`·`tools/tone_pipeline/`·`tools/review_html.py` 는 아직 th 경로.
- 화면 언어 목록(`lib/core/ui_lang.dart`): 태국어앱 것 그대로라 **라오어(lo)가 들어 있고 태국어(th)가 없다**. 공지대로라면 lo 를 빼고 th 를 넣어야 하는데 th 번역 묶음이 없다 → 라오어 내용이 들어갈 때 th 묶음을 Fable 로 옮기고 바꾼다.
- `test/`·`integration_test/` 는 태국어 자료 기준(패키지 이름만 바꿈).

## 12-08 사용자에게 받은 일
0. 「IOS가 우선이야」「ID만들어 주면 App Store Connect 에 바로 추가할게」 → 단독 iOS 빌드·TestFlight 업로드를 먼저. 번들 ID 는 export 때 포털에 자동 등록 → 사용자가 앱 레코드 생성 → 업로드.
1. 「전체 빌드해」 → 안드로이드 빌드 1 → Zealot. iOS 는 단독 빌드 대신 통합 앱(uk)으로 가는 것이 지금 규칙이고, 단독으로 올리려면 App Store Connect 에 `com.talkverse.lo` 앱 레코드가 먼저 있어야 한다(사용자).
2. 「uk앱에 리뷰도 요청하고」 → 빌드 뒤 uk 에 리뷰 요청.
3. 「안드로이드 아이콘 앱도 미리 만들어놔」 → 아이콘 생성(위).
4. 「깃도 만들어서 푸쉬해놔」 → `talkverselab/talkverse-lo`.

## 다음 할 일 (사용자 지시를 받고)
- 절벽 v1: 라오어 말뭉치 → 상위 1,500 낱말·구간(uz `tools/cliff/cliff_uz.py` 방식).
- 회화: Claude 밑글 그대로(12-03 밤 공지 — 젬마 바꿔쓰기 없음) → Gemini 검수 → 앱 자료·서버(주소 lo 전환과 함께).
- 라오어 글자표·성조(태국어 화면 구조 재사용), 글꼴(Lao Sangam/Noto Sans Lao), 기기 음성 `lo-LA`(기기에 없을 수 있음 — 확인).
- 출시국 43개국(`~/talkverse/LAUNCH_COUNTRIES.md`): 라오스는 동남아 11에 들어 있음. 첫 출시는 한국.

## uk 리뷰(12-08, 빌드 1)
- 뼈대 복제는 좋음. **지금 빌드는 심사에 낼 수 없다**(이름만 라오어) — TestFlight 내부 시험은 괜찮고, 「심사에 제출」은 내용이 라오어가 된 뒤. 올리기 도구 막아 둔 것은 그대로.
- 바꾸는 차례: ① 글자와 발음(라오 자음 27·모음·성조 6) ② L0 자주 쓰는 문장 ③ 절벽 낱말 약 1,500(빈도 산출부터, 커버리지 55/60/70/80% 변곡점) ④ L1 회화(Claude 밑글 → Gemini 검수) ⑤ 언어감각·문법(태국어 틀에서 다른 곳만: 문장 끝 말·높임·분류사) ⑥ 화면 문구의 「태국어·방콕」 전부 ⑦ 음성은 맨 뒤(기기 TTS 에 라오어가 없을 수 있음 — 없을 때 알림은 uz 방식).
- **그 전까지 태국어 내용이 보이는 메뉴는 숨긴다 — 빌드에 태국어가 한 줄도 안 보이게.**
- 읽을 것: `~/talkverse/READY/_uk_common.md`(12가지), NOTICES 맨 위(첫 실행 흐름·내려받기 문구·시뮬레이터 .queue). `~/talkverse/READY/lo.md`(uk 가 만들어 둠, 판정 보류) 9칸을 채울 것.
- 서버(client_id lo·딥링크·art/lo·script/lo·curriculum/lo): 운영 배포라 사용자가 uk 창에서 「배포해」 해야 함. NOTICES·홈페이지·현황에는 lo 들어감(26개). 통합 앱은 라오어 내용 + uk 판정 뒤.
- M4 Gemini 크롬: 포트 **9271**, 프로필 `~/chrome-gemini-lo`(12-08 켬, 구글 로그인은 사용자가 직접). 터널 `ssh -fN -L 9271:127.0.0.1:9271 macmini4`. 작업이 끝나면 직접 끈다.
- iOS: App Store Connect 앱 레코드 사용자 생성(12-08). 단독 빌드 2612081446 업로드.
- **iOS TestFlight 업로드 끝(12-08 14:58, 빌드 2612081446, 0.1.0)** — 태국어 내용 그대로라 내부 시험용. IPA 백업 PC `D:\OneDrive\app project\lao_universe\ios\`. 내부 테스트 그룹 추가는 사용자.
- GitHub `talkverselab/talkverse-lo`(공개) — 12-08 맥제어 세션이 만들고 첫 푸시. 그때 `.gitignore` 가 3줄로 줄어 Flutter 규칙을 되살림.

## 절벽·회화 진행 (2026-12-08)
- **절벽 v1 산출(확정 전 — 사용자에게 물어 둠)**: `~/venvs/lo/bin/python tools/cliff/cliff_lo.py ~/corpus/lo/raw ~/corpus/lo/out` → `data/cliff/`(top2500 plain·balanced, summary). 낱말 쪼개기 = 사전식(laonlp, `~/venvs/lo`). 말뭉치 `~/corpus/lo/raw`: 웹 문장 약 25.8만 줄(416만 낱말) + 구어(강연 자막) 785줄(4.6만 낱말)뿐. 웹 문장 큰 파일 하나는 서버가 느려 일부(약 6만 줄)만 받음 — 이어받기 `curl -C -`.
  - plain(기준 후보): 누적 55/60/70/80% = 306 · 408 · 716 · 1,268위, 상위 1,500 = 82.7%. balanced(구어 90배 가중): 186 · 259 · 491 · 930, 상위 1,500 = 86.8%.
  - 한계: 웹 문장이 뉴스·행정·상품 글이라 ຫວຽດນາມ·ຜະລິດ·ແຂວງ 같은 낱말이 위에 오고, 사전에 없는 말이 조각(ສະ·ປະ·ກະ·ສຳ)으로 흩어져 순위에 들어온다 → 가르칠 목록은 순위표를 읽어 조각·고유명사·행정 낱말을 빼고, 회화에 나오는 일상 낱말을 더한다(uz 방식).
- **L1 회화 40편 확정(12-08)**: 밑글 `data/newconv/draft/l1.txt`(8턴 + 통째 표현 3) → Gemini 검수 8묶음(프롬프트 `python3 tools/newconv_prompt.py <draft> <첫> <끝>`, 보내기 `GEMINI_RAW=1 GEMINI_AUTO=1 GEMINI_CDP_PORT=9271 /usr/bin/python3 tools/gemini_send.py <프롬프트> <저장>`, 답 `data/newconv/gemini/raw/`, 자동 모드) → `data/newconv/review/l1.txt`(줄 끝 출처: gemini 73줄 · draft 247줄).
  - **Gemini 말씨 기준(밑글에 바로 반영)**: 아침 인사도 ສະບາຍດີ · 친구끼리 주어 생략 · 만나다 ເຈີ(ພົບ 글말) · 기다리다 ຖ້າ(ລໍຖ້າ 격식) · 진행 ກຳລັງ(ພວມ 글말) · 부탁 ຊ່ວຍ…ແດ່, ແດ່ 와 ເດີ້ 를 겹치지 않음 · 모르는 사람·손님 응대는 끝에 ເດີ້/ເຈົ້າ(ໄດ້ເຈົ້າ·ມີເຈົ້າ) · 같이 = 동사 뒤 ກັນ · 좋지 ດີເລີຍ · 되묻기 끝말 ຫວາ(검수가 엇갈림: 한 번은 ຫວະ 가 표준이라 했고, 두 번은 ຫວະ 가 거칠다며 ຫວາ 를 권함 → ຫວາ 로 통일, 사용자 검토 때 확인) · 짚는 끝말 ເດ · 감탄 ໂອ້ຍ·ຫະ·ອໍ້(ໂອ້ໂຫ·ຮ້າ·ອ໋ອ 은 태국식).
  - **태국어식이라 피할 말**: ເຊັກບິນ → ເກັບເງິນ · ນ້ຳເປົ່າ/ຂວດ → ນ້ຳດື່ມ/ຕຸກ · ສອງທຸ່ມ → ແປດໂມງແລງ · ຮ້ອຍພັນ → ໜຶ່ງແສນ · ເທົ່ານັ້ນເອງ → ຊື່ໆ · ໃຊ້ເວລາ(구어는 ຕັ້ງ…) · ອັດຕາ → ເລດ · 진 사람 ຜູ້ເສຍ(ແພ້ 는 라오어에서 「이기다」로도 읽힘) · 스님 ຄູບາ · 숫자 ຕົວເລກ · 소모품은 ຂໍ(ຢືມ 아님) · 방 번호는 한 자리씩(ສອງສູນສາມ).
  - 안 받은 제안: l1_sh_05 줄 1 ຈັກກີບ(ເທົ່າໃດ 를 통째 표현으로 가르침) · l1_sh_04 ພະຈັນ · l1_sh_12 줄 1(그대로도 맞다고 함) · l1_sh_21 줄 1 ແມ່ນ 빼기(문형 학습용으로 둠). l1_sh_37 의 ແພ້·ຊະນະ 는 Gemini 가 그대로 두었으나 ແພ້ 뜻이 갈릴 수 있어 사용자 검토 때 다시 볼 것.
- **L2 회화 20/30편 확정(12-08)**: `data/newconv/draft/l2.txt`(12턴 + 통째 표현 3) → Gemini 4묶음 → `data/newconv/review/l2.txt`. 11~20 에서 받은 기준: 결혼식 ງານແຕ່ງດອງ·ງານດອງ(ງານແຕ່ງງານ 은 태국식) · 직장 동료 ໝູ່ຮ່ວມງານ(ເພື່ອນ… 태국식) · …부터 ຕັ້ງແຕ່ · 한 번도 … 없다 = 끝에 ຈັກເທື່ອ · 창구 직원은 물음 끝에도 ເຈົ້າ, 손님이 건넬 때 ນີ້ເຈົ້າ · ກະລຸນາ… 뒤에도 ເດີ້. l2_sh_17 은 끝이 맺어지지 않아 마지막 두 줄을 다시 썼고 그 두 줄은 아직 검수 전(다음 묶음에 같이 보냄). 안 받은 것: l2_sh_17 줄 4 끝의 ນະ. 새로 받은 기준: 어떻게 = ຈັ່ງໃດ(ແນວໃດ·ຍັງໄງ 보다 구어) · 앞일·의지 = ຊິ(ຈະ 보다 구어 — 다만 둘째 묶음에서는 ຈະ 를 그대로 둠, 다음 밑글부터 ຊິ 로 쓴다) · 거절하다 ປະຕິເສດ 는 글말 · 회의 ກອງປະຊຸມ · 탁발 ໃສ່ບາດ · 헷갈리다 ຫຼົງກັນ(ສັບສົນ 은 「복잡하다」) · ແທ້ດ້ວຍ 는 태국식 → ແມ່ນແທ້ເນາະ · 우산 같이 쓰다 ກັ້ງນຳກັນ · 끝말 ສາ 는 세게 들림. 안 받은 것: l2_sh_08 줄 1 ແດ່ເດີ້(앞 검수는 겹치지 말라 함 — 답이 엇갈려 ເດີ້ 만 둠) · l2_sh_09 ແທ້ຫວາ(앞 검수의 ຫວະ 표기와 엇갈려 ແມ່ນແທ້ເນາະ 를 씀) · l2_sh_02 한국어 높임 손질 대부분(뜻 같음).
- **uk 공지(12-08)**: 보류 다섯 언어(lo 포함)의 20개 언어 번역(뜻풀이·화면 문구)은 12-14 에 uk 가 시작을 알린 뒤에 한다. 그 전에는 번역을 시작하지 않는다(회화 작성은 해당 없음).
- 아직 안 한 것: L2 남은 10편(21~30)·L3 밑글 · 한글 독음(rd) 규칙 · 앱 자료 변환(`to_app` — uz `tools/newconv/to_app.py` 참고) · 회화 커버율 세기 · written_by 목록 · 진행률 아티팩트.
