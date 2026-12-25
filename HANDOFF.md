## ▶ 지금 (2026-12-25 저녁, world 계정)
1. **빌드 8(0.1.0+8, 커밋 cef14e9) Zealot https://apps.talkverse.uk/hAfK1/1538** (12-25). 서명 키는 전과 같음(debug, a27f9b30…). PC 백업은 PC 재개 뒤(APK 는 clean 으로 지움 — 다시 빌드하거나 Zealot 에서 받기). 기기에서 켜 보지는 않음.
   **아이폰 TestFlight 빌드 2612251808(0.1.0, 같은 커밋 cef14e9) 업로드 성공(12-25 18:10)** — 애플 처리 뒤 보임(처리 끝은 확인 안 함). 심사 제출 안 함. IPA 는 지움(PC 백업 없음). 만든 법: `git worktree add --detach <임시 폴더> <커밋>` → build_turn.sh 로 그 안의 `tools/ios_release.sh --no-pc`. iOS 빌드가 `Package.resolved` 두 개를 지움(커밋 안 함).
2. **서버 rev 34**(파일이 없는 태국어 5개를 목록에서 뺌) · **rev 33 올림**: 음성과 상관없는 12편 + 번역 묶음 20개(새 문구 197개, 중국어 번체 회화 문장부호는 전각으로). 올린 뒤 다시 받아 대조 일치. 올리기 전 사본 = `~/talkverse/READY/lo_resume_20261225/srv32`.
3. **다시 녹음 대기 46편 89줄** = `~/talkverse/READY/rerecord/lo.tsv`, 막아 둔 목록 `data/newconv/hold_rerecord.txt`(새 녹음이 올라가면 줄을 지우고 script_publish). 사용자 결정: l3_lv_02·l3_lv_13 은 다시 녹음할 때까지 앱에도 옛 대사(to_app.py KEEP_OLD, data/newconv/old/) — 녹음 뒤 KEEP_OLD 를 비우고 다시 돌리기.
4. 대사를 고친 뒤 새 한국어만 옮기기 = `tools/i18n/tr_missing.py <작업 폴더>`. claude 를 부르는 도구는 세션의 CLAUDE_CONFIG_DIR(없으면 ~/.claude-world)을 씀.
5. **다음 빌드에 들어갈 것(빌드 8 에는 없음)**: 켜자마자 시작 화면(`StartScreen`, 「ລາວ」 + 도는 표시)을 그리고, 서버 원고(3초까지)·그림 목록(8초까지)은 그 뒤에 함께 받음(`embed.dart` `_startupWork`, 단독·통합 앱 같은 코드). 시험 `test/startup_gate_test.dart`. 기기에서 시간을 재 보지 않음 — 빌드 뒤 새로 설치해 확인할 것.
6. **내려받기 묻기(다음 빌드)**: 「나중에」 뒤에는 같은 판이면 다시 묻지 않고, 프로필 설정 「학습 자료 내려받기」에서 이어 받음. 서버에 그림이 하나도 없어(음성만, 한 성별 1,800개) 「그림」 대신 「학습 자료」로 적음. 크기는 음성 300개를 재서 장당 42 → 32KB(73 → 56MB). 학습자 성별을 바꾸면 판이 달라져 켤 때 한 번 더 물음. 시험 `test/sync_consent_test.dart`.
7. **서버 rev 35**: 화면 문구 묶음 `i18n/<코드>.json` 20개를 처음으로 올림(전에는 목록에만 있고 파일이 404 — 문구를 바꾼 빌드에서 서버 원고 받기가 통째로 실패할 수 있었음). 앞으로 새 문구를 넣으면 `script_publish.py --only=i18n/ --publish`. 옛 문구는 빌드 8 이 쓰므로 `extra_keys.json` 에 남김. 올리기 전 목록 사본 `~/talkverse/READY/lo_backup_rev34_20261225/`.

# 라오어앱(lo) HANDOFF

_2026-12-08 새 세션. 사용자 지시 「태국어를 그대로 가져와 근데 소수언어 수준으로 만들어」 → 태국어앱 `talkverse-th` f70ca16 을 그대로 복제._

## 문화 점검 (12-25, 사용자 지시 — 목록만)
- 목록 = `~/talkverse/READY/culture/lo.md`(도구 `tools/culture_review.py`). 회화 문장은 아직 고치지 않음 — 사용자가 고른 뒤 고치고, 제미나이 검수 → 바뀐 줄만 20개 언어 번역 → 서버 올림.
- **사용자 결정(12-25, 고르는 창)**: ① 상·중 35건 고치기(하 28건은 목록에만) ② 배우는 사람이 자기 나라를 말하는 대사의 「한국」 → 「우리나라」(김치·불고기처럼 한국이 이야깃거리인 편은 그대로) ③ 연애 편의 상대는 「닛」 한 사람으로, 친구로 나오는 팁은 다른 이름으로 ④ 태블릿 첫 화면은 「ລາວ」 글자 표시 그대로. 순서: 고침 → 제미나이 검수 → 바뀐 줄 20개 언어 번역 → 사본·rev 기록 뒤 서버 올림. 빌드 없음.
- 화면에 남아 있던 「방콕」 보기 글과 태국 문구 사전 찌꺼기는 고침, `lao_assets_test` 가 지킴.

