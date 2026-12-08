#!/usr/bin/env python3
"""새 회화 확정본(data/newconv/review/l*.txt)의 한국어(제목·장면·대사 뜻·통째 표현 뜻·쓰임) → data/i18n/content_src/newconv.json.

  python3 tools/i18n/newconv_extract.py

항목 = {"ko": 한국어, "lo": 같은 줄의 라오어(있으면)}. 같은 한국어는 한 번만. 조각·검사는 tools/i18n/newconv_work.py.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
rows, seen = [], set()


def add(ko, lo=''):
    ko = ko.strip()
    if ko and ko not in seen:
        seen.add(ko); rows.append({'ko': ko, 'lo': lo} if lo else {'ko': ko})


for lv in ('l1', 'l2', 'l3'):
    for line in (ROOT / f'data/newconv/review/{lv}.txt').read_text(encoding='utf-8').split('\n'):
        if not line or line.startswith('#'): continue
        p = line.split('|')
        if p[0].startswith('@'):
            add(p[2]); add(p[3])
        elif p[0] == '+':
            add(p[2], p[1]); add(p[3])
        elif p[0] in 'AB':
            add(p[2], p[1])
(ROOT / 'data/i18n/content_src/newconv.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
print(len(rows), '항목 ·', sum(len(r['ko']) for r in rows), '글자')
