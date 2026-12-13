import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// 갤럭시(Android) / 아이폰(iOS) 분기 — 한 곳에서만 판단한다.
bool get isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// 화면 아래 시스템 영역(아이폰 홈 인디케이터, 갤럭시 제스처 바) 높이.
/// 하단 고정 버튼·목록 바닥 여백에 더해 가려지지 않게 한다.
double bottomInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;

/// 두 화면 기준 — 가로 720 논리픽셀 이상(아이패드 세로·가로, 안드로이드 태블릿, 폴드 펼침). 일본어앱·한자앱과 같다.
const double wideMin = 720;
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideMin;

/// 두 화면·접는 기기(듀오 등) 가림 — 앱 바깥 틀 한 곳(embed.dart builder)에서 비킨다(외부 리뷰 12-13, ko 4525dd6 와 같게).
/// - 좌우 시스템 여백(듀오의 옆 상태 표시줄 84pt, 가로 아이폰의 노치 쪽): 그만큼 안쪽 여백, 그 자리는 [bg] 색.
///   비킨 만큼은 MediaQuery 에서 빼 안쪽 SafeArea 가 두 번 더하지 않게 한다. 세로 아이폰·아이패드는 좌우가 0 이라 그대로.
/// - 가운데를 가르는 경첩·접힘(displayFeatures): 한쪽 화면에만 그린다.
Widget avoidDisplayFeatures(BuildContext context, Widget child, {Color bg = const Color(0xFFFFFFFF)}) {
  final mq = MediaQuery.of(context);
  if (mq.padding.left > 0 || mq.padding.right > 0) {
    child = ColoredBox(
      color: bg,
      child: Padding(
        padding: EdgeInsets.only(left: mq.padding.left, right: mq.padding.right),
        child: MediaQuery.removePadding(context: context, removeLeft: true, removeRight: true, child: child),
      ),
    );
  }
  final size = mq.size;
  final splits = mq.displayFeatures.any((f) {
    final x = f.bounds;
    if (x.isEmpty) return false;
    final spansV = x.top <= 0 && x.bottom >= size.height && x.left > 0 && x.right < size.width;
    final spansH = x.left <= 0 && x.right >= size.width && x.top > 0 && x.bottom < size.height;
    return spansV || spansH;
  });
  return splits ? DisplayFeatureSubScreen(child: child) : child;
}
