#!/usr/bin/env python3
"""필수 회화 확정본(data/newconv/review/tv.txt) → 앱 편 파일 assets/data/dialogues/R1/life/tv_NN.json.

  python3 tools/newconv/tv_to_app.py

· series = 「토크버스 필수 회화」(태그를 읽는 앱은 목록 맨 위에 「★ 필수」, 지금 lo 앱은 R1 생활 목록에 보통 편처럼 보인다).
· 무료. 장면 끝의 「C=…, D=…」 풀이는 화자표(speakers)로 옮기고 장면 글에서는 뺀다.
· 통째 표현은 to_app.py 처럼 처음 나오는 턴의 note 에 「라오어 = 뜻 · 쓰임」.
"""
import json, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = f'{R}/data/newconv/review/tv.txt'
OUT = f'{R}/assets/data/dialogues/R1/life'
# 덧화자 이름(라오 문자) — 장면 글의 C=… 풀이와 같은 사람
EXTRA = {'tv_07': {'C': 'ຄຳແພງ', 'D': 'ຄຳ', 'E': 'ນົກ'}, 'tv_09': {'C': 'ບົວຈັນ'}}

def names():
    """이름표 라오어 → 한국어(data/newconv/names.tsv). 화면은 한국어 이름을 화면 언어로 옮겨 보인다."""
    return dict(l.split('\t')[:2] for l in open(f'{R}/data/newconv/names.tsv', encoding='utf-8').read().split('\n') if l and not l.startswith('#'))



def core(lo):
    return re.split(r'[…/(]', lo)[0].strip()


def episodes():
    eps = []
    for raw in open(SRC, encoding='utf-8').read().split('\n'):
        p = raw.split('|')
        if not raw.strip() or raw.startswith('#'): continue
        if p[0].startswith('@'):
            scene = re.sub(r'\s*[A-E]=.*$', '', p[4]).strip()
            eps.append({'id': p[0][1:], 'b': p[1], 'title': p[2], 'emoji': p[3], 'scene': scene, 'turns': [], 'chunks': []})
        elif p[0] == '?': pass
        elif p[0] == '+': eps[-1]['chunks'].append(p[1:4])
        else: eps[-1]['turns'].append(p[:3])
    return eps


def main():
    for e in episodes():
        turns = [{'num': i, 'speaker': t[0], 'th': t[1], 'rd': '', 'ko': t[2], 'note': '', 'tags': [], 'new': [], 'lemmas': []}
                 for i, t in enumerate(e['turns'], 1)]
        for lo, ko, use in e['chunks']:
            hit = next((t for t in turns if core(lo) and core(lo) in t['th']), turns[-1])
            hit['note'] = (hit['note'] + '\n' if hit['note'] else '') + f'{lo} = {ko} · {use}'
        sp = {'A': '{name}', 'B': e['b'], **EXTRA.get(e['id'], {})}
        j = {'id': e['id'], 'region': 'R1', 'island': 'life', 'kind': 'short', 'purpose': ['life'], 'domain': ['life'],
             'title': e['title'], 'emoji': e['emoji'], 'scene': e['scene'], 'where': '', 'speakers': sp, 'speakersKo': {k: names()[v] for k, v in sp.items() if k != 'A'},
             'register': 'casual', 'twist': len(turns), 'flags': [], 'goal': '', 'expressions': [c[0] for c in e['chunks']],
             'series': '토크버스 필수 회화', 'free': True, 'turns': turns}
        os.makedirs(OUT, exist_ok=True)
        json.dump(j, open(f'{OUT}/{e["id"]}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        print(e['id'], len(turns), '턴', sorted(sp))


if __name__ == '__main__':
    main()