## 절벽 낱말 뜻 20개 언어 (12-25)
- 검수 끝난 한국어 뜻 1,346개를 20개 언어로 옮김(Opus 5.6, `tools/i18n/gloss_tr.py` → `data/cliff/tr/<코드>.json` {순위: 뜻}). 빈 값·한글 남음 0, 표본 22개를 7개 언어로만 읽어 봄 — 원어민 검수는 없음.
- 앱 자료 `lo_cliff_words.json` 도 검수된 한국어 뜻으로 다시 만듦(1,346개). 번역은 **아직 앱에 안 이음**, 메뉴도 꺼 둠(kLoWords).
- 메뉴를 열기 전에: ① 번역을 화면에 잇기 ② 옛 철자(ຫນ·ຫມ·ຫລ → ໜ·ໝ·ຫຼ) 맞추기 ③ 새 화면 문구 6개 번역.

## 태국어 자료·숨긴 화면 정리, 안드로이드 구독 (12-25, 사용자 결정 「모두 고치기」 — uk 전달)
- **지운 것**(되돌리기 = `git show cd2721d:<경로>`): 태국어 자료(단어·성조·코스·문법·OPI·L0 문장·빈도표), 그 자료만 쓰던 화면 34개와 딸린 코드·시험, 태국 글꼴 2종(Kanit·BaiJamjuree), 태블릿 첫 화면의 태국 사원 그림 `scene_home.jpg`(그 자리는 「ລາວ」 표시 — 라오스 그림이 생기면 `main_screen.dart` `_PaneEmpty`), 안 쓰게 된 부품 5개(녹음·음성 인식·음높이·영상·csv)와 iOS 마이크 설명 두 줄. 묶음 자료 10.3MB → 2.0MB(커밋 8f9fd10 + cbc724b, 앞 커밋 하나만으로는 앱이 맞물리지 않음).
- **남긴 스위치**(`lib/core/lao_scope.dart`): kLoWords·kLoGrammar·kLoReading(꺼짐), kLoLetters(켜짐). L0·문법·성조·말하기를 라오어로 만들면 태국어앱의 지금 화면을 가져온다.
- **절벽 경계가 태국어 숫자(106·419·661·1139)였던 것**을 라오어(306·408·716·1268, 1,500위까지)로 고침. 「앱 소개」 글도 라오어 말뭉치 기준. 낱말 메뉴를 열기 전이라 화면에 보인 적은 없음.
- **시험이 지킴**: `lao_assets_test`(자료·코드에 태국 글자 없음, 경계 = 자료) · `home_test`(폰·태블릿 폭 홈).
- **남은 것**: ① 새 화면 문구 6개(앱 소개 4·독음 2, 지금은 가려진 자리) 20개 언어 번역 — 낱말 메뉴를 열 때. ② 서버 원고 목록에 태국어 파일 5개(grammar 3·opi·sentences)가 남음 — 다음 일괄 빌드 뒤 uk 가 뺀다. 그때까지 `script_publish.py` 가 목록에 그대로 둔다(KEEP) — 「빠짐」으로 나오지 않음. ③ 화면 문구 번역 묶음 20개는 서버에 안 올림. ④ 다음 빌드 때 Podfile.lock 이 바뀜, 기기에서 확인한 적 없음.
- **안드로이드 구독**: 사기 직전에 Play 에 물어 살아 있는 옛 구독을 넘김(월 → 연 이중 결제 막기), 스토어가 돌려준 구독은 3일은 열어 둠. 실구매 확인은 아직.

## 회화 이름표 rev 32 (12-25, 사용자 지시 — NOTICES 맨 위)
- 역할(직원·장사꾼·팀장…)로만 적힌 상대에게 라오스 사람의 흔한 이름을 지음: **42편**(필수 회화 04·07·09, 나머지 39편). 대사·뜻·장면은 그대로, 성별은 이미 만든 음성과 같게. 이름표 = `data/newconv/names.tsv`(라오어·한국어·성별), 20개 언어 = `data/i18n/content_tr/<코드>/names.json`(`tools/i18n/names_tr.py`, Opus 5.6).
- 편 파일에 `speakersKo` 칸을 더해 이름을 화면 언어로 보임(`dialogue_service.dart` `speakerName`) — **다음 빌드부터**. 빌드 7 은 라오 글자 이름이 그대로 보임.
- 되돌리기 목록 `data/newconv/server_backup_20261225b/index.json`(rev 31). `to_app.py` 는 이제 인자를 주면 돌지 않고, 필수 회화 파일을 지우지 않음. 음성 배역표(`tools/tts/cfg.py`)에 새 이름을 같은 목소리로 넣음.

