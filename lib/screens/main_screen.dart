import '../core/lao_scope.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/learner_prefs.dart';
import '../widgets/thai_decor.dart';
import 'about_screen.dart';
import 'alphabet_screen.dart';
import 'conversation_screen.dart';
import 'curriculum_screen.dart';
import 'custom_script_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'word_freq_screen.dart';
import '../core/l10n.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static final List<Widget> _screens = [
    HomeScreen(),
    ProgressScreen(),
    ProfileScreen(),
  ];

  static List<NavigationDestination> get _tabs => [
    NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: tr('홈')),
    NavigationDestination(
        icon: Icon(Icons.bar_chart_outlined),
        selectedIcon: Icon(Icons.bar_chart),
        label: tr('진행')),
    NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: tr('프로필')),
  ];

  final _pane = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // 폰(한 화면): 하단 탭 + 내용 전체 화면
    if (!isWide(context)) {
      return Scaffold(
        // 같은 위젯 객체라 화면 언어가 바뀌어도 다시 그려지지 않는다 → 언어를 key 로
        body: KeyedSubtree(key: ValueKey(UiLang.code), child: _screens[_index]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: _tabs,
        ),
      );
    }
    // 넓은 화면(아이패드·안드로이드 태블릿·폴드 펼침): 레일 + 왼쪽 칸(탭 화면) | 오른쪽 칸(연 화면). 두 칸까지만.
    // 일본어앱·한자앱과 같은 구조(docs/TWO_PANE_UX.md). 학습(에피소드)은 openFull 로 전체 화면.
    final w = MediaQuery.sizeOf(context).width;
    final left = (w * 0.38).clamp(320.0, 460.0);
    return Pane(
      navKey: _pane,
      child: NavigatorPopHandler(
        onPopWithResult: (_) => _pane.currentState?.maybePop(),
        child: Scaffold(
          body: SafeArea(
            right: false,
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: w >= 900 ? NavigationRailLabelType.all : NavigationRailLabelType.selected,
                  backgroundColor: AppColors.creamDeep,
                  indicatorColor: const Color(0xFFF4E4C8),
                  selectedIconTheme: const IconThemeData(color: AppColors.kluayMai),
                  unselectedIconTheme: const IconThemeData(color: AppColors.thongDeep),
                  selectedLabelTextStyle: const TextStyle(color: AppColors.kluayMai, fontSize: 11, fontWeight: FontWeight.w600),
                  unselectedLabelTextStyle: const TextStyle(color: AppColors.thongDeep, fontSize: 11, fontWeight: FontWeight.w500),
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(icon: t.icon, selectedIcon: t.selectedIcon, label: Text(t.label)),
                  ],
                  // 맨 아래 「앱 소개」 — 절벽구간 설명(사용자 지시 2026-11-07)
                  trailing: !kLoWords ? null : Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Builder(
                          builder: (context) => InkWell(
                            onTap: () => openPane(context, (_) => const AboutScreen()),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.info_outline, color: AppColors.thongDeep, size: 22),
                                  const SizedBox(height: 2),
                                  Text(tr('앱 소개'), style: const TextStyle(color: AppColors.thongDeep, fontSize: 11, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.thong),
                SizedBox(width: left, child: IndexedStack(key: ValueKey(UiLang.code), index: _index, children: _screens)),
                const VerticalDivider(width: 1, color: AppColors.thong),
                Expanded(
                  child: ClipRect(
                    child: Navigator(
                      key: _pane,
                      onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => const _PaneEmpty()),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 칸 첫 화면(넓은 화면). 메뉴를 고르면 이 자리에 열린다.
/// 태국어앱에서 온 장면 그림(태국 탑·옷)은 뺐다(2026-12-25) — 라오스 그림이 생기면 이 자리에.
class _PaneEmpty extends StatelessWidget {
  const _PaneEmpty();

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.cream,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: GoldEmblem(text: 'ລາວ', size: 96)),
              const SizedBox(height: 14),
              Text(tr('왼쪽에서 메뉴를 고르면 여기에 열려요'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.thongDeep)),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: 260, child: MeshBackdrop()),
          SafeArea(
            child: ListView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'ສະບາຍດີ!',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.khram,
                                  letterSpacing: -1,
                                  fontFamilyFallback: AppTheme.fontFallback,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text('🙏', style: TextStyle(fontSize: 22)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          ValueListenableBuilder<String>(
                            valueListenable: LearnerPrefs.name,
                            builder: (_, n, _) => Text(
                              n.isEmpty ? tr('오늘도 라오어 한 걸음') : trf('{0}님, 오늘도 라오어 한 걸음', [n]),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.khramLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 연속 일수 칩(늘 1)·누르면 아무 일 없던 사람 동그라미는 뺌(외부 리뷰 12-13)
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  tr('오늘의 학습'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.kluayMai,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 8),
                // 토크버스 커리큘럼(전 언어 공통, 2026-11-22 사용자 지시) — 오늘 분량 카드
                const CurriculumHomeCard(),
                const SizedBox(height: 12),
                const SizedBox(height: 22),
                Row(
                  children: [
                    GoldEmblem(text: 'ໄວ', size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('퀵메뉴'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.khram,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const _QuickMenuRow(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    GoldEmblem(text: 'ເມນູ', size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('메인 메뉴'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.khram,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MenuGrid(),
                const SizedBox(height: 28),
                const SilkDivider(),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    tr('라오어유니버스 · 2026'),
                    style: TextStyle(
                      color: AppColors.khramLight,
                      fontSize: 11,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 퀵메뉴 — 자주 쓰는 코너 바로가기.
class _QuickMenuRow extends StatelessWidget {
  const _QuickMenuRow();

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, bool, WidgetBuilder)>[
      if (kLoWords) ('📖', tr('절벽 단어'), false, (_) => const WordFreqScreen()),
      ('💬', tr('회화'), false, (_) => const ConversationScreen()),
    ];
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (emoji, label, primary, builder) = items[i];
          return InkWell(
            onTap: () => openPane(context, builder),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary ? AppColors.kluayMaiDeep : Colors.white,
                border: Border.all(
                  color: primary
                      ? AppColors.kluayMaiDeep
                      : AppColors.thong.withValues(alpha: 0.6),
                ),
              ),
              child: Text(
                '$emoji $label',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: primary ? AppColors.cream : AppColors.khram,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 구역 순서: 기초 → 회화 → 단어(모든 언어앱 공통 순서에서 라오어에 있는 것만).
    final sections = <(String, List<_MenuItem>)>[
      if (kLoLetters) (tr('기초'), [
        _MenuItem(label: tr('라오 문자'), sub: tr('자음 27 · 3분류 · 모음'), emblem: 'ກ', color: AppColors.badges[2], builder: (_) => const AlphabetScreen()),
      ]),
      (tr('회화'), [
        _MenuItem(label: tr('회화'), sub: 'Dialogue', emblem: 'ລົມ', color: AppColors.badges[0], builder: (_) => const ConversationScreen()),
        // AI 회화 작성(맞춤 회화) — 작성기가 켜질 때까지 숨김(일본어앱과 같게, 켜는 것은 사용자 결정 2026-11-22)
        if (kCustomScriptLive)
          _MenuItem(label: tr('맞춤 회화 만들기'), sub: tr('주제·상황·레벨 → 나만의 1편 · 첫 편 무료'), emblem: '✨', color: AppColors.badges[7], builder: (_) => const CustomScriptScreen()),
      ]),
      if (kLoWords) (tr('단어'), [
        _MenuItem(label: tr('절벽 단어'), sub: tr('L0~L4 · 20어 단원'), emblem: 'ຄຳ', color: AppColors.badges[8], builder: (_) => const WordFreqScreen()),
      ]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (title, items) in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
            child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.khramLight, letterSpacing: 1)),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 150, // 폭이 좁은 칸(아이패드 왼쪽 칸)에서도 글자가 넘치지 않게 높이 고정
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _MenuTile(item: items[i]),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _MenuItem {
  final String label;
  final String sub;
  final String emblem;
  final Color color;
  final WidgetBuilder builder;
  _MenuItem({
    required this.label,
    required this.sub,
    required this.emblem,
    required this.color,
    required this.builder,
  });
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          openPane(context, item.builder),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.thong),
          boxShadow: const [
            BoxShadow(color: Color(0x1A5A3E28), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
            BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1), spreadRadius: -1),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GoldEmblem(text: item.emblem, size: 44, color: item.color),
              const SizedBox(height: 8),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.khram,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.sub,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.khramLight,
                  letterSpacing: 0.5,
                  fontFamilyFallback: AppTheme.fontFallback,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
