import '../../core/prefs.dart';
import 'app_database.dart';

/// 태국어앱에서 온 낱말·옛 스토리 표를 비운다(2026-12-25). 라오어 원고는 표가 아니라 파일(회화·낱말 JSON)을 바로 읽는다.
/// 전에 깔린 앱의 표에는 태국어 낱말 1,000개가 들어 있다 — 한 번만 지운다.
class SeedLoader {
  final AppDatabase db;
  SeedLoader(this.db);

  static const _kDbVersion = 'db_version';
  static const version = 7; // 태국어 낱말을 채우던 판은 6

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    if (prefs.getInt(_kDbVersion) == version) return;
    await db.delete(db.userProgress).go();
    await db.delete(db.turns).go();
    await db.delete(db.words).go();
    await prefs.setInt(_kDbVersion, version);
  }
}