## 필수 회화 10편 서버 올림 rev 31 (12-25, 사용자 승인 uk 창)
- tv_01~10: Fable 원고 → 제미나이 검수(Opus 5.6 이 판단, 8곳 받음·32건 안 받음, `data/newconv/gemini/tv/decisions.json`) → 확정본 `data/newconv/review/tv.txt` → Opus 5.6 번역 20개 언어 × 225항목(`data/i18n/content_tr/<코드>/tv.json`) → 서버 rev 30 → **31**, 다시 읽어 대조 끝. 되돌리기: `data/newconv/server_backup_20261225/index.json`(rev 30 목록)을 새 rev 로 올림.
- 고칠 때: 확정본 고침 → `python3 tools/newconv/tv_to_app.py` → 바뀐 줄 번역 → `python3 tools/i18n/pack_content.py --upload` → `python3 tools/script_publish.py --only=dialogues/ --publish` → script_rev.json 커밋.
- **뱃지 코드 넣음(12-25, 다음 일괄 빌드에 들어감)**: `series` 가 있는 편은 회화 첫 화면 맨 위 줄에 「★ 필수」로 모이고 L1 주제 목록·편수에서 빠짐(`dialogue_service.dart` `essentials`, `dialogue_screen.dart`, 시험 `test/essential_test.dart`). 이미 깔린 빌드 7 에서는 L1 생활 목록에 보통 편으로 보임. 스토어 문안 편수 150 → 160(필수 10 · L1 40 · L2 30 · L3 80). 음성·그림 없음. 실제 기기에서 확인 안 함.
- `flutter test` 실패 5건 고침(12-25): 다섯 건 모두 시험이 태국어앱 값(`th_` 저장 접두·태국어 편 id·권한 `th`)이라 라오어 값으로 맞춤. `paywall_gate` 시험도 같은 까닭으로 시험용 판을 안 읽고 통과하던 것을 바로잡음. 성조연습 자료(`tone_drill.json`)는 아직 태국어 것(메뉴 가림) — `kLoBasics` 를 켜면 시험이 문장 대조를 다시 요구함. 앱 쪽은 번역 묶음 저장 이름을 `th_i18n_content_*` → `lo_…` 로 바꿈(통합 앱에서 태국어 묶음과 덮어쓰던 것, 옛 파일은 이름만 옮김).
- 기기 저장 폴더 `Application Support/th` → `lo`(12-25, 본보기 fil f25700c `adoptLegacy`): 단독 앱에서만 옛것을 한 번 옮기고 통합 앱에서는 옛 `th` 를 건드리지 않음. 외래어 퀴즈 틀린 낱말도 `lo_` 접두로 저장. 접두 없이 남긴 것은 언어 코드가 키에 든 사용 기록(usage_log)과 전 언어 공용 이용권·로그인뿐. 시험 `test/store_names_test.dart`.
- 화면 문구 묶음 `i18n/*.json` 20개는 서버(rev 31)가 빌드 7 보다 옛 판 — 이번 승인 밖이라 안 올림.
- 아티팩트 「라오어 필수 회화」는 world 계정 것이라 debug 계정 세션에서 못 고침. 검수판 페이지 = `docs/tv_essential.html`.
- 다음: 낱말 뜻 한국어 검수(`data/cliff/lo_top1500_ko.tsv`, 9226 차례 도구) → 20개 언어 번역. 번역·검수 판단 모델은 Opus 5.6.

## 필수 회화 10편 밑글 (12-21, uk 전달·사용자 지시)
- `data/newconv/draft/tv.txt` — Fable 작성 tv_01~10(숫자·시간·요일·돈·큰 숫자 + 세는 말·호칭·성조·시제·묻고 답하기), 편마다 `?|주제|고른 까닭`. 한 장 보기 생성 `python3 tools/tv/make_page.py docs/tv_essential.html`, 아티팩트 「라오어 필수 회화」 https://claude.ai/artifact/ALQuSY5mU5kAhVF9KfT2Mt
- 검수·번역·서버 올림은 12-25 에 끝남(위). 빌드·음성·그림은 사용자 지시 전까지 안 함.

## 지금 상태 (12-13, 외부 앱 리뷰 수정 · 빌드 7)
- 빌드 7(0.1.0+7) Zealot https://apps.talkverse.uk/hAfK1/1370 · PC 백업 lo-0.1.0-7.apk·lo-latest.apk. 커밋 1e8a8ba(리뷰 수정) + Gradle 커밋.
- **안드로이드 빌드 도구**: Flutter 3.50.1 이 Gradle 9.3.1·AGP 9.1.1 이상을 요구 → 올림(Kotlin 2.4.0, `kotlin-android`·kotlinOptions 뺌, ja 와 같은 꼴). 릴리스 키(key.properties)가 없어 아직 debug 키로 서명(키는 새로 만들지 않음 — 스토어 키는 사용자 결정).
- 고친 것: 결제(예외·복원 시간 제한·영수증 400 만 버림·종합 이용권 칸 합치기·기한 지난 구독), 이용 기록(공용 원본·로그인 때만·로그아웃 비움), 결제창(닫기·「설정」 해지·환불 스토어 정책·L2~ 기호), 계정(시간 제한·삭제 창 구독 안내·이메일 로그인 「심사·테스트용」), 내려받기(묻고 시작·나중에=멈춤·언어 바꿔도 안 뜸), 시작 대기 6초·8초, 태국어 저장소 콘텐츠 받기 끔, 서버 원고 판별 파일·목록 한 번에, 뒤로 가면 소리 멈춤, 듀오 옆 여백, 문제 풀이 뒤로 가기 확인, 홈 연속 칩·프로필 박힌 글자, 진행 탭 0/0 가림, 이름 자리 알렉스·스텔라(ອາເລັກ·ສະເຕລລາ), Noto Sans Lao·줄 높이 1.55, 방침 링크 공용(talkverse.uk/privacy/), APK 설치·마이크 권한·자체 업데이트 코드 뺌, iOS 권한 문구 영어+ko.lproj, 스토어 문서 다시 씀.
- **남김**: 구독 기한 기기 계산(서버 확인 필요, ko·vi 도 그대로) · 안드로이드 구독 바꾸기 값(추정) · PrivacyInfo.xcprivacy · 스토어 정식 서명 키 · 라오어 전용 방침 페이지(uk) · 화면 확인 컷(새 Flutter 에서 찍기 신호가 안 나옴, iOS 빌드는 통과).
- L0 상황 지도: 해당 없음(라오어 L0 과정 없음 — 지도 그림 /art/map/lo/l0_town.jpg 는 서버에 있음).
- 그 밖 남은 일: 낱말 뜻 한국어 검수 · 회화 음성 · 장면 그림 · 라오 문자 성조·소리표.

