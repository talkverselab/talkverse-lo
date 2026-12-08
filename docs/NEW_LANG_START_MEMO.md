# 새 언어앱 시작 메모 — 라오어(lo)가 12-08 에 한 그대로 (크메르어 km · 타갈로그어 fil 용)

사용자 지시(12-08 lo 창): 「니가 진행한거 캄보디아어 타갈로그어도 실행할 수 있도록 메모 작성해서 전달해줘」.
라오어 세션이 한 시간 남짓에 한 일을 차례대로 적었다. `<코드>`·`<이름>` 만 바꿔 그대로 따라 하면 된다. 이 문서는 정보이고, 사용자 지시가 다르면 사용자 지시가 먼저다.

## 0. 먼저 정할 것 (사용자에게 묻는다)
- **어느 앱을 바탕으로 복제할지** — lo 는 사용자가 「태국어를 그대로 가져와」로 정했다.
  - 크메르어(km): 띄어쓰기 없는 인도계 문자라 **태국어(th)** 바탕이 맞다(글자표·사전식 낱말 쪼개기·글꼴 구조를 살림). 다만 성조가 없으니 성조연습 화면은 숨긴다.
  - 타갈로그어(fil): 라틴 문자·성조 없음·접사 중심이라 **인도네시아어(id)** 나 말레이어(ms) 바탕이 맞아 보인다. 사용자 확인 뒤 정한다.
- **범위** — lo 는 「소수언어 수준」: 절벽 낱말 약 1,500 · 회화 150편 · L3 까지 · 내용 검수에 Gemini 단계.
- 화면 언어 코드는 이미 `km`·`fil` 로 쓰이고 있다(타갈로그어 = `fil`). 폴더·저장소 이름을 `fil` 로 할지 `tl` 로 할지는 uk 에 묻는다.

## 1. 읽을 것 (30분)
`~/talkverse/CHANGES.md` → `VI_STANDARD.md` → `NOTICES.md`(맨 위부터 12-03 까지) → `READY/_uk_common.md` → 바탕 앱의 `HANDOFF.md`. CLAUDE.md 는 만들지 않는다 — 운영 사실은 자기 `HANDOFF.md` 에.

## 2. 복제 (10분)
```bash
cd ~/talkverse/<코드>
git -C ~/talkverse/th archive <th 의 HEAD 커밋> | tar -x -C .     # 추적 파일만 온다(키·빌드 산출물·검토용 그림은 안 옴)
git init -q -b main                                              # 맥제어가 이미 저장소를 만들어 뒀으면 생략
```
바꾸는 것은 **정체성뿐**(내용은 그대로 둔다):
| 무엇 | 태국어 값 | 라오어에서 바꾼 값 |
|---|---|---|
| Dart 패키지(pubspec `name`, `package:` import 전부, `embed_env.dart` packageName, MethodChannel 이름) | `thai_universe` | `lao_universe` |
| 안드로이드 namespace·applicationId, Kotlin 폴더·package 줄 | `com.talkverse.thai_universe` | `com.talkverse.lo` |
| iOS 번들 ID(`project.pbxproj` 6곳) | `com.talkverse.thaiUniverse` | `com.talkverse.lo` |
| 폰 이름(AndroidManifest `android:label`, Info.plist `CFBundleDisplayName`) | 태국어유니버스 | 라오어유니버스 |
| 로그인(`lib/data/account.dart` clientId·scheme, AndroidManifest scheme, Info.plist URL scheme) | `th` · `talkverse.th` | `lo` · `talkverse.lo` |
| `lib/core/backend.dart` appLang · `embed_env.dart` storePrefix · `purchase.dart` lang | `th` · `th_` | `lo` · `lo_` |
| 상품 ID(lib·test 의 `lang_th_*`), `purchase.dart` `_legacy` 표는 비움 | `lang_th_*` | `lang_lo_*` |
| pubspec version | 0.2.0+2 | 0.1.0+1 |

