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