## 지금 상태 (12-10 저녁, uk 화면 리뷰 2차 통과 · 빌드 6)
- 빌드 6(0.1.0+6) Zealot https://apps.talkverse.uk/hAfK1/1313 · PC 백업 lo-0.1.0-6.apk·lo-latest.apk(ssh 별칭 `pc` 는 이름 풀이 실패 → `Administrator@100.127.143.37` 로 보냄).
- 화면 문구 20개 언어 979/979, 회화 뜻풀이·커리큘럼·글자 번역 빠짐 0.
- **남은 것**: ① 낱말 뜻 한국어 검수(`data/cliff/lo_top1500_ko.tsv`, Gemini — M4 크롬 로그인 필요) → 20개 언어 번역 → `kLoWords = true` ② 회화 음성(라오어 TTS) ③ 장면 그림(지금 이모지 자리표, 문법 세션 차례) ④ 라오 문자 성조 6·소리표, 원어민 검토.
- 다음 빌드: pubspec 버전과 `--build-number` 를 함께 올린다.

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
- **L2 회화 30편 확정(12-08)**: `data/newconv/draft/l2.txt`(12턴 + 통째 표현 3) → Gemini 6묶음 + 17편 재검수 → `data/newconv/review/l2.txt`. 11~20 에서 받은 기준: 결혼식 ງານແຕ່ງດອງ·ງານດອງ(ງານແຕ່ງງານ 은 태국식) · 직장 동료 ໝູ່ຮ່ວມງານ(ເພື່ອນ… 태국식) · …부터 ຕັ້ງແຕ່ · 한 번도 … 없다 = 끝에 ຈັກເທື່ອ · 창구 직원은 물음 끝에도 ເຈົ້າ, 손님이 건넬 때 ນີ້ເຈົ້າ · ກະລຸນາ… 뒤에도 ເດີ້. l2_sh_17 은 끝이 맺어지지 않아 마지막 두 줄을 다시 써서 재검수를 받음(고칠 것 없음). 21~30 에서 받은 기준: 했느냐(지난 일) ໄດ້+동사 · 두다 ເອົາໄວ້ · 줄이다 …ໜ້ອຍລົງ · 좋은 생각 ດີຄືກັນເນາະ(ຄວາມຄິດດີ 는 직역투) · 여기다 ຖືວ່າ · 할머니 ແມ່ຕູ້(ແມ່ເຖົ້າ 는 장모) · 사람에게 ມັນ 은 거칢 · 스님께 손대다 ຈັບຕ້ອງ. 안 받은 것: 물음 끝말을 ບໍ່ 로 쓰라는 제안(ບໍ 가 맞음) · l2_sh_22 줄 1 ແດ່ເດີ້ · l2_sh_25 ເຂົ້າປຽກເສັ້ນ(여기는 죽 ເຂົ້າປຽກ 이 맞음). 안 받은 것: l2_sh_17 줄 4 끝의 ນະ. 새로 받은 기준: 어떻게 = ຈັ່ງໃດ(ແນວໃດ·ຍັງໄງ 보다 구어) · 앞일·의지 = ຊິ(ຈະ 보다 구어 — 다만 둘째 묶음에서는 ຈະ 를 그대로 둠, 다음 밑글부터 ຊິ 로 쓴다) · 거절하다 ປະຕິເສດ 는 글말 · 회의 ກອງປະຊຸມ · 탁발 ໃສ່ບາດ · 헷갈리다 ຫຼົງກັນ(ສັບສົນ 은 「복잡하다」) · ແທ້ດ້ວຍ 는 태국식 → ແມ່ນແທ້ເນາະ · 우산 같이 쓰다 ກັ້ງນຳກັນ · 끝말 ສາ 는 세게 들림. 안 받은 것: l2_sh_08 줄 1 ແດ່ເດີ້(앞 검수는 겹치지 말라 함 — 답이 엇갈려 ເດີ້ 만 둠) · l2_sh_09 ແທ້ຫວາ(앞 검수의 ຫວະ 표기와 엇갈려 ແມ່ນແທ້ເນາະ 를 씀) · l2_sh_02 한국어 높임 손질 대부분(뜻 같음).
- **L3 회화(12-08 시작, 목표 80편 = 도메인 다섯 × 16편, 편당 14턴)**: 소수언어 확정 계획(12-02, L3 는 턴 수 제한 없이 도메인별)에 맞춰 `data/newconv/draft/l3.txt` 에 도메인 id 로 씀 — tr 여행 · lf 생활 · lv 연애 · fr 친구·문화 · wk 일·공부. 반영 도구 `python3 tools/newconv_apply.py l3 <첫 편 id> <바꿈.tsv>`. **80편 전부 확정(12-08) = 여행 16 · 생활 16 · 연애 16 · 친구·문화 16 · 일·공부 16 → 회화 합계 150편(L1 40 · L2 30 · L3 80), 전부 Gemini 검수 반영**(`review/l3.txt`). 11~20 에서 받은 기준: 일정이 빠듯하다 = ໜ້ອຍໂພດ·ບໍ່ພໍ(ຟ້າວ 는 사람이 서두름) · 몸살 ປວດເມື່ອຍຕົນໂຕ · 보험 청구 ເບີກ · 집배원 ພະນັກງານໄປສະນີ · 표정이 굳다 ເຄັ່ງ(ຄຽດ 은 화남) · 좋은 생각 ໂອ້ ດີເນາະ. 21~30: 공유기 ເຣົາເຕີ · 인터넷 끊김 ເນັດຫຼຸດ · 시동 ສະຕາດ(ຕິດ 은 태국식) · 여권 구어 ພາດສະປອດ · 문자 받다 ໄດ້ຮັບຂໍ້ຄວາມ · 옷은 ໂຕ 로 셈. 31~40: 울다 ໄຫ້(ຮ້ອງໄຫ້ 는 글말) · 합장 ນົບ(ນົບໄຫວ້ 는 태국말 섞임) · …높이 ພຽງ… · 톡 ແຊັດ · 좋아하지 않다 ບໍ່ໄດ້ມັກ(ບໍ່ມັກ 은 싫다) · 우리나라 것 ບ້ານເຮົາ · 아주머니는 젊은이를 ຫຼານ 이라 부름 · 플러그 ປັກໄຟ · ຊ້າ 는 한 글자(ໂຕດຽວ). l3_lv_03 은 끝이 물음으로 끝나 마지막 줄을 다시 씀(검수 전 한 줄). 안 받은 것: l3_lf_08 줄 5 ດົນບໍ່(물음 끝말은 ບໍ) · 선생님 ນາຍຄູ(L1·L2 에서 ອາຈານ 을 그대로 둔 것과 맞춤 — 사용자 검토 때 확인) · ນັດບອດ 풀어 쓰기. 41~50: 마음에 드는 말 ເວົ້າຖືກໃຈ · 마음 쓰다 ຫ່ວງໃຍ · 술은 구어로 ກິນ · ໝ 합자로 씀(ຫມ 아님) · 사랑한다는 말 ຄຳບອກຮັກ · 스트레스 구어 ຄຽດ · 뒤집힘 ກັບດ້ານ · 카덩은 ຕອບແທນບຸນຄຸນ. 안 받은 것: 웃음 ຮາໆ(지금까지 ຮ່າໆ 로 통일) · 표적 공 ລູກແກ່ນ(L1 에서 받은 ລູກນ້ອຍ 유지) · l3_lv_09 줄 1 호칭 ພໍ່ແມ່. 51~60: 스님이 먹다 ສັນ · 축원 ສູດຂວັນ · 돈거래 ກູ້ຢືມ · 없다(찾아도) ບໍ່ເຫັນ · 놀람 ພຸ້ນເດ · ຜິດໃຈ 는 서운하다. ⚠ 51~55 묶음 답은 물음 끝말을 전부 ບໍ່ 로 고치라고 했는데 틀린 제안이라 하나도 받지 않음(ບໍ 가 맞음), 새벽 4시 ຕີ່ສີ່ 표기도 받지 않음(ຕີສີ່). 61~70: 상사 앞에서 「저」 = ຂ້ານ້ອຍ(l3_wk_03 만 반영 — 면접 l3_wk_01·선생님과의 대화는 ຂ້ອຍ 그대로, 사용자 검토 때 맞출지 확인) · 고객 응대 ມີຫຍັງໃຫ້ຮັບໃຊ້ບໍເຈົ້າ · 시험 걱정 ກັງວົນ(ຢ້ານ 은 무섭다). 71~80: 한 사람에 하나씩 ຄົນລະ… · 임금 ເຈົ້າຊີວິດ · 싸다 ຖືກກວ່າ · 소리 끊김 ຂາດໆຫາຍໆ · 인터넷 안 됨 ເນັດບໍ່ແລ່ນ · 뒤집다 ປີ້ນ · 덕분에 ຍ້ອນ. 받지 않은 것: 타캑이 싸완나켓 가는 길이 아니라는 지적(13번 국도 위라 맞음) · 책 세는 말 ເຫຼັ້ມ(ຫົວ 유지) · 복사 ກັອບປີ້(ຖ່າຍເອກະສານ 유지) · ສະລະ 철자(ສະຫຼະ 유지) · ລໍຖ້າ(ຖ້າ 유지). ⚠ ຂ້ານ້ອຍ: 61~70 답은 상사 앞에서 쓰라고 했고 76~80 답은 너무 무겁다며 ຂ້ອຍ 로 하라고 함 — 서로 어긋나서 l3_wk_03·08·12·15 는 ຂ້ານ້ອຍ 그대로 둠, 사용자 검토 때 하나로 정할 것. 받은 기준: 저희 쪽 ທາງເຮົາ · 찾으러 오다 ມາຮັບເອົາ · 아슬아슬 ຫວຸດຫວິດ(ສ່ຽງ 은 위험) · 길가 ແຄມທາງ · 요리하다 ເຮັດແນວກິນ · 물독 ໄຫນ້ຳ·바가지 ໂອ(ໂອ່ງ·ຂັນ 은 태국식) · 타이어 ຢາງລົດ · 관공서 창구에는 손님도 끝에 ເຈົ້າ. 안 받은 것: 왕복 ໄປ-ກັບ 붙임표.
- ⚠ **L1 편 수**: 12-02 확정은 소수언어 L1 20편인데 여기는 40편을 썼다(km 세션도 차이를 적어 둠). 남는 20편을 L1 에 둘지 L3 로 옮길지는 사용자 확인 필요 — 합계 150편은 그대로(L1 40 + L2 30 + L3 80).
- **뜻풀이 번역 시작(12-08 20:40 uk 공지 — 사용자 지시로 12-14 대기를 풂)**: 새 회화 150편의 한국어(제목·장면·대사 뜻·통째 표현) 2,985항목을 20개 화면 언어(de en es fil fr hi id it ja kk km mn ms my nl pt th uz vi zh-Hant)로, Sonnet 하위 에이전트 동시에 2개. 차례 en → ja → zh-Hant → es → 나머지. 도구: `tools/i18n/newconv_extract.py`(확정본 → `data/i18n/content_src/newconv.json`) · `tools/i18n/newconv_work.py split|status <코드>|merge <코드>`(조각 `data/i18n/work_lo/src/newconv_00~09.tsv`, 번역 `data/i18n/work_lo/<코드>/`, 합친 원고 `data/i18n/content_tr/<코드>/newconv.json`) · 지침 `data/i18n/NEWCONV_BRIEF.md`. 언어 하나가 끝나면 status 0 확인 → merge → 커밋 → READY/lo.md 에 n/20. 서버 반영은 `python3 tools/i18n/pack_content.py --upload`(script/lo/i18n_content/<코드>.json — 통째 표현 메모는 뜻·쓰임 번역으로 다시 짜서 싣는다). 낱말 뜻풀이는 원본(절벽 낱말의 한국어 뜻)이 생긴 뒤. `data/i18n/content_src/`·`content_tr/` 의 다른 파일(dialogues 등)은 태국어앱에서 온 것이라 라오어 내용이 아니다.
- 아직 안 한 것: 한글 독음(rd) 규칙 · 앱 자료 변환(`to_app` — uz `tools/newconv/to_app.py` 참고) · 회화 커버율 세기 · written_by 목록 · 진행률 아티팩트.