- zsh 는 변수를 낱말로 안 쪼갠다 — 여러 파일에 sed 를 돌릴 때 `grep -rl … | tr '\n' '\0' | xargs -0 sed -i '' …` 로.
- `data/` 폴더(검토 기록)는 치환에서 뺀다(`--exclude-dir=data`).
- **서버를 읽는 주소(`art/th`·`art/script/th`·`api/curriculum/th`)는 그대로 둔다** — 자기 언어 자료를 넣을 때 함께 바꾼다.
- **올리기 도구는 바로 막는다**(그대로 돌리면 바탕 언어의 서버 자료를 덮는다): `tools/script_publish.py`(PREFIX 를 자기 코드로 + `--publish` 를 막는 깃발), `tools/tts/pack.py`(맨 위 `sys.exit` — 이 도구는 D1 의 그 언어 줄을 지우고 다시 쓴다), `tools/i18n/pack_content.py`(주소를 자기 코드로). 막은 도구를 시험 삼아 실행해 보지 않는다.
- `.github/workflows/` 는 바탕 앱의 서명 secret 이 없으면 실패만 한다 → lo 는 뺐다.
- `.gitignore` 에 `RELAY_*.md`·`key.properties`·`*.jks` 추가. 서명 키는 새로 만들지 않는다 — 키 파일이 없으면 M6 debug 키로 폴백한다.
- `flutter pub get && flutter analyze --no-pub` — `packages/talkverse_pitch/test` 의 오류는 바탕 앱에도 있던 것이다.

## 3. 아이콘 (5분)
```bash
~/.venvs/img/bin/python ~/talkverse/branding/make_icon.py --preview <스크래치>/prev.png --font "<글꼴>" <후보1> <후보2>   # 눈으로 고르기
cd ~/talkverse/<코드> && ~/.venvs/img/bin/python ~/talkverse/branding/make_icon.py <글자> --font "<글꼴>" --index 0
```
- lo: `ລ`(ລາວ 의 첫 글자) · `/System/Library/Fonts/Supplemental/Lao Sangam MN.ttf`. 안드로이드·iOS 아이콘이 한 번에 나온다.
- km 후보: `ក` 또는 `ខ`(ខ្មែរ 의 첫 글자) · `/System/Library/Fonts/Supplemental/Khmer Sangam MN.ttf`. fil 후보: `Ñ`·`NG` 는 다른 앱과 겹치니 `F`·`T` 중에서(HelveticaNeue.ttc 면 10) — 겹치는지 `~/talkverse/branding/ICON_SPEC.md` 표를 본다.
- `flutter_launcher_icons` 는 쓰지 않는다. 쓴 글자·글꼴을 uk 에 알려 표에 넣게 한다.

## 4. 빌드·올리기 (안드로이드 5분 · iOS 15분)
```bash
df -h /System/Volumes/Data            # 여유 30GB 미만이면 미룬다
flutter build apk --release --build-number=1
~/bin/zealot-upload build/app/outputs/flutter-apk/app-release.apk "<이름>유니버스" -c "<한 줄>"
ssh pc "powershell -NoProfile -Command \"New-Item -ItemType Directory -Force -Path 'D:\\OneDrive\\app project\\<코드>' | Out-Null\""
scp -q build/app/outputs/flutter-apk/app-release.apk "pc:D:/OneDrive/app project/<코드>/<코드>-latest.apk"
printf '<코드>\t1\t<커밋>\t<설치 주소>\t%s\n' "$(date '+%Y-%m-%d %H:%M')" >> ~/talkverse/BUILD_DONE.tsv
flutter clean                         # 백업이 끝난 뒤에(lo 는 순서를 바꿔 한 번 더 빌드했다)
```
iOS(사용자가 「iOS 가 우선」이라고 했다):
```bash
pgrep -x xcodebuild && echo "다른 세션이 빌드 중 — 끝난 뒤에"      # iOS 빌드는 M6 에서 한 번에 한 세션
bash tools/ios_release.sh             # 아카이브 → 서명 export(이때 번들 ID 가 포털에 자동 등록) → 업로드
```
- 첫 업로드는 앱 레코드가 없어 실패한다(정상). **export 가 끝난 직후 사용자에게 「App Store Connect 에 앱 레코드를 만들어 달라」**(이름 `<이름>유니버스` · 한국어 · 번들 ID `com.talkverse.<코드>` · SKU `<코드>`)고 하고, 만들었다고 하면 `bash tools/ios_release.sh --no-build` 로 업로드만 다시. 그때까지 `build/` 를 지우지 않는다.
- 스크립트의 PC 백업 폴더는 pubspec 이름(`…_universe/ios/`)이다.

