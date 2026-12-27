# 라오어앱 → 태국어 세션: 한 벌로 합칠 때 알아야 할 것 (2026-12-27)

견준 판: lo `88a31c6` · th `19fa11f`(+ 커밋 안 된 파일). 두 폴더의 `lib` 를 파일마다 견주고, 서버 목록은 오늘 읽었다.
「나은 곳」은 코드를 읽고 내린 판단이고 두 앱을 나란히 켜 본 것은 아니다. 그림은 목록의 낱말·제목만 보고 골랐다(그림 자체는 안 봄).

## 0. 먼저 볼 것 — 그대로 합치면 깨지는 곳
1. **녹음 대조**: th `dialogue_audio.dart` 의 `audioFitsScript` 는 태국 글자 밖을 모두 지운다. 라오 글자는 빈 글이 되어 **아무 녹음이나 맞다고 나온다**(두 문장으로 확인). lo 에는 대사를 고치고 다시 녹음하지 않은 46편이 있어 새 글에 옛 소리가 난다. lo `content_sync.dart` 의 유니코드판을 쓰거나 언어별로 나눈다.
2. **안드로이드 서명**: th 는 `android/key.properties`(출시 키)가 있고 lo 는 없어 **debug 키**로 서명한다. 라오어를 th 키로 서명하면 빌드 8 위에 덮어 설치되지 않는다(지우고 다시 깔면 학습 기록이 사라짐). 어느 키로 갈지는 사용자 결정.
3. **태국어 낱말 채우기**: th `SeedLoader` 는 태국어 낱말·문장을 DB 에 넣는다. 라오어에서는 돌리면 안 된다. lo 판은 반대로 옛 태국어 표를 한 번 비운다(`db_version` = 7).
4. **편 번호가 겹침**: `tv_01`~`tv_10` 은 두 앱에 다 있는데 **내용이 다르다**. 서버에 태국어 `tv_01`~`tv_05` 장면 그림이 있어, 편 번호만으로 찾으면 라오어 필수 회화에 태국어 그림이 붙는다. 그림·음성·원고·진도 모두 언어를 함께 봐야 한다.
5. **통합 앱**: `talkverse-app` 이 `thai_universe` 와 `lao_universe` 를 **따로 가져와 한 앱에서 함께** 쓴다(`lib/languages.dart` 의 embed·account·purchase). 한 벌로 만들면 `storePrefix`·`packageName`·`Account.clientId`·`Purchase.lang` 같은 전역 값 하나로는 두 언어를 못 담는다. 글꼴·자료 경로(`packages/lao_universe/…`)도 걸린다. 구조를 정하기 전에 통합 앱부터 볼 것.
6. **앞 기호 떼기**: th `l10n.dart` 의 `_lead`·`_mark` 는 라오 글자를 「앞에 붙은 기호」로 본다. 글자 범위에 `\u0E80-\u0EFF` 를 더한다.

## 1. 라오어가 더 나은 곳
| 파일 | 라오어가 나은 점 |
|---|---|
| `services/script_sync.dart` | 받은 파일 이름에 판(해시)을 붙이고 `state.json` 을 한 번에 바꿔치기한다. 받다가 끊겨도 새 파일과 옛 목록이 섞이지 않는다 |
| `embed.dart` | 준비 단계마다 `_safe` 로 감싸 하나가 실패해도 나머지를 한다. 한 번 물어본 뒤에는 그림 목록을 3초까지만 기다린다(`askedBefore`) |
| `services/content_sync.dart` | 「그만 받기」를 누르면 받던 파일도 바로 끊고, 연결 하나를 이어 쓴다. 학습자 성별이 바뀌면 설정에서 목록을 다시 만든다 |
| `screens/sync_screen.dart` | 설정에서 열었을 때 「연결 실패」「모두 받음」을 따로 보이고, 뒤로 가기로 나가도 받기를 멈춘다 |
| `screens/curriculum_screen.dart` | 문제를 풀다 뒤로 가면 그만둘지 묻는다 |
| `screens/paywall_screen.dart` | 「매월·매년」으로 적고, 가격을 하나도 못 받으면 사기 단추를 숨긴다 |
| `screens/dialogue_*.dart`, `l10n.dart` `showNote` | 뜻을 **먼저 옮기고** 이름을 넣는다(th 는 이름을 먼저 넣어 번역 열쇠와 달라질 수 있음 — 확인 필요). 메모 「표현 = 뜻」은 뜻만 옮긴다 |
| `services/tts_service.dart` | 기기에 음성이 없으면 읽지 않고 읽을 시간만큼 머문다 |
| `core/embed_env.dart` `adoptLegacy` | 옛 저장 이름을 새 이름으로 한 번 옮긴다(2번 표 참고, 라오어에는 꼭 필요) |
| `tools/script_publish.py` | `--only=<경로>`, 다시 녹음 대기 편 막기(`hold_rerecord.txt`), 메모만 고친 옛 대사판(`hold_server/`), 넷씩 함께 올림 |
| `tools/newconv/note_place.py` | 표현 메모를 그 표현이 든 줄에만 달고, 못 찾으면 멈춘다 |
| `tools/i18n/tr_missing.py` | 새로 생긴 한국어만 20개 언어로 옮긴다 |
| 시험 | `sync_consent`·`startup_gate`·`word_meaning_langs`·`alphabet_meaning`·`note_place`·`scene_cut`·`store_names`·`speaker_names`·`ui_lang_first_run` |

