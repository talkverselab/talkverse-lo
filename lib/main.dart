import 'package:flutter/material.dart';

import 'embed.dart';
import 'screens/start_screen.dart';

export 'embed.dart' show appDb;

/// 단독 앱(라오어유니버스) 진입점 — 초기화와 앱 위젯은 embed.dart(통합 앱과 같은 코드).
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StartScreen()); // 준비를 기다리지 않고 먼저 그린다(uk 12-25)
  try {
    await embedInit(standalone: true);
  } catch (e) {
    debugPrint('embedInit: $e'); // 준비 중 오류가 나도 앱은 뜬다(외부 리뷰 12-13)
  }
  runApp(embedApp());
}