## 5. 알리고 받기
- **uk 에 한 번에**: 빌드 주소 · 바꾼 정체성 값 · 「리뷰 · 서버의 `<코드>` 자리(client_id·딥링크·art·script·curriculum) · ICON_SPEC·NOTICES·언어 수 · 통합 앱 포함 여부」. 서버 자리는 운영 배포라 사용자가 uk 창에서 「배포해」 해야 열린다.
- uk 가 lo 에 준 답(km·fil 도 같을 것): 이름만 바뀐 빌드는 **TestFlight 내부 시험까지만, 심사 제출 불가**. 바꾸는 차례 = ① 글자와 발음 ② L0 자주 쓰는 문장 ③ 절벽 낱말 약 1,500 ④ L1 회화(Claude 밑글 → Gemini 검수) ⑤ 언어감각·문법 ⑥ 화면 문구에 남은 바탕 언어 이름 ⑦ 음성은 맨 뒤. **그 전까지 바탕 언어 내용이 보이는 메뉴는 숨긴다.** `~/talkverse/READY/<코드>.md` 9칸을 채운다.
- **Gemini 크롬**(회화 검수용, 사용자가 로그인): M4 에서 다른 세션과 안 겹치는 포트로.
  ```bash
  ssh macmini4 'open -na "Google Chrome" --args --remote-debugging-port=<포트> --user-data-dir=$HOME/chrome-gemini-<코드> --no-first-run --no-default-browser-check https://gemini.google.com/app'
  ssh -fN -L <포트>:127.0.0.1:<포트> macmini4        # M6 에서 쓸 터널
  ```
  lo = 9271. 쓰인 포트는 `grep -rhoE "92[0-9]{2}" ~/talkverse/*/HANDOFF.md | sort -u` 로 본다. 작업이 끝나면 직접 끈다.

## 6. 이 세션 권한에서 막혔던 것 (같은 일을 되풀이하지 말 것)
- `gh repo create … --push`, 저장소의 Actions 끄기 — 자동 모드가 막았다. **저장소는 맥제어 세션이 만들어 준다**(사용자에게 말하면 됨). 만들어진 뒤에는 `git push` 가 된다.
- 맥제어가 저장소를 만들 때 `.gitignore` 가 3줄로 줄어 있었다 → 바탕 앱의 Flutter 규칙을 되살릴 것(안 그러면 `build/`·`.dart_tool/` 이 추적 대상으로 보인다).

## 7. 절벽 낱말 준비 (lo 가 지금 하는 중 — 끝나면 이 절을 고친다)
- 말뭉치: 공개 병렬 말뭉치 모음의 그 언어 단일어 파일(강연·교육 영상 자막 = 구어, 웹 문장 = 웹)을 `~/corpus/<코드>/raw/` 에. 저장소·공개 페이지에 제공처 이름은 적지 않는다.
- 띄어쓰기 없는 문자(lo·km)는 사전식 낱말 쪼개기가 필요하다 — lo 는 `~/venvs/lo`(laonlp). km 는 khmer-nltk 류를 시험해 볼 것. fil 은 띄어쓰기 + 접사 규칙(id 의 접사·어근 방식 참고).
- 산출 방식은 uz `tools/cliff/cliff_uz.py`(구어·웹 반반 가중, 누적 55/60/70/80%) 와 `~/talkverse/vi/tools/freq/cliff_levels.py`.
