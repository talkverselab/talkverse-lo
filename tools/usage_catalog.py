#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(~/talkverse/_shared/talkverse_usage/USAGE_LOG.md §앱 5).
  python3 tools/usage_catalog.py [빌드 번호]
라오어앱에는 회화만 있다(태국어 문법·언어감각·L0 문장·말하기 시험은 12-25 에 지움). 화면 ID = 편 id, 무료 = 편 파일의 free 표시.
편이 늘거나 잠금 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
pages = []
for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R*/*/*.json')):
    e = json.load(open(p, encoding='utf-8'))
    pages.append({'page': e['id'], 'tier': 'free' if e.get('free') is True else 'pro', 'title': e.get('title_ko') or e.get('title') or e['id']})
assert all(re.fullmatch(r'[\w./:#-]{1,120}', x['page'], re.A) for x in pages) and len({x['page'] for x in pages}) == len(pages)
json.dump({**({'build': int(sys.argv[1])} if len(sys.argv) > 1 else {}), 'pages': pages}, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(x['tier'] == t for x in pages) for t in ('free', 'pro')}, '필수', sum(x['page'].startswith('tv_') for x in pages))
