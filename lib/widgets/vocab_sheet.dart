import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';
import '../services/cliff_service.dart';
import '../services/vocab_service.dart';
import 'thai_decor.dart';
import '../core/l10n.dart';

/// 단어 상세 하단 시트.
/// [here] = 이 문장에서의 뜻(태국어앱 자료에만 있다).
Future<void> showVocabSheet(BuildContext context, VocabEntry entry, {String here = ''}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.cream,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        child: VocabDetail(entry: entry),
      ),
    ),
  );
}

class VocabDetail extends StatelessWidget {
  final VocabEntry entry;
  const VocabDetail({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.th,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: AppColors.khram,
                          fontFamilyFallback: AppTheme.fontFallback,
                        ),
                      ),
                      if (e.reading.isNotEmpty)
                        KoReadingText(
                          e.reading,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.kluayMaiDeep,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up,
                      color: AppColors.kluayMai, size: 28),
                  onPressed: () => TtsService.instance.speak(e.th),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              e.ko,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.khram,
              ),
            ),
            const SizedBox(height: 10),
            const SilkDivider(),
            const SizedBox(height: 8),
            Text(
              [
                if (CliffService.instance.regionOf(e.th) case final g?) trf('절벽 {0} · 회화 빈도 {1}위', [CliffService.labelOf(g), CliffService.instance.rankOf(e.th) ?? '-']),
              ].join('  ·  '),
              style: const TextStyle(fontSize: 11, color: AppColors.khramLight),
            ),
          ],
        ),
      ),
    );
  }
}
