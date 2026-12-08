#!/usr/bin/env python3
"""라오어 절벽구간 산출 — 우즈베크어·카자흐어앱과 같은 방식(누적 55·60·70·80% 에 처음 닿는 순위 = 구간 끝).

  ~/venvs/lo/bin/python tools/cliff/cliff_lo.py <말뭉치 폴더> <출력 폴더>

- 말뭉치: 폴더 안 spoken_*.txt.gz(강연·교육 영상 자막) · web_*.txt.gz(웹 문장)를 읽는다. 공개 저장소라 제공처 이름은 적지 않는다.
  라오 문자가 절반이 안 되는 줄(다른 언어가 섞인 줄)은 뺀다. 같은 줄이 되풀이되면 한 번만 센다(웹 문장의 메뉴·광고 되풀이).
- 낱말 쪼개기: 라오어는 띄어쓰기가 없어 사전식 쪼개기(laonlp)를 쓴다. 회화 커버율을 셀 때도 같은 쪼개기로 맞춘다(tokens()).
  쪼개기 오류가 있다(사전에 없는 이름·외래어는 글자 조각으로 흩어짐) — 한 글자 조각과 숫자는 뺀다. 순위표 위쪽은 사람이 한 번 본다.
- 섞는 법: plain(그냥 합침) · balanced(구어와 웹이 토큰 수로 반반이 되게 구어에 가중치) · spoken · web.
  구어 자료가 아주 적다(수천 낱말) — balanced 는 참고로만 보고 기준은 plain.
출력: lo_top2500_<mix>.csv(rank,token,freq,cum_pct) · lo_cliff_summary.json
"""
import csv, gzip, json, re, sys
from collections import Counter
from pathlib import Path

from laonlp.tokenize import word_tokenize

LAO = re.compile(r'[຀-໿]')
LAO_RUN = re.compile(r'[຀-໿]+')
DIGIT = re.compile(r'[໐-໙]')
TARGETS = (55, 60, 70, 80)


def norm(s):
    return s.replace('ໍາ', 'ຳ').replace('​', '').replace('ໜ', 'ຫນ').replace('ໝ', 'ຫມ')


def tokens(line):
    """한 줄 → 라오어 낱말 목록(빈도표와 회화 커버율이 함께 쓰는 쪼개기)."""
    out = []
    for run in LAO_RUN.findall(norm(line)):
        for w in word_tokenize(run):
            w = w.strip()
            if not w or DIGIT.search(w) or w in ('ໆ', 'ຯ'):
                continue
            if len(w) < 2 and w not in ONE:   # 부호 없이 글자 하나뿐인 조각은 쪼개기 찌꺼기(ບໍ່·ມີ 같은 낱말은 부호가 붙어 두 글자 이상)
                continue
            out.append(w)
    return out


# 글자 하나로 된 진짜 낱말은 없다시피 하다(모음 기호가 붙어 두 글자 이상) — 예외가 보이면 여기에.
ONE = set()


def load(src, kind):
    seen, lines = set(), []
    for p in sorted(Path(src).glob(f'{kind}_*.txt.gz')):
        try:
            with gzip.open(p, 'rt', encoding='utf-8', errors='ignore') as fh:
                for l in fh:
                    l = l.strip()
                    if not l or l in seen:
                        continue
                    n = len(LAO.findall(l))
                    if n < 4 or n < len(l.replace(' ', '')) * 0.5:
                        continue
                    seen.add(l); lines.append(l)
        except EOFError:
            print(f'! {p.name}: 파일이 끊겨 있음 — 읽은 데까지만 씀', file=sys.stderr)
    return lines


def cliff(c):
    total = sum(c.values())
    rows, s, ends, ti = [], 0, [], 0
    for r, (t, f) in enumerate(sorted(c.items(), key=lambda x: -x[1]), 1):
        s += f
        p = s / total * 100
        rows.append((r, t, f, round(p, 2)))
        while ti < len(TARGETS) and p >= TARGETS[ti]:
            ends.append(r); ti += 1
    cov = {n: rows[n - 1][3] for n in (500, 1000, 1500, 2000, 2500) if len(rows) >= n}
    return rows, ends, cov, total


def main(src, out):
    out = Path(out); out.mkdir(parents=True, exist_ok=True)
    cnt, nlines = {}, {}
    for kind in ('spoken', 'web'):
        lines = load(src, kind)
        nlines[kind] = len(lines)
        c = Counter()
        for i, l in enumerate(lines):
            c.update(tokens(l))
            if i and i % 50000 == 0:
                print(f'{kind} {i}/{len(lines)}', file=sys.stderr)
        cnt[kind] = c
    ns, nw = sum(cnt['spoken'].values()), sum(cnt['web'].values())
    mixes = {'plain': cnt['spoken'] + cnt['web'], 'spoken': cnt['spoken'], 'web': cnt['web']}
    wgt = nw / ns if ns else 1
    bal = Counter({t: f * wgt for t, f in cnt['spoken'].items()}); bal.update(cnt['web'])
    mixes['balanced'] = bal
    summary = {'lines': nlines, 'tokens': {'spoken': ns, 'web': nw}, 'balanced_spoken_weight': round(wgt, 2), 'mixes': {}}
    for name, c in mixes.items():
        rows, ends, cov, total = cliff(c)
        if not total:
            continue
        summary['mixes'][name] = {'ends': ends, 'coverage_at': cov, 'types': len(rows)}
        with open(out / f'lo_top2500_{name}.csv', 'w', newline='', encoding='utf-8') as fh:
            w = csv.writer(fh); w.writerow(['rank', 'token', 'freq', 'cum_pct'])
            for r, t, f, p in rows[:2500]:
                w.writerow([r, t, round(f, 1), p])
    json.dump(summary, open(out / 'lo_cliff_summary.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(json.dumps(summary, ensure_ascii=False, indent=1))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
