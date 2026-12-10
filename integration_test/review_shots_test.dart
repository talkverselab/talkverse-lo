// 심사 준비 화면 모음 — 화면마다 'SHOT:<이름>' 을 찍게 한다. 라오어앱에서 열려 있는 화면만(회화·커리큘럼·진행·프로필·결제·로그인).
// 실행: python3 tools/pane_shots.py <시뮬레이터 UDID> <출력폴더> integration_test/review_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lao_universe/core/theme.dart';
import 'package:lao_universe/core/l10n.dart';
import 'package:lao_universe/data/db/app_database.dart';
import 'package:lao_universe/data/db/seed_loader.dart';
import 'package:lao_universe/data/entitlement.dart';
import 'package:lao_universe/embed.dart';
import 'package:lao_universe/screens/account_screen.dart';
import 'package:lao_universe/screens/alphabet_screen.dart';
import 'package:lao_universe/screens/conversation_screen.dart';
import 'package:lao_universe/screens/curriculum_screen.dart';
import 'package:lao_universe/screens/dialogue_card_screen.dart';
import 'package:lao_universe/screens/dialogue_screen.dart';
import 'package:lao_universe/screens/login_screen.dart';
import 'package:lao_universe/screens/paywall_screen.dart';
import 'package:lao_universe/screens/ui_lang_select_screen.dart';
import 'package:lao_universe/services/dialogue_service.dart';
import 'package:lao_universe/services/ko_reading.dart';
import 'package:lao_universe/services/update_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> open(WidgetTester t, String name, Widget screen) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => screen));
    await shot(t, name);
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> tab(WidgetTester t, String label, String name) async {
    final f = find.text(tr(label));
    if (f.evaluate().isNotEmpty) await t.tap(f.last);
    await shot(t, name);
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await AppLangPrefs.load();
    Entitlement.configure(); // 앱처럼 상품 줄이 그려지게(kk 본보기) — 기다리지 않음
    await UpdateService.instance.loadCurrent(); // 프로필 버전·빌드 번호
    await t.pumpWidget(const ThaiUniverseApp());
    await wait(t, 3000);
    if (!UiLang.chosen) {
      await shot(t, '01_first_lang_select_ko');
      await UiLang.set('ko');
      await t.pumpWidget(const ThaiUniverseApp());
      await wait(t, 3000);
    }
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    final free1 = ds.byId('l1_sh_01')!;
    final free3 = ds.byId('l3_tr_01')!;
    final locked = ds.byId('l3_tr_02')!;

    for (final lang in ['ko', 'en']) {
      final en = lang == 'en';
      if (en) {
        await UiLang.set('en');
        await wait(t, 9000); // 뜻풀이 묶음을 서버에서 받을 시간
      }
      final p = en ? '5' : '0';
      await tab(t, '홈', '${p}2_home_$lang');
      await tab(t, '진행', '${p}3_progress_tab_$lang');
      await tab(t, '프로필', '${p}4_profile_tab_$lang');
      await tab(t, '홈', '${p}5_home_again_$lang');
      await open(t, '${p}6_conversation_hub_$lang', const ConversationScreen());
      await open(t, '${p}7_dialogue_levels_$lang', const DialogueHomeScreen());
      await open(t, '${p}8_dialogue_list_R3_travel_$lang', const DialogueListScreen(region: 'R3', island: 'travel'));
      await open(t, '${p}9_episode_${free1.id}_$lang', DialogueScreen(dialogue: free1, gated: false));
      final q = en ? '6' : '1';
      await open(t, '${q}0_episode_${free3.id}_$lang', DialogueScreen(dialogue: free3, gated: false));
      await open(t, '${q}1_cards_${free1.id}_$lang', DialogueCardScreen(dialogue: free1));
      await open(t, '${q}2_curriculum_$lang', const CurriculumScreen());
      await open(t, '${q}2b_letters_$lang', const AlphabetScreen());
      // 글자 하나를 눌러 발음 설명 창
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const AlphabetScreen()));
      await wait(t, 2500);
      final g = find.text('ກ');
      if (g.evaluate().isNotEmpty) {
        await t.tap(g.first);
        await shot(t, '${q}2c_letter_detail_$lang');
      }
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 800);
      // 앱에서는 아래에서 올라오는 창(Material 안) — 같은 바탕에 올려 찍는다
      await open(t, '${q}3_paywall_$lang', const Scaffold(backgroundColor: AppColors.cream, body: SafeArea(child: PaywallScreen())));
      await open(t, '${q}4_locked_episode_${locked.id}_$lang', DialogueScreen(dialogue: locked));
      if (!en) {
        await open(t, '15_ui_lang_select_ko', const UiLangSelectScreen());
        await open(t, '16_login_ko', const LoginScreen());
        await open(t, '17_account_ko', const AccountScreen());
      } else {
        await open(t, '66_login_en', const LoginScreen());
      }
    }
    await UiLang.set('ko');
  });
}
