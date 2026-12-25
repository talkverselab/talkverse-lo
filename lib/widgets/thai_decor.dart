
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';

/// 금장 엠블럼 — 사원 금박 느낌의 라운드 배지. 태국 문자 1-4자 표시.
/// (zh 의 SealStamp 대응 — 태국은 인장 대신 금박 장식)
class GoldEmblem extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;

  const GoldEmblem({
    super.key,
    required this.text,
    this.size = 56,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.kluayMai;
    final isOne = text.runes.length == 1;
    final fontSize = isOne ? size * 0.55 : size * 0.3;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: const [
          BoxShadow(color: Color(0x1A5A3E28), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
        ],
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: FittedBox(
          fit: BoxFit.contain,
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.onFill(c),
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              height: 1.15,
              fontFamilyFallback: AppTheme.fontFallback,
            ),
          ),
        ),
      ),
    );
  }
}

/// 연꽃 — 작은 장식 (Stack 안 Positioned 권장).
class Lotus extends StatelessWidget {
  final double size;
  final Color color;
  const Lotus({super.key, this.size = 28, this.color = AppColors.kluayMaiLight});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.7),
      painter: _LotusPainter(color: color),
    );
  }
}

class _LotusPainter extends CustomPainter {
  final Color color;
  _LotusPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width;
    final h = size.height;
    // 중앙 꽃잎
    Path petal(double cx, double tilt, double scale) {
      final p = Path();
      p.moveTo(cx, h);
      p.quadraticBezierTo(
          cx - w * 0.14 * scale, h * 0.45, cx + tilt, h * (1 - scale));
      p.quadraticBezierTo(cx + w * 0.14 * scale, h * 0.45, cx, h);
      return p;
    }

    canvas.drawPath(petal(w * 0.5, 0, 1.0), paint);
    canvas.drawPath(
        petal(w * 0.32, -w * 0.10, 0.75), paint..color = color.withValues(alpha: 0.8));
    canvas.drawPath(
        petal(w * 0.68, w * 0.10, 0.75), paint..color = color.withValues(alpha: 0.8));
    canvas.drawPath(
        petal(w * 0.18, -w * 0.14, 0.5), paint..color = color.withValues(alpha: 0.6));
    canvas.drawPath(
        petal(w * 0.82, w * 0.14, 0.5), paint..color = color.withValues(alpha: 0.6));
  }

  @override
  bool shouldRepaint(_) => false;
}

/// 실크 분리선 — 그라데이션 라인 (zh BrushDivider 대응).
class SilkDivider extends StatelessWidget {
  final double height;
  final Color color;
  const SilkDivider({super.key, this.height = 3, this.color = AppColors.khram});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: 0.6),
            color,
            color.withValues(alpha: 0.6),
            color.withValues(alpha: 0),
          ],
        ),
        borderRadius: BorderRadius.circular(height),
      ),
    );
  }
}

/// 홈 상단 은은한 그라데이션 — 「사원 노을 실크」 homeHeader 3색(위 → 아래), 아래로 갈수록 바탕에 녹아든다.
class MeshBackdrop extends StatelessWidget {
  const MeshBackdrop({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomCenter,
              colors: [...AppColors.homeHeader, AppColors.cream],
              stops: [0, 0.45, 0.75, 1],
            ),
          ),
        ),
      );
}