**태국어 것을 쓸 곳**: `art_service.dart`(낱말이 정확히 같을 때만 그림, 두 줄에 한 컷으로 그린 편 예외) · `purchase.dart`(구독을 바꾸면 옛 구독을 기기 기억에서 뺌 `afterBuy`; lo 의 `withTimeProration` 지정은 견줘 볼 것) · `l10n.dart` 의 `firstMeaning`(괄호 안 쉼표에서 안 자름, lo `shortGloss` 보다 나음)·`showJoin`·`meaningHas` · `usage.dart` 의 `UsagePause`(녹음도 멈춤) · 내려받기 판 번호가 성별을 바꿔도 그대로인 것 · 본문 받기 시간 제한 · `ios_release.sh` 의 성공 판정(`** EXPORT SUCCEEDED **`) · `DisplayFeatureInset`(lo `avoidDisplayFeatures` 와 같은 일).

**물어본 세 파일**
- `core/lao_scope.dart`: 자료가 없는 메뉴를 가리는 스위치 넷. `kLoWords` false(낱말 뜻 번역이 앱에 없음), `kLoGrammar` false, `kLoReading` false(독음 자료 없음), `kLoLetters` true. 합친 뒤에는 언어별 메뉴 표가 이 일을 하면 된다.
- `screens/start_screen.dart`: 켜자마자 보이는 화면(「ລາວ」 + 도는 표시). th 의 `BootScreen` 과 같은 일이라 글자만 언어별로 두면 된다.
- `services/content_store.dart`: 예전 GitHub 무선 갱신. `remoteEnabled = false` 라 받지 않고, 켤 때 옛 폴더를 지우기만 한다. **버려도 된다.** 쓰는 곳 셋(`embed`, `dev_notes*`, `episode_grammar_intro`)만 정리.

## 2. 언어마다 따로 둘 값
| 항목 | 라오어 값 |
|---|---|
| 앱 이름 / 패키지 | 라오어유니버스 / `lao_universe` |
| 번들 ID·applicationId | `com.talkverse.lo`(iOS·안드로이드 같음). th 는 iOS `com.talkverse.thaiUniverse`, 안드로이드 `com.talkverse.thai_universe` |
| 로그인 | clientId `lo`(통합 앱 `talkverse`), 콜백 `talkverse.lo://auth`, `appLang` `lo` |
| 상품 | `lang_lo_1m`·`_3m`·`_1y`·`_life` + 종합 `all_*`. **시험 상품 `lang_lo_exam_*` 없음**, 옛 상품 이름(`_legacy`) 없음 |
| 저장 이름 | 설정 접두 `lo_`, 폴더 `lo`(빌드 7 까지 `th`), 번역 묶음 `lo_i18n_content_<코드>.json`(빌드 7 까지 `th_…`). **DB 파일 이름은 라오어도 `thai_universe`** — 바꾸면 기록이 사라짐 |
| 서버 | `art/script/lo`, `art/lo/{manifest,scene/manifest,audio/manifest}`, `talkverse.uk/api/curriculum/lo`, `talkverse.uk/api/script/lo` |
| 기기 음성 | `lo-LA` |
| 글꼴 | 라오 글자 NotoSansLao(3개 굵기, OFL), 줄 높이 1.55 이상. 태국 글꼴 고르기 없음 |
| 기본 이름·자리 표시 | ອາເລັກ / ສະເຕລລາ, 나라 ເກົາຫຼີ · 도시 ໂຊລ · 말 ພາສາເກົາຫຼີ. 웃음 555 → ຮ່າໆ |
| 글자 | 자음 27 · 모음 25(`lo_alphabet.json`), 앞에 쓰는 모음 `ເແໂໃໄ`. 3분류 탭 없음 |
| 독음 | 회화 `rd` 가 모두 비어 있음. 한글+성조·로마자 표시는 태국어 성조 자료라 못 씀 |
| 회화 | 160편(L1 50 · L2 30 · L3 80, 그중 필수 `tv_` 10). L0·L4 없음. 무료 39편(L1 30 · L2 4 · L3 5). `lemmas`·`new` 는 모두 비어 있음 |
| 상대 이름 | 편 파일의 `speakersKo`(한국어 이름 → 화면 언어로 옮김). th 는 `i18n/speaker_names.json` 표 |
| 낱말 | `lo_cliff_words.json` 1,317개, 순위 1,500 까지, 구간 끝 306·408·716·1268·1500, 비율 55·60·70·80·82.7%. 번역은 `data/cliff/tr/`(순위가 열쇠, 앱에 아직 안 이음) |
| 앱 소개 글 | 말뭉치 설명이 다름(라오어 웹 문장·강연 자막) |

