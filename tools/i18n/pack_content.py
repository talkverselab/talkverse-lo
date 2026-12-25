#!/usr/bin/env python3
"""학습 자료 뜻풀이 번역 원고 → 서버 묶음.

  python3 tools/i18n/pack_content.py            # 묶음만 만들어 수를 본다(build/i18n_content/<코드>.json)
  python3 tools/i18n/pack_content.py --upload   # 서버 script/lo/i18n_content/<코드>.json 에 올린다

원고 = data/i18n/content_tr/<코드>/*.json {한국어: 번역}. 앱(lib/core/ui_lang.dart)은 고른 언어의 묶음만 받아
화면 문구 묶음 뒤에 얹는다. 그래서 화면 문구와 같은 키는 뺀다(화면 문구가 이긴다).
`{name}` 이 든 문장은 앱이 이름을 넣은 뒤에 그리므로 틀(t)로 보낸다.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


def ph_key(x):
    # {낱말|번호} 색칠 표시는 안의 낱말이 번역되므로 번호만 견준다
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def notes():
    sys.path.insert(0, str(ROOT / 'tools'))
    import glob
    import newconv_prompt as n
    part = {}
    for lv in ('l1', 'l2', 'l3'):
        for e in n.episodes(str(ROOT / f'data/newconv/review/{lv}.txt')):
            for c in e['chunks']: part[f'{c[0]} = {c[1]} · {c[2]}'] = (c[0], c[1], c[2])
    tv = ROOT / 'data/newconv/review/tv.txt'  # 필수 회화 통째 표현(2026-12-25)
    if tv.exists():
        for line in tv.read_text(encoding='utf-8').split('\n'):
            q = line.split('|')
            if q[0] == '+' and len(q) >= 4: part[f'{q[1]} = {q[2]} · {q[3]}'] = (q[1], q[2], q[3])
    out = {k: tuple(map(tuple, v)) for k, v in json.loads((ROOT / 'data/i18n/notes_old.json').read_text(encoding='utf-8')).items()}  # 고치기 전 메모 — 서버·깔린 앱에 남은 옛 편이 쓴다
    for p in glob.glob(str(ROOT / 'assets/data/dialogues/R[0-4]/*/*.json')):
        for t in json.loads(Path(p).read_text(encoding='utf-8'))['turns']:
            if t.get('note'): out[t['note']] = [part[x] for x in t['note'].split('\n')]
    return out


NOTES = {}


def main():
    NOTES.update(notes())
    ui = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    out_dir = ROOT / 'build/i18n_content'
    out_dir.mkdir(parents=True, exist_ok=True)
    for d in sorted((ROOT / 'data/i18n/content_tr').iterdir()):
        if not d.is_dir(): continue
        s, t, empty, han, ph = {}, [], 0, 0, 0
        for p in sorted(d.glob('*.json')):
            for ko, tr in json.loads(p.read_text(encoding='utf-8')).items():
                if ko in ui: continue
                if not tr: empty += 1; continue
                if HAN.search(PH.sub('', tr)): han += 1; continue
                if sorted(map(ph_key, PH.findall(ko))) != sorted(map(ph_key, PH.findall(tr))): ph += 1; continue
                if '{name}' in ko:
                    t.append([ko.replace('{name}', '{0}'), tr.replace('{name}', '{0}')])
                else:
                    s[ko] = tr
        # 통째 표현 메모(회화 턴 note = 「라오어 = 뜻 · 언제 쓰는지」, 한 턴에 여럿이면 줄바꿈) — 뜻·쓰임 번역을 같은 꼴로 다시 짠다
        for note, parts in NOTES.items():
            got = [(lo, s.get(ko), s.get(use)) for lo, ko, use in parts]
            if all(a and b for _, a, b in got): s[note] = '\n'.join(f'{lo} = {a} · {b}' for lo, a, b in got)
            # 표현 안에 「 = 」가 있으면 앱(showNote)은 첫 「 = 」 뒤를 통째로 찾는다 — 그 꼴도 싣는다(tv_05 ສອງໝື່ນ = ຊາວພັນ)
            for lo, ko, _ in parts:
                if ' = ' in lo and s.get(ko): s[f"{lo.split(' = ', 1)[1]} = {ko}"] = f"{lo.split(' = ', 1)[1]} = {s[ko]}"
        f = out_dir / f'{d.name}.json'
        f.write_text(json.dumps({'s': s, 't': t}, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
        print(f'{d.name}: 문장 {len(s)} · 이름 틀 {len(t)} · 빈 값 {empty} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph} · {f.stat().st_size // 1024}KB')
        if '--upload' in sys.argv:
            r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'talkverse-art/script/lo/i18n_content/{d.name}.json', '--file', str(f),
                                '--content-type', 'application/json; charset=utf-8', '--remote'], cwd=ROOT, capture_output=True, text=True)
            if r.returncode != 0: sys.exit(f'올리기 실패 {d.name}\n{r.stdout[-300:]}{r.stderr[-300:]}')
            print('  올림')


if __name__ == '__main__':
    main()
