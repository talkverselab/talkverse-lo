import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../core/pane.dart';
import '../services/dialogue_service.dart';
import 'dialogue_screen.dart';
import '../core/l10n.dart';

/// 회화 허브 — 오늘의 회화와 전체 보기.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DialogueService.instance.revision.addListener(_onRevision); // 늦게 온 서버 원고
    _load();
  }

  void _onRevision() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    DialogueService.instance.revision.removeListener(_onRevision);
    super.dispose();
  }

  Future<void> _load() async {
    await DialogueService.instance.ensureLoaded();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('회화'),
                style: TextStyle(
                    color: AppColors.khram,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
          ],
        ),
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.khram,
        elevation: 0,
        centerTitle: true,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.kluayMai))
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _newDialogues()),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  /// 새 회화(R0~R4 · 주제별, 만화책 읽기형) 입구 — 2026-11-03.
  Widget _newDialogues() {
    final svc = DialogueService.instance;
    if (svc.total == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TodayCut(level: svc.level),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            await openPane(context, (_) => const DialogueHomeScreen());
            if (mounted) setState(() {});
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.kluayMaiDeep,
            side: const BorderSide(color: AppColors.kluayMai),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
          icon: const Icon(Icons.auto_stories_rounded, size: 18),
          label: Text(trf('새 회화 전체 보기 · {0}편', [svc.total]), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }

}