**라오어에서 보이는 메뉴는 셋뿐**: 라오 문자 · 회화(커리큘럼·필수 회화·문장 카드 포함) · 진행/프로필.

**꺼 둘 메뉴**: 절벽 단어 · 앱 소개(절벽구간) · 낱말 누르기와 낱말 칩 · 독음 표시 · 문법(허브·과·주제·언어감각) · 성조(표·연습·녹음) · 소리표 · 자음 3분류 · 글자 퀴즈 · 키보드 연습 · L0 자주 쓰는 문장과 지도 · 말하기 연습 · 시험(OPI) · 단어장·주제별 단어·중요 단어·외래어·태국어 어근·교육부 단어 · 표현 모음·청크 찾기 · 내 코스 · 옛 스토리·복습 · 영어 설명서 · 글꼴 고르기 · 낱말 힌트. 맞춤 회화는 두 앱 모두 `kCustomScriptLive` 를 따름.
- 마이크·음성 인식 권한과 「APK 설치」 권한은 라오어에서 뺐다. 말하기 메뉴를 끈 채로 권한이 들어가지 않게 할 것(묶음이 넣는 것도 `tools:node="remove"`).
- 낱말 화면 제목의 「1,423」은 태국어 숫자가 박힌 것이다. 라오어는 `kWordCap`(1,500)을 써야 한다(숨겨진 화면이라 아직 안 고침).

## 3. 그림
- 지금 라오어 그림은 서버에 0장(낱말·장면 모두). 태국어는 낱말 809 · 장면 1,781.
- **장면 그림은 자동으로 이을 수 없다.** 대본이 서로 달라 같은 장면이 없다. `tv_` 번호가 겹치는 것(0번의 4)만 막으면 나머지는 저절로 안 붙는다.
- **낱말 그림**: 목록의 열쇠가 태국 글자라 라오 글자로는 하나도 안 걸린다. 뜻(`concept`·`en`)으로 잇는 표를 새로 만들어야 하고, 뜻이 여럿인 낱말은 사람이 본다(목록의 ไอ 「기침·이」, ลา 「작별·휴가·당나귀」, พัน 「천·감다」, ใบ 「잎·장」).
- 쓰지 말 것(태국 고유): ไทย · ภาษาไทย · บาท · เชียงใหม่ · รถไฟฟ้า(BTS) · ไหว้ครู · นักมวย · วิน(오토바이 택시) · เอ · โอ(글자 이름), 영어·한국어 뜻이 빈 ก่อนที่ · เปลี่ยนเป็น · ติดกับ.
- 태국 음식 이름 그림(ผัดไทย · ต้มยำกุ้ง · แกงเขียวหวาน · มัสมั่น · พะแนง · ข้าวซอย · ชาเย็น 등)은 라오어 낱말에 잇지 말 것. 라오스에서도 먹는 ส้มตำ(ຕຳໝາກຫຸ່ງ) · ลาบ(ລາບ) · ไก่ย่าง · ข้าวเหนียว(ເຂົ້າໜຽວ)는 후보지만 담음새를 보고 정한다.
- 그림을 열어 보고 정할 것(제복·글자·돈·건물이 태국일 수 있음): เงิน · ตังค์ · เหรียญ · ตำรวจ · ผู้กอง · ทหาร · รปภ. · นักเรียน · โรงเรียน · มหาลัย · แสตมป์ · บัตรประจำตัว · พจนานุกรม · แท็กซี่ · วัด · พระ · หลวงพ่อ · ออกบวช · งานวัด · สงกรานต์ · วันสงกรานต์ · งานแต่ง · เจ้าสาว · ขบวนแห่.
- 태국 지도(`map_places.json`, `assets/images/map`)와 첫 화면의 태국 탑·옷 그림은 라오어에서 뺀 것이다. 다시 들어가지 않게.

