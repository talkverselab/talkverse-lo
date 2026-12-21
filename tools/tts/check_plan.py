#!/usr/bin/python3
"""감정 계획 검사. python3 tools/tts/check_plan.py [편id...] — 배역 목소리·감정이 voices.json 에 있는지, 계획 본문이 회화 본문과 같은지."""
import json, re, sys
import ttslib as L
import cfg as C
norm = lambda s: re.sub(r'[\s….,!?~។៕"“”]', '', s).lower()
ids = sys.argv[1:] or L.planned(); bad = 0
for ep in ids:
    try:
        P = json.load(open(f'{L.R}/data/tts/plan/{ep}.json', encoding='utf-8'))
    except FileNotFoundError:
        print('없음', ep); bad += 1; continue
    d = json.load(open(L.EP[ep], encoding='utf-8')); errs = []
    for k, v in P['cast'].items():
        if v not in L.V['voices']: errs.append(f'cast {k}={v}')
    for t in d['turns']:
        T = P['turns'].get(str(t['num']))
        if not T:
            if (t.get(C.TK) or '').strip(): errs.append(f"턴 {t['num']} 없음")
            continue
        if norm(''.join(s[1] for s in T['segs'])) != norm(t[C.TK]): errs.append(f"턴 {t['num']} 본문 다름")
        for s in T['segs']:
            if s[0] not in L.V['emotions']: errs.append(f"턴 {t['num']} 감정 {s[0]}")
    if errs:
        bad += 1; print(ep, *errs[:5], sep='\n  ')
print('검사', len(ids), '문제', bad)
