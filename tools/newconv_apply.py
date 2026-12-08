#!/usr/bin/env python3
"""검수 반영: 밑글(draft/<lv>.txt)의 <첫 편 id> 부터 끝까지에 바꿈 목록을 적용해 review/<lv>.txt 에 잇는다.
쓰기: python3 tools/newconv_apply.py l3 l3_tr_01 바꿈.tsv   (바꿈.tsv = 「옛 글<TAB>새 글」 한 줄씩, 옛 글은 그 범위에 꼭 한 번 나와야 함)
줄 끝 출처: 밑글 그대로면 draft, 고쳤으면 gemini."""
import sys
from pathlib import Path
lv, first, tsv = sys.argv[1:4]
d = Path(f'data/newconv/draft/{lv}.txt').read_text(encoding='utf-8')
tail = d[d.index('@' + first + '|'):]
out = tail
for ln in Path(tsv).read_text(encoding='utf-8').splitlines():
    if not ln.strip(): continue
    a, b = ln.split('\t')
    assert out.count(a) == 1, (a, out.count(a))
    out = out.replace(a, b)
D = set(d.splitlines())
new = [l + ('|draft' if l in D else '|gemini') if l[:2] in ('A|', 'B|') else l for l in out.splitlines()]
rp = Path(f'data/newconv/review/{lv}.txt')
head = rp.read_text(encoding='utf-8').splitlines() if rp.exists() else [f'# {lv.upper()} 확정본 — 밑글(draft/{lv}.txt)에 Gemini 검수(gemini/raw/{lv}_*.md)를 반영. 줄 끝 = 출처(gemini 고침 / draft 그대로).']
j = next((k for k, l in enumerate(head) if l.startswith('@' + first + '|')), len(head))
allv = head[:j] + new
rp.write_text('\n'.join(allv) + '\n', encoding='utf-8')
print(lv, sum(l.startswith('@') for l in allv), '편 · gemini', sum(l.endswith('|gemini') for l in allv), '· draft', sum(l.endswith('|draft') for l in allv))