## 4. 서버
- 원고 `script/lo` = **rev 36**, 180개(회화 160 + 화면 문구 20). 앱에 묶인 기준표 `assets/data/script_rev.json` 도 36. 태국어는 rev 47. 경로를 합치거나 번호를 새로 매기면 이미 깔린 앱(빌드 8, TestFlight 2612251808)이 새 판을 옛 판으로 볼 수 있다. **`script/lo`·`art/lo` 는 그대로 두고 rev 는 37 부터** 이어 가는 것이 안전하다.
- 번역 묶음 `script/lo/i18n_content/<코드>.json` 은 목록(`index.json`) 밖에서 따로 받는다. 태국어 묶음과 합치지 말 것: 열쇠가 한국어 글이라 같은 한국어의 다른 번역이 서로 덮는다.
- 화면 문구 묶음에는 빌드 8 이 쓰는 옛 문구가 남아 있다(`extra_keys.json`). 지우지 말 것. 새 문구를 넣으면 `script_publish.py --only=i18n/ --publish`.
- 음성 목록 `art/lo/audio/manifest` 3,600줄(남·여 1,800씩).
- **막아 둔 46편**: `data/newconv/hold_rerecord.txt`. 서버에는 옛 대사가 있고 앱 안 원고는 새 대사다(l3_lv_02·l3_lv_13 은 앱도 옛 대사, `to_app.py` 의 `KEEP_OLD`). th 의 올리기 도구로 올리면 46편이 풀려 새 글과 옛 녹음이 어긋난다.
- 회화 파일을 올릴 때 `written_by` 를 넣지 말 것. lo 도구는 공개 원고에 AI 이름이 있으면 멈춘다. th 회화 311편에는 `written_by` 칸이 있으니 합친 도구에서 어떻게 할지 정할 것.
- 서버 파일 지우기는 uk 를 거친다. 되돌릴 사본: `~/talkverse/READY/lo_backup_rev35_20261226/`, `lo_backup_rev34_20261225/`, `lo_backup_content_20261226/`.
- 이용 기록 화면 목록은 `tool/usage_catalog.json`(도구 `tools/usage_catalog.py`, th 는 `usage_catalog_th.py`).

## 5. 빌드와 남은 일
| | 라오어 | 태국어 |
|---|---|---|
| 버전 | 0.1.0+8 | 0.2.0+2 |
| 안드로이드 서명 | debug 키(SHA-256 a27f9b30…) | `key.properties` 의 출시 키 |
| iOS | 팀 QP8QRMA9CC, 자동 서명, 15.0 이상, 아이폰·아이패드 | 같음 |
| 권한 글 | 없음 | 마이크·음성 인식 |
| 태국어에만 있는 묶음 | 없음 | csv · speech_to_text · record · talkverse_pitch · video_player |
| GitHub 작업 | 없음 | ios-build · ios-testflight · release |

- 나간 빌드: 안드로이드 8(https://apps.talkverse.uk/hAfK1/1538), TestFlight 2612251808(0.1.0). 둘 다 커밋 cef14e9. 심사 제출 안 함, 기기에서 켜 보지 않음. 다음 안드로이드 번호는 9 이상, iOS 는 2612251808 보다 큰 번호.
- cef14e9 뒤의 코드 수정(시작 화면, 내려받기 묻기, 모음 예시 뜻, 낱말 칩, 그림 컷 나누기)은 아직 어느 빌드에도 없다.
- 커밋 안 된 것: 없음(이 문서와 `HANDOFF.md` 를 함께 커밋).
- 기다리는 일
  1. PC 가 다시 열리면 46편 89줄 녹음(`~/talkverse/READY/rerecord/lo.tsv`) → `hold_rerecord.txt` 비움 → `KEEP_OLD` 비움 → `to_app.py` → 서버 올림. 빌드 파일 PC 백업도 그때.
  2. 빌드는 사용자가 말할 때.
  3. 낱말 메뉴를 열기 전: 1,317개 번역 검토, 순위로 잇기(한국어 뜻으로 찾지 말 것), 옛 철자(ຫນ·ຫມ·ຫລ) 통일, ແຕນ(823) 확인.
  4. 사람이 안 본 것: 표현 메모 뜻 320개와 12개 언어, 번역 전체의 원어민 확인.
  5. `sync_consent_test` 가 12-26 에 한 번 실패(그 뒤 전체 시험은 계속 통과, 원인 모름).
