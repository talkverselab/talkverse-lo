#!/usr/bin/env python3
"""회화 이름표(data/newconv/names.tsv) → 20개 언어 data/i18n/content_tr/<코드>/names.json {한국어 이름: 화면 이름}. Opus 5.6 한 호출.
이미 옮긴 대사에 나오는 이름은 그 철자를 따르게 예문을 붙인다.  python3 tools/i18n/names_tr.py <빈 작업 폴더>"""
import json, os, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
TR = ROOT / 'data/i18n/content_tr'
names = [l.split('\t') for l in (ROOT / 'data/newconv/names.tsv').read_text(encoding='utf-8').split('\n') if l and l[0] != '#']
codes = sorted(d.name for d in TR.iterdir() if d.is_dir())
tr = {c: {k: v for f in ('newconv', 'tv') for p in TR.glob(f'{c}/{f}*.json') for k, v in json.loads(p.read_text(encoding='utf-8')).items()} for c in codes}
ex = []
for lo, ko, *_ in names:
    word = ko if ko == '분 아저씨' else ko.split()[0]
    hit = [k for k in tr['en'] if len(k) < 70 and re.search(rf'(?<![가-힣]){word}(?=[!,.? ]|아|야|이|와|의|에게|예요|$)', k)]
    if ko in ('폰', '짠', '팁', '앤', '캄'): hit = [k for k in hit if re.search(rf'(^|[ (]){word}[!,]|{word} (오빠|형)|집주인 {word}|손님 {word}|친구 {word}|저는 {word}', k)]
    for k in sorted(hit, key=len)[:1]:
        ex.append(f'[{ko}] {k}\n' + '\n'.join(f'  {c}: {tr[c].get(k, "")}' for c in codes))
prompt = f"""너는 라오어 학습 앱의 번역 담당이다. 도구를 쓰지 말고 글만 답한다.
회화에서 말하는 사람 이름표를 20개 화면 언어로 쓴다. 뜻으로 옮기지 말고 라오어 소리대로 그 언어 글자로 쓴다. 이름표 하나에 한 사람이다.
규칙:
- 라틴 문자 언어: 라오스에서 흔히 쓰는 로마자 이름 철자(예: Somsak, Vilay, Bounmy). 일본어 = 가타카나, zh-Hant = 대만식 한자 음역, 태국어·크메르어·미얀마어·힌디어 = 그 글자, 카자흐어·몽골어 = 키릴 문자.
- 아래 「이미 옮긴 예문」에 나온 이름은 그 언어에서 쓴 철자를 그대로 따른다.
- 「선생님」「아주머니」「아저씨」가 붙은 이름은 그 언어에서 자연스러운 호칭을 붙인다(예: 영어 Ms. Sida, Auntie Daeng, Uncle Boun).
- 한글·라오 글자를 쓰지 않는다.
이름(한국어 | 라오어 | 성별):
{chr(10).join(f'{n[1]} | {n[0]} | {n[2] or "-"}' for n in names)}

이미 옮긴 예문:
{chr(10).join(ex)}

출력: JSON 한 개만: {{"<언어 코드>": {{"<한국어 이름>": "<이름표>", ...}}, ...}} 언어 코드 {', '.join(codes)} 모두, 이름 {len(names)}개 모두.
"""
if '--show' in sys.argv: print(prompt[-6000:]); print(len(ex)); sys.exit()
r = subprocess.run([os.path.expanduser('~/.local/bin/claude'), '-p', '--model', 'claude-opus-5-6', '--output-format', 'json'], input=prompt, cwd=sys.argv[1], capture_output=True, text=True,
                   env={**os.environ, 'CLAUDE_CONFIG_DIR': os.environ.get('CLAUDE_CONFIG_DIR') or os.path.expanduser('~/.claude-world')})
d = json.loads(r.stdout); assert d.get('modelUsage') and all('opus-5-6' in m for m in d['modelUsage']), d.get('modelUsage')
t = d['result']; j = json.loads(t[t.index('{'):t.rindex('}') + 1]); bad = 0
for c in codes:
    m = {n[1]: (j.get(c, {}).get(n[1]) or '').strip() for n in names}
    for k, v in m.items():
        if not v or re.search('[가-힣\u0e80-\u0eff]', v) or (c != 'th' and re.search('[\u0e00-\u0e7f]', v)): bad += 1; print('어긋남', c, k, v)
    (TR / c / 'names.json').write_text(json.dumps(m, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
print('끝', len(codes), '언어 ×', len(names), '어긋남', bad)
