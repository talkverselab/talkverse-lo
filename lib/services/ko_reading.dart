import '../core/lang.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/prefs.dart';

/// 독음 표시 — 한글 / 숨김. (태국어앱의 성조·로마자 표시는 태국어 성조 자료라 뺐다, 2026-12-25)
enum ReadingStyle { ko, off }

/// 독음(발음 표기) 전역 설정 — 모든 메뉴 공용.
class KoReadingPrefs {
  KoReadingPrefs._();

  static const _key = 'show_ko_reading';

  static final ValueNotifier<bool> show = ValueNotifier<bool>(false);
  static final ValueNotifier<ReadingStyle> style = ValueNotifier<ReadingStyle>(ReadingStyle.off);

  static Future<void> load() async => _apply(((await Prefs.getInstance()).getBool(_key) ?? false) ? ReadingStyle.ko : ReadingStyle.off);

  static void _apply(ReadingStyle s) {
    style.value = s;
    show.value = s != ReadingStyle.off;
  }

  static Future<void> set(ReadingStyle s) async {
    _apply(s);
    await (await Prefs.getInstance()).setBool(_key, show.value);
  }

  static Future<void> toggle() => set(style.value == ReadingStyle.off ? ReadingStyle.ko : ReadingStyle.off);

  /// 켤 때 격려 안내(사용자 지시 2026-11-07) — 앱바 버튼·회화 칩·프로필이 함께 쓴다.
  static void encourage(BuildContext context) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr('힘들어도 독음을 보지 않고 익혀보세요'))));
  }

  /// 켜기·끄기(켜면 한글 독음). 회화 칩·프로필 줄.
  static Future<void> switchShown(BuildContext context) async {
    final on = style.value == ReadingStyle.off;
    if (on) encourage(context);
    await set(on ? ReadingStyle.ko : ReadingStyle.off);
  }

  static String tooltip(ReadingStyle s) => s == ReadingStyle.off ? tr('독음 숨김 (탭: 한글 독음)') : tr('한글 독음 (탭: 독음 숨기기)');
}

/// 앱바용 독음 토글 버튼 — 한글 / 숨김.
class KoReadingToggleAction extends StatelessWidget {
  const KoReadingToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Lang.hasReading) return const SizedBox.shrink(); // 독음 자료가 아직 없다
    final base = IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return ValueListenableBuilder<ReadingStyle>(
      valueListenable: KoReadingPrefs.style,
      builder: (context, s, _) {
        final on = s != ReadingStyle.off;
        final color = on ? base : base.withValues(alpha: 0.35);
        return IconButton(
          tooltip: KoReadingPrefs.tooltip(s),
          onPressed: () {
            if (s == ReadingStyle.off) KoReadingPrefs.encourage(context);
            KoReadingPrefs.toggle();
          },
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 1.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tr('한'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
                decoration: on ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 독음 텍스트 — 전역 설정에 따라 보이거나 숨긴다.
class KoReadingText extends StatelessWidget {
  const KoReadingText(this.reading, {super.key, this.th, this.style, this.textAlign});

  final String? th; // 태국어앱이 성조를 그릴 때 쓰는 원문 — 라오어는 쓰지 않는다
  final String reading;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ReadingStyle>(
        valueListenable: KoReadingPrefs.style,
        builder: (context, s, _) => s == ReadingStyle.off ? const SizedBox.shrink() : Text(reading, textAlign: textAlign, style: style),
      );
}
