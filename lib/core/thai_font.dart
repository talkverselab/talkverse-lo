import 'embed_env.dart';

/// 화면 글꼴 하나로 고정. 라오 글자는 이 글꼴에 없어 AppTheme.fontFallback 의 NotoSansLao 로 그려진다.
/// (태국어앱의 글꼴 고르기는 태국 글자용이라 뺐다, 2026-12-25.) 글꼴은 OFL(assets/fonts/OFL_*.txt).
class ThaiFontPrefs {
  ThaiFontPrefs._();
  static String? get family => fontFamilyOf('Sarabun'); // 통합 앱이면 packages/lao_universe/ 접두
}
