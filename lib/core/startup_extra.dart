import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'embed_env.dart';

/// 이 언어에만 있는 시작 준비(embed.dart 가 부른다) — 라오어: 예전 GitHub 무선 갱신이 받아 둔 폴더를 지운다(태국어앱 파일일 수 있다).
void startupExtra() => _dropOldContent().ignore();

Future<void> _dropOldContent() async {
  final d = Directory(await storeDir('content', () async => '${(await getApplicationDocumentsDirectory()).path}/content'));
  if (await d.exists()) await d.delete(recursive: true);
}
