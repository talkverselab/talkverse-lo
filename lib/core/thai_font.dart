import 'package:flutter/foundation.dart';

import 'embed_env.dart';

/// 화면 글꼴 하나로 고정. 라오 글자는 이 글꼴에 없어 AppTheme.fontFallback 의 NotoSansLao 로 그려진다.
/// (태국어앱의 글꼴 고르기는 태국 글자용이라 없다.) 글꼴은 OFL(assets/fonts/OFL_*.txt).
/// 이름은 공통 화면이 부르는 태국어앱 것과 같다 — [id] 는 바뀌지 않는다.
class ThaiFontPrefs {
  ThaiFontPrefs._();
  static final ValueNotifier<String> id = ValueNotifier('sarabun');
  static String? get family => fontFamilyOf('Sarabun'); // 통합 앱이면 packages/lao_universe/ 접두
  static Future<void> load() async {}
}
