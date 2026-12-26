#!/usr/bin/env python3
"""낱말 뜻 넷째 고치기(2026-12-26, uk WORDFIX4) — 표와 20개 언어 번역을 함께. 여러 번 돌려도 같다.
981 ສິນ = 재산(「계율」은 다른 낱말 ສີນ), 1144 ໄຫມ = 비단(「~입니까」는 태국말, 라오어 물음 끝말은 ບໍ)."""
import json, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
SILK = {'de': 'Seide', 'en': 'silk', 'es': 'seda', 'fil': 'seda', 'fr': 'soie', 'hi': 'रेशम', 'id': 'sutra', 'it': 'seta', 'ja': '絹', 'kk': 'жібек',
        'km': 'សូត្រ', 'mn': 'торго', 'ms': 'sutera', 'my': 'ပိုးထည်', 'nl': 'zijde', 'pt': 'seda', 'th': 'ผ้าไหม', 'uz': 'ipak', 'vi': 'lụa', 'zh-Hant': '絲綢'}
f = R / 'data/cliff/lo_top1500_ko.tsv'
rows = [l.split('\t') for l in f.read_text(encoding='utf-8').split('\n') if l]
for r in rows:
    if r[0] == '981': assert r[1] == 'ສິນ'; r[3] = '재산'
    if r[0] == '1144': assert r[1] == 'ໄຫມ'; r[2], r[3] = '명', '비단'
f.write_text('\n'.join('\t'.join(r) for r in rows) + '\n', encoding='utf-8')
for c, silk in SILK.items():
    t = R / f'data/cliff/tr/{c}.json'
    d = json.loads(t.read_text(encoding='utf-8'))
    d['981'] = d['981'].split(',')[0].strip(); d['1144'] = silk
    t.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