## 12-08 밤 — 회화를 앱 자료로 · 서버 주소 th → lo (사용자 「서버접근 및 수정허용」)
- **회화 150편이 앱에 들어감**: `python3 tools/newconv/to_app.py` — 확정본 → `assets/data/dialogues/R1~R3/<주제>/<id>.json`(L1→R1 40 · L2→R2 30 · L3→R3 80), 태국어 편 301개는 지움, pubspec 회화 폴더 줄도 맞춤. 주제: L3 는 id 도메인, L1·L2 는 제목·장면 낱말로 고름(안 걸리면 life). 무료 = L1 앞 절반 + L2·L3 주제마다 첫 편. `rd`(한글 독음)·`lemmas` 는 빈 칸. 통째 표현은 그 표현이 나오는 턴의 note.
- **앱이 읽는 서버 주소를 전부 lo 로**: art/lo(그림·장면·음성 — 아직 비어 있음), art/script/lo, api/script/lo, api/curriculum/lo, i18n_content. 개인정보 주소(talkverse/th/privacy)는 그대로 — 홈페이지 lo 쪽이 생기면 바꾼다.
- **서버에 올린 것**: 원고 `script/lo` rev 30(회화 150편 + index — 문법·L0 문장·말하기 시험은 목록에만 있고 파일은 태국어앱 것이라 올리지 않음) · 뜻풀이 묶음 `script/lo/i18n_content/` 8개 언어(새 회화는 en·ja 만 들어 있음). 턴 번호 잠금은 라오어 편으로 다시 찍음(`data/review/turn_lock_lo.json`).
- **테스트**: 변환 전부터 실패 4개(curriculum_stage·curriculum_width·opi 권한·tone_drill 기록 키) + 새로 1개(tone_drill 자료 — 성조 연습이 태국어 회화 문장을 가리킴. 성조 연습을 숨기거나 라오어로 바꿀 때 함께).
- **절벽 낱말 한국어 뜻**: `data/cliff/lo_top1500_ko.tsv`(순위·라오어·품사·뜻·비고, plain 상위 1,500 — 하위 에이전트가 닮, 검수 전). 비고: 조각 157 · 고유 25 · 외래 27 · 불확실 15. 20개 언어로 옮기기 전에 조각·불확실을 거르고 검수 모델에 한 번 보일 것. 지침 `data/cliff/GLOSS_KO_BRIEF.md`.
- **아직 태국어인 것**: 글자와 발음 · L0 문장 · 낱말 · 문법/언어감각 · 성조 · 말하기 시험 · `assets/data/dialogues/L1~L3.json`(옛 스토리) · 화면 문구의 「태국어」. 새 빌드는 이 메뉴들을 숨긴 뒤에.

