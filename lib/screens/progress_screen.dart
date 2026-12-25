import 'package:flutter/material.dart' hide Text;

import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/tr_text.dart';
import '../services/achievements.dart';
import '../widgets/achievement_section.dart';

/// 학습 진행 — 회화 진도와 배지(AchievementSection).
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.cream,
          foregroundColor: AppColors.khram,
          elevation: 0,
          title: Text(tr('학습 진행'), style: const TextStyle(color: AppColors.khram, fontWeight: FontWeight.w800, fontSize: 16)),
          centerTitle: true,
          actions: [IconButton(icon: const Icon(Icons.refresh, color: AppColors.khram), onPressed: () => Achieve.tick.value++)],
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: const [AchievementSection()]),
      );
}
