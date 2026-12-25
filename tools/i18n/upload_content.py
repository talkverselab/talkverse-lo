#!/usr/bin/env python3
"""뜻풀이 묶음(build/i18n_content) 서버와 견주기 · 올리기 · 다시 읽어 확인. 먼저 pack_content.py 를 돌린다.
  python3 tools/i18n/upload_content.py <사본 폴더> [--upload]   # 빠지는 문장이 있으면 올리지 않는다"""
import glob, json, os, subprocess, sys, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
bk = sys.argv[1]; os.makedirs(bk, exist_ok=True)
F = {os.path.basename(f): f for f in sorted(glob.glob('build/i18n_content/*.json'))}
get = lambda c: urllib.request.urlopen(urllib.request.Request(f'https://auth.talkverse.uk/art/script/lo/i18n_content/{c}?t={time.time()}', headers={'User-Agent': 'talkverse-lo/0.1'}), timeout=60).read()
def cmp(c):
    b = get(c); open(f'{bk}/{c}', 'wb').write(b)
    f = lambda j: {**j['s'], **{a: b for a, b in j['t']}}
    o, n = f(json.loads(b)), f(json.load(open(F[c], encoding='utf-8')))
    return c, len(n.keys() - o.keys()), len(o.keys() - n.keys()), sum(o[k] != n[k] for k in o.keys() & n.keys())
def up(c):
    r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'talkverse-art/script/lo/i18n_content/{c}', '--file', F[c], '--content-type', 'application/json; charset=utf-8', '--remote'], capture_output=True, text=True)
    return c, r.returncode == 0 and get(c) == open(F[c], 'rb').read(), r.stderr[-200:] if r.returncode else ''
with ThreadPoolExecutor(4) as ex:
    d = list(ex.map(cmp, F)); print('언어', len(d), '더함', sorted({x[1] for x in d}), '빠짐', sum(x[2] for x in d), '바뀜', sum(x[3] for x in d))
    if any(x[2] for x in d): sys.exit('빠지는 문장이 있어 멈춤')
    if '--upload' in sys.argv:
        r = list(ex.map(up, F)); print('올리고 다시 읽어 일치', sum(x[1] for x in r), '/', len(r)); [print(x) for x in r if not x[1]]; sys.exit(not all(x[1] for x in r))