## 12-08 저녁 — 태국어 내용 메뉴 뺌 · 빌드 2
- `lib/core/lao_scope.dart` 의 스위치(kLoStory·kLoBasics·kLoGrammar·kLoWords·kLoSpeaking·kLoExtras, 지금 전부 false)로 홈 구역·퀵메뉴·학습 탭을 가림. 남은 것 = 커리큘럼 카드 + 회화 + 진행·프로필. 옛 스토리 `assets/data/dialogues/L1~L3.json` 은 비움. 커리큘럼 기본값 `assets/curriculum_lo.json`(to_app.py 가 씀, 3단계 = R1·R2·R3).
- 테스트: 남은 실패 5개 = 처음부터 실패 4 + 성조 연습 자료 1. data_assets 의 옛 스토리 검사는 skip.
- **빌드 2(0.1.0+2, fb3de21) Zealot https://apps.talkverse.uk/hAfK1/1115 (12-08 밤, DB 가 살아난 뒤 올림, BUILD_DONE 적음)**: APK 는 PC `D:\OneDrive\app project\lo\lo-0.1.0-2.apk`·`lo-latest.apk`, M6 `~/apk_keep/lo-build2.apk`. **Zealot 에는 못 올림** — zealot-postgres 가 「No space left on device」(colima VM 디스크)로 재시작 중. 살아나면 `~/bin/zealot-upload ~/apk_keep/lo-build2.apk "라오어유니버스" -c "…"` → BUILD_DONE.tsv.
- 실제 화면은 아직 켜 보지 않음 — 진행·프로필·회화·커리큘럼 화면 안의 「태국어」 문구와 태국 글자 장식은 화면을 찍어 확인할 것.
- ⚠ `build/` 는 디스크 정리 때 통째로 지워진다(12-08 번역 중간 파일이 날아감) — 작업 파일을 build/ 아래 두지 말 것. 번역 작업 폴더는 `data/i18n/work_lo/`(gitignore).

