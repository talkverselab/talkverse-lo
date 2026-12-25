#!/usr/bin/env python3
"""낱말 뜻(data/cliff/lo_top1500_ko.tsv) → 앱 절벽 단어 자료 assets/data/wordsets/lo_cliff_words.json.

  python3 tools/cliff/to_app.py

뺀 것: 비고가 「조각」(낱말 가르기가 쪼갠 토막)·「불확실」·「겹침」(철자만 다른 같은 낱말)·「구」인 줄. 구간(R1~R5) 경계는 lo_cliff_summary.json 의 plain 기준.
한글 독음(rd)은 아직 없다 — 빈 값. 화면은 th_cliff_words.json 과 같은 꼴을 읽는다(words·conv·ends).
메뉴는 뜻 검수가 끝난 뒤 lib/core/lao_scope.dart 의 kLoWords 로 연다.
"""
import csv, json, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
ends = json.load(open(R / 'data/cliff/lo_cliff_summary.json'))['mixes']['plain']['ends'] + [1500]
def tier(rank):
    for i, e in enumerate(ends, 1):
        if rank <= e: return f'R{i}'
    return 'R5'
words, skipped = [], 0
for row in csv.reader(open(R / 'data/cliff/lo_top1500_ko.tsv', encoding='utf-8'), delimiter='\t'):
    if not row or not row[0].isdigit(): continue
    rank, w, pos, ko, note = (row + [''] * 5)[:5]
    if note.strip() in ('조각', '불확실', '겹침', '구') or not ko.strip():
        skipped += 1; continue
    words.append({'r': int(rank), 'w': w, 'rd': '', 'ko': ko.strip(), 'g': tier(int(rank))})
out = {'_meta': '절벽 단어 화면용 · tools/cliff/to_app.py', 'ends': ends, 'words': words, 'conv': []}
json.dump(out, open(R / 'assets/data/wordsets/lo_cliff_words.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(words), '낱말 · 뺀 줄', skipped, '· 구간 끝', ends)
