#!/usr/bin/env python3
"""낱말 표 고치기(2026-12-26, 사용자 결정) — data/cliff/lo_top1500_ko.tsv 와 번역 data/cliff/tr. 여러 번 돌려도 같다.
비고 「겹침」 = 철자만 다른 같은 낱말(앞 순위 하나만 남김), 「구」 = 두 낱말이 이어진 꼴, 「조각」 = 말뭉치 토막. 순위는 다시 매기지 않는다.
뜻이 바뀐 낱말은 번역에서 지워 두고 tools/i18n/gloss_tr.py 로 다시 채운다."""
import json, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
# 뺄 순위 → 남길 순위
DUP = {138: 35, 169: 39, 188: 41, 153: 90, 262: 104, 288: 160, 352: 111, 1450: 111, 436: 70, 1309: 370, 1396: 246, 670: 402,
       1463: 245, 1094: 394, 1407: 465, 762: 517, 1381: 614, 1182: 616, 1335: 683, 1217: 904, 1046: 671, 1344: 685}
PHRASE = [49, 69, 362, 559]
PIECE = [64, 595, 739]
KO = {517: ('명', '뒤, 후, 등(신체)'), 1010: ('형', '능숙하다, 전문적이다'), 1038: ('명', '과정, (사회) 운동'), 1042: ('명', '고기, 살'),
      1068: ('동', '발효시키다, 삭히다'), 1241: ('동', '구하다, 구출하다, (돈을) 빌리다'), 1291: ('동', '함께 일하다, 행사에 참여하다'),
      1298: ('동', '행정을 맡아보다'), 1500: ('명', '둔덕, 언덕')}
SAME_TR = {904: ('큰, 왕실의', 1217)}  # 뜻은 그대로, 덧말만 뺌 — 번역은 겹친 줄 것을 씀
f = R / 'data/cliff/lo_top1500_ko.tsv'
rows = [(l.split('\t') + [''] * 5)[:5] for l in f.read_text(encoding='utf-8').split('\n') if l]
by = {int(r[0]): r for r in rows}
changed = {k for k, (_, ko) in KO.items() if by[k][3] != ko}
for k in DUP: by[k][4] = '겹침'
for k in PHRASE: by[k][4] = '구'
for k in PIECE: by[k][4] = '조각'
for k, (pos, ko) in KO.items():
    by[k][2], by[k][3] = pos, ko
    if by[k][4] == '고유': by[k][4] = ''
for k, (ko, _) in SAME_TR.items(): by[k][3] = ko
f.write_text('\n'.join('\t'.join(r) for r in rows) + '\n', encoding='utf-8')
for t in sorted((R / 'data/cliff/tr').glob('*.json')):
    d = json.loads(t.read_text(encoding='utf-8'))
    for k, (_, src) in SAME_TR.items():
        if str(src) in d: d[str(k)] = d[str(src)]
    for k in [*DUP, *PHRASE, *PIECE, *changed]: d.pop(str(k), None)
    t.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
o = pathlib.Path.home() / 'talkverse/READY/hints_run/renamed/lo.tsv'
o.write_text(''.join(f'{by[k][1]}\t{by[DUP[k]][1] if k in DUP else ""}\n' for k in sorted([*DUP, *PHRASE, *PIECE])), encoding='utf-8')
print('겹침', len(DUP), '구', len(PHRASE), '조각', len(PIECE), '· 뜻', len(KO) + len(SAME_TR), '· 다시 옮길 것', len(changed))