## 12-08 밤 — 낱말 자료를 앱 형식으로
- `tools/cliff/to_app.py` → `assets/data/wordsets/lo_cliff_words.json`(1,328낱말 — 조각 157·불확실 15 뺌, 구간 끝 306·408·716·1268·1500, 독음 rd 빈 값, conv 빈 목록). 절벽 단어 화면과 구간 조회(`cliff_service`)가 이 파일을 읽는다.
- **낱말 메뉴는 아직 꺼 둠**(`kLoWords = false`) — 한국어 뜻이 검수 전이다. 검수 뒤 tsv 를 고치고 to_app.py 를 다시 돌린 다음 스위치를 켠다. 단어장(VocabHub)·`th_top1000.csv`·`th_obec_basic.json`·`th_loanwords.json` 은 여전히 태국어 — 단어장은 따로 확인하고 열 것.
- 뜻풀이 번역 6/20(en·ja·zh-Hant·es·de·fr 서버 올림). 독일어: 이웃 너이 호칭이 01 조각만 du, 나머지는 Sie(안 고침).

## 12-08 밤 — 뜻풀이 번역 20/20
- 새 회화 2,985항목 × 20개 언어 전부 `data/i18n/content_tr/<코드>/newconv.json` 에 합치고 서버 묶음 올림. TR_DONE.tsv 적음. 검사 둘(짝 수·낱말 메모 앞머리)은 서버 묶음 기준 라오어 메모 0곳. 묶음에 태국어앱의 옛 항목이 8개 언어(en es fil id ja ms vi zh-Hant)에 딸려 있고 거기서 15곳이 걸리지만 화면에 안 나온다 — 묶음에서 옛 태국어 항목을 빼는 정리는 안 함.
- 에이전트가 보고한 것 중 내가 고친 줄: zh-Hant 신년회(春酒), fil 사 종이 등, hi 수수료 2만 낍, mn 「식당에서는 계산하다」. 안 고친 것: de 이웃 너이 호칭이 한 조각만 du · it/pt 학습자 대사 일부 남성형 · km 혼례 낱말 풀이(검증 못 함).
- 회화 대사를 고치면 `newconv_extract.py` → `newconv_work.py split` 로 바뀐 줄만 다시 번역해야 한다(원문 키가 바뀜).
- 남은 일: 낱말 뜻 한국어 검수 → 메뉴 열기 → 20개 언어 · 빌드 2 화면 확인(남은 태국어 문구) · 한글 독음 · 글자 메뉴 자료(자음 27·모음·성조 6).

