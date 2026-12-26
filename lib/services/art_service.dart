import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;

import 'content_sync.dart';
import 'learner_prefs.dart';
import '../core/prefs.dart';

/// 단어 그림·회화 장면 컷(talkverse.uk 공용 그림 저장소) — 일본어앱 art_service.dart 이식(2026-11-02).
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음):
/// - 목록 `GET https://auth.talkverse.uk/art/lo/manifest?level=R1` (level 생략 = 전체, `food` = 태국 음식 50)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 태국 전용 그림이 있으면 그것, 없으면 일본어 그림을 공유(일본색 그림은 제외).
/// 매니페스트는 Prefs 에 하루 캐시하고, 없으면 그림 없이 타일이 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/lo/manifest';
  /// 회화 장면 컷: `GET …/art/th/scene/manifest?episode=<편id>` → items[{episode,cut,key_1168,key_584,w,h}], 그림 = base+key.
  /// 컷 번호 N 은 1부터, 대사를 컷 수로 고르게 나눠 보인다([cutNo]). 그림에는 말풍선·글자가 없고 앱이 얹는다. (회화 작성 시작 뒤 채움)
  static const sceneManifestUrl = 'https://auth.talkverse.uk/art/lo/scene/manifest';
  final Map<String, Map<int, String>> _scene = {}; // 편id → {컷번호 → URL(584폭)}
  final Map<String, Future<void>> _sceneLoading = {};
  static const _prefKey = 'art_manifest_th_v1';
  static const _prefAt = 'art_manifest_th_at';
  static const _ttl = Duration(hours: 24);

  String _base = '';
  final Map<String, String> _byWord = {}; // word → key_512
  final Map<int, String> _byRank = {}; // rank → key_512
  Future<void>? _loading;
  bool get isLoaded => _byWord.isNotEmpty;

  /// 단어(표제어) 또는 빈도 순위로 512px 그림 주소. 없으면 null.
  Future<String?> urlFor(String word, {int? rank}) async {
    await _ensure();
    return urlForSync(word, rank: rank);
  }

  /// 로드 없이 즉시 조회(이미 받아 둔 경우만).
  String? urlForSync(String word, {int? rank}) {
    final key = _byWord[word.trim()] ?? (rank != null && rank > 0 ? _byRank[rank] : null);
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  /// 문장 안에 들어 있는 그림 단어(2자 이상) 중 가장 긴 것의 그림 — 새 단어·핵심 표현에 그림이 없을 때의 보조.
  Future<MapEntry<String, String>?> urlInText(String text) async {
    await _ensure();
    if (_base.isEmpty || text.isEmpty) return null;
    String? best;
    for (final w in _byWord.keys) {
      if (w.length < 2 || !text.contains(w)) continue;
      if (best == null || w.length > best.length) best = w;
    }
    if (best == null) return null;
    final key = _byWord[best]!;
    return MapEntry(best, _base.endsWith('/') ? '$_base$key' : '$_base/$key');
  }

  /// 대사 [turnNum](1부터)에 보일 컷 번호 — 대사 [total] 줄을 컷 [cuts] 장으로 고르게 나눈다(모든 앱 같은 규칙, 2026-12-26).
  /// 그림은 대화를 넷으로 나눠 그린다. 두 줄에 한 컷씩 넘기면 9줄이 넘는 편은 그림이 대사보다 앞서간다. 8줄·4컷은 두 줄에 한 컷 그대로.
  static int cutNo(int turnNum, int total, int cuts) => ((turnNum - 1) * cuts ~/ total + 1).clamp(1, cuts);

  /// 보일 그림 — 컷 수는 가장 큰 컷 번호로 세고, 빠진 컷은 가장 가까운 컷. 컷이 없으면 null.
  static String? pickCut(Map<int, String> cuts, int turnNum, int total) {
    if (cuts.isEmpty) return null;
    final n = cutNo(turnNum, total, cuts.keys.reduce((a, b) => a > b ? a : b));
    return cuts[n] ?? cuts[cuts.keys.reduce((a, b) => (a - n).abs() <= (b - n).abs() ? a : b)];
  }

  /// 편의 장면 컷 URL. 없으면 null. 편당 한 번만 받아 둔다(실패해도 조용히 null).
  Future<String?> sceneCut(String episodeId, int turnNum, {required int total, bool large = false}) async {
    // 학습자가 여자로 설정돼 있으면 여자판 컷(편id + '_f', 2026-11-04)을 먼저 — 없으면 기본 컷
    if (LearnerPrefs.gender.value == 'female') {
      final f = pickCut(await _sceneCuts('${episodeId}_f', large: large), turnNum, total);
      if (f != null) return f;
    }
    return pickCut(await _sceneCuts(episodeId, large: large), turnNum, total);
  }

  Future<Map<int, String>> _sceneCuts(String episodeId, {bool large = false}) async {
    final key = '$episodeId${large ? ':L' : ''}';
    if (_scene.containsKey(key)) return _scene[key]!;
    // 시작 때 받아 둔 전체 장면 매니페스트(ContentSync) — 편마다 네트워크를 타지 않는다(2026-11-04)
    final idx = ContentSync.instance.sceneIndex[episodeId];
    if (idx != null && idx.isNotEmpty) {
      final b = ContentSync.instance.base;
      return _scene[key] = {for (final e in idx.entries) e.key: '$b/${e.value}'};
    }
    await (_sceneLoading[key] ??= () async {
      final out = <int, String>{};
      try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
        final req = await client.getUrl(Uri.parse('$sceneManifestUrl?episode=${Uri.encodeQueryComponent(episodeId)}'));
        req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-th/0.2');
        final res = await req.close().timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final j = json.decode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
          final base = (j['base'] as String? ?? '').replaceAll(RegExp(r'/$'), '');
          for (final it in (j['items'] as List? ?? const [])) {
            final m = it as Map<String, dynamic>;
            final k = (large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
            final cut = m['cut'];
            if (k != null && cut is int && base.isNotEmpty) out[cut] = '$base/$k';
          }
        }
        client.close();
      } catch (e) {
        debugPrint('ArtService: scene manifest 실패 $episodeId $e');
      }
      _scene[key] = out;
    }());
    return _scene[key] ?? const {};
  }

  Future<void> _ensure() => _loading ??= _load();

  Future<void> _load() async {
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt) ?? 0;
    final cached = prefs.getString(_prefKey);
    final fresh = DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds;
    if (cached != null && fresh && _apply(cached)) return;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(manifestUrl));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-th/0.2');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (_apply(body)) {
          await prefs.setString(_prefKey, body);
          await prefs.setInt(_prefAt, DateTime.now().millisecondsSinceEpoch);
          client.close();
          return;
        }
      }
      client.close();
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    if (cached != null) _apply(cached); // 오래된 캐시라도 쓴다
  }

  bool _apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final items = j['items'] as List<dynamic>? ?? const [];
      if (base.isEmpty || items.isEmpty) return false;
      _base = base;
      _byWord.clear();
      _byRank.clear();
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        if (key == null) continue;
        final w = m['word'] as String?;
        if (w != null && w.isNotEmpty) _byWord[w] = key;
        final r = m['rank'];
        final rank = r is int ? r : (r is String ? int.tryParse(r) : null);
        // 음식은 rank 9001~ 라 단어장 순위와 겹치지 않는다
        if (rank != null) _byRank[rank] = key;
      }
      return _byWord.isNotEmpty;
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
      return false;
    }
  }
}
