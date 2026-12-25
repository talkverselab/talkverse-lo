import 'screens/ui_lang_select_screen.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/platform.dart';
import 'core/thai_font.dart';
import 'core/theme.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/entitlement.dart';
import 'data/purchase.dart';
import 'screens/main_screen.dart';
import 'screens/start_screen.dart';
import 'screens/sync_screen.dart';
import 'services/auth_service.dart';
import 'services/cliff_service.dart';
import 'services/content_store.dart';
import 'services/content_sync.dart';
import 'services/script_sync.dart';
import 'services/dev_notes.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'services/update_service.dart';
import 'widgets/dev_note_overlay.dart';
import 'services/usage.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 ~/talkverse/talkverse-app/EMBED_GUIDE.md.
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 시작 일(서버 원고·그림 목록 등)의 결과 — null 이면 하는 중(시작 화면), 끝나면 내려받기 화면을 띄울지.
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화(runApp 제외). 여러 번 불러도 한 번만 한다. 서버를 기다리는 일은 [_startupWork] 가 화면을 그린 뒤에 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  // 여기서는 기기 안 설정만 읽는다. 하나가 실패해도 나머지는 이어서 한다(시작 화면에 멈추지 않게).
  await _safe('독음', KoReadingPrefs.load);
  await _safe('화면 언어', AppLangPrefs.load);
  await _safe('학습자', LearnerPrefs.load);
  await _safe('메모', DevNotes.instance.load);
  await _safe('로그인', AuthService.instance.init); // 저장된 상태만 읽음(새로 고침은 뒤에서)
  CliffService.instance.ensureLoaded(); // 절벽구간 배지 — 기다리지 않음
  Usage.init(); // 화면 열람 기록(기다리지 않음)
  Purchase.ownStream = standalone; // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다
  Entitlement.configure(); // 스토어 상품(기다리지 않음) — 가격표 ~/talkverse/PRICING.md
  if (standalone) UpdateService.instance.loadCurrent(); // 앱 버전 표시(단독 앱만)
  _startupWork().then((sync) => _startup.value = sync); // 기다리지 않는다 — 시작 화면을 먼저 그린다(uk 12-25)
}

Future<void> _safe(String what, Future<void> Function() f) async {
  try {
    await f();
  } catch (e) {
    debugPrint('embedInit: $what $e');
  }
}

/// 시간이 걸리는 시작 일 — 시작 화면을 그려 둔 채 함께 한다. 하나가 실패해도 앱은 열린다. 돌려주는 값 = 내려받기 화면을 띄울지.
Future<bool> _startupWork() async {
  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기(선택·「나중에」)와 따로(2026-11-18, 일본어앱 114 와 같게).
  // 느린 망에서는 startupWait 까지만 기다리고 앱을 연다(받기는 뒤에서 이어지고, 끝나면 문구 묶음과 회화 목록을 다시 읽는다).
  Future<void> script() => ScriptSync.instance.refresh().then((changed) async {
        if (changed) await UiLang.reload();
      }).timeout(ScriptSync.startupWait);

  // 그림(장면 컷·단어 그림)·회화 음성 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작. 목록을 못 받으면 내려받기 화면 없이 연다.
  var sync = false;
  // 여기서는 목록만 받는다 — 파일은 내려받기 화면에서 「지금 받기」를 눌러야 받는다. 한 번 물어본 뒤로는 원고와 같은 시간까지만 기다린다.
  Future<void> art() async {
    final wait = await ContentSync.instance.askedBefore() ? ScriptSync.startupWait : const Duration(seconds: 8);
    sync = await ContentSync.instance.init(large: _isTablet(), female: LearnerPrefs.isFemale).timeout(wait);
  }

  await Future.wait([
    _safe('옛 표 비우기', () => SeedLoader(appDb).seedIfNeeded()),
    _safe('옛 콘텐츠 비우기', ContentStore.instance.init),
    _safe('서버 원고', script),
    _safe('그림 목록', art),
  ]);
  // 콘텐츠만 바뀐 수정은 APK 없이 받는다 — 받으면 화면들이 revision 을 듣고 다시 읽는다.
  ContentStore.instance.refresh();
  DevNotes.instance.flushQueue();
  return sync;
}

/// 짧은 변 600 이상(태블릿·폴드 펼침)이면 큰 장면 컷(1168)을 받는다.
bool _isTablet() {
  try {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final s = v.physicalSize / v.devicePixelRatio;
    return s.shortestSide >= 600;
  } catch (_) {
    return false;
  }
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 설정 맨 위에 「다른 언어 배우기」.
Widget embedApp({VoidCallback? onSwitchLanguage}) {
  switchLanguage = onSwitchLanguage;
  return ThaiUniverseApp(startup: _startup);
}

class ThaiUniverseApp extends StatelessWidget {
  /// null = 시작 일을 하는 중(시작 화면), true = 내려받기 화면부터, false = 바로.
  final ValueListenable<bool?> startup;
  const ThaiUniverseApp({super.key, this.startup = const AlwaysStoppedAnimation(false)});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
          key: ValueKey(lang),
          title: tr('라오어유니버스'),
          debugShowCheckedModeBanner: false,
          navigatorKey: DevNotes.instance.navigatorKey,
          navigatorObservers: [DevNotes.instance.observer],
          theme: AppTheme.light(fontFamily: ThaiFontPrefs.family),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.light,
          // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
              child: Builder(builder: (c) => avoidDisplayFeatures(c, DevNoteOverlay(child: child ?? const SizedBox.shrink()), bg: AppColors.cream)), // 듀오 옆 상태 표시줄·경첩 비키기(core/platform.dart)
            );
          },
          // 첫 실행 순서 = 내려받기 → 화면 언어 → 홈(12-08 정한 순서, uk 12-25). 내려받기 화면은 기기 언어로 짐작한 말로 보인다(UiLang.init).
          home: ValueListenableBuilder<bool?>(
            valueListenable: startup,
            builder: (_, sync, _) => sync == null
                ? const StartScreen()
                : sync && !SyncScreen.passed
                    ? const SyncScreen(next: _FirstLang(child: MainScreen()))
                    : const _FirstLang(child: MainScreen()),
          ), // 언어를 바꿔 다시 그릴 때 내려받기 화면을 또 띄우지 않음(th 와 같게)
        ),
    );
  }
}

/// 처음 켰을 때 화면 언어를 한 번 묻는다(사용자 지시 2026-12-03). 고른 뒤에는 그대로 [child].
class _FirstLang extends StatefulWidget {
  final Widget child;
  const _FirstLang({required this.child});

  @override
  State<_FirstLang> createState() => _FirstLangState();
}

class _FirstLangState extends State<_FirstLang> {
  @override
  Widget build(BuildContext context) =>
      UiLang.chosen ? widget.child : UiLangSelectScreen(onDone: () => setState(() {}));
}