## 12-08 밤 — 빌드 3 · 라오 문자 · 화면 찍기 줄
- **빌드 3(0.1.0+3, 37817b8) Zealot https://apps.talkverse.uk/hAfK1/1134**, PC 백업 `lo-0.1.0-3.apk`, BUILD_DONE 적음.
- 남은 태국어 걷어냄: 진행·회화·프로필·결제·로그인·동기화·업데이트 화면의 태국 글자 장식 → 라오 글자, 「태국어」 → 「라오어」(번역은 옛 키 번역에서 낱말만 바꿔 만듦). 프로필의 글꼴·독음 표시·앱 소개·무대/레벨, 회화 화면의 옛 스토리·어말조사·청크 검색 구역은 `lao_scope.dart` 스위치로 뺌(kLoReading·kLoFonts 추가).
- 기기 음성: `tts_service.dart` `kTtsLang = 'lo-LA'`. 라오어 음성이 없으면 읽지 않고(읽을 시간만큼 머묾) 재생 막대에 `NoVoiceNote` 한 줄. iOS 에는 라오어 음성이 없을 가능성이 높다 — 녹음이 붙기 전에는 무음.
- 라오 문자: `tools/alphabet/build_lo.py` → `assets/data/alphabet/lo_alphabet.json`(자음 27 = 중 8·고 6·저 13, 모음 25). 화면은 태국어 문자 화면을 고쳐 씀(3분류 설명 탭은 태국어 규칙이라 뺌). 한국어 화면이 아니면 한글 소리 대신 소리 기호. 낱말 뜻 번역 `content_tr/<코드>/alphabet.json`. **자료는 검수 전**(특히 모음 본보기 낱말). 성조 6·발음 그림은 아직 없음.
- 화면 찍기: `~/talkverse/READY/shots/wait_turn.sh lo` 로 줄에 섬(앞에 22개). 차례가 오면 20초 기다렸다 시뮬레이터 켜고 `python3 tools/pane_shots.py <UDID> ~/talkverse/READY/shots/lo integration_test/review_shots_test.dart` → 시뮬레이터 끄기 → `wait_turn.sh lo done`.
- 프로필의 개인정보처리방침 글자(`talkverse.uk/talkverse/th/privacy`)는 lo 쪽 페이지가 생기면 바꿈. 업적(진행 탭)에 태국어 갈래가 남았는지는 찍힌 화면으로 확인.

## 12-09~10 — 화면 찍기 1차 결과와 고친 것
- 찍기: `~/talkverse/READY/shots/lo/`(한국어·영어 32장). 시뮬레이터 iPhone Duo 는 화면이 둘이라 `SHOT_DISPLAY=1` 을 줘야 찍힌다(tools/pane_shots.py).
- 고친 것(`9aeafe1`·`ff9da42`): 이용권 혜택 문구를 라오어 범위로 · 장면 설명의 `{name}` 자리 채움(이름 없으면 한국어 「나/내가」, 다른 언어 「Learner」 번역) · 회화 제목·💡메모·뜻 줄을 화면 언어로(이모지 앞붙이·이름 채우기 전에 tr) · 언어를 바꿔도 홈이 한국어로 남던 것(같은 위젯 객체 → 언어 key) · 진행 탭 언어감각·L0 갈래·배지 뺌(kLoStory), 한국어 밖 단위 없이 숫자만 · 「R1」→「L1」 · 커리큘럼 단계 설명 20개 언어(content_tr/*/curriculum.json, 서버 올림).
- 빌드 4 올림(https://apps.talkverse.uk/hAfK1/1211). 2차 찍기에서 회화 제목·메모가 영어 화면에 한국어로 남아 뜻풀이 묶음에서 찾게 고친 뒤 빌드(그 화면은 다음 찍기에서 확인). 라오어 화면 문구 17개·미얀마·크메르·몽골·카자흐·우즈베크 문구는 원어민 확인 필요.
- 12-10 번역 점검: 화면 문구 20개 언어 976/976, 회화 뜻풀이(제목·장면·뜻·메모 조각)·커리큘럼·문자 뜻 20개 언어 빠짐 0. 두 줄 메모 11개가 영어 화면에서 한국어로 남던 것은 줄마다 옮기게 고침(showNote). 남은 번역은 낱말 뜻(한국어 검수 뒤)뿐 — 문자의 한글 독음 칸은 한국어 화면에서만 보이므로 번역하지 않음.

## 12-10 uk 1차 화면 리뷰 반영 · 빌드 5
- 다시 찍음 35장(`READY/shots/lo/`, sheet_1~4, en_check/): 영어 회화 제목·💡 메모·장면 영어 확인, 이용권 상품 줄, 프로필 「Build 5」, 영어 로그인, 글자 설명 창. 장면 그림은 이모지 자리표(문법 세션 차례).
- pubspec 버전을 0.1.0+5 로 올림(찍기 화면 번호가 실제 빌드와 같게). 다음 빌드는 pubspec 과 --build-number 를 함께 올린다.
- 빌드 5 Zealot https://apps.talkverse.uk/hAfK1/1310. **PC 백업 못 함**(scp 끊김, PC 옮기는 중) → PC 돌아오면 다시 빌드해 lo-0.1.0-5.apk·lo-latest.apk.
- 작은 것(공용 문구, uk 에 알림): 「Renews automatically every 1 months」 단수, 커리큘럼 머리 「separate from grammar levels」(lo 는 문법 메뉴 없음).
- 12-25 04:37 문법 세션(2060 VoxCPM2, 사용자 「모두 진행해」 12-21): 앱 회화 전편 첫 음성 — 음성 도구 새로(tools/tts, cfg.py), whisper 가 라오어를 못 읽어 QA 는 Meta MMS(mms_asr.py, ~/.venvs/mms), 감정 칸 없어 문장부호로 어림 — 150/150편 서버에 올림(후처리 2단계), 마지막 QA 나쁨 114조각(가장 나은 판 씀). 작업 폴더 ~/tts_work/lo/run_1221
