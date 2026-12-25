#!/usr/bin/env python3
"""대사를 고친 뒤 새로 생긴 한국어(제목·장면·대사 뜻·표현)만 20개 언어로 옮긴다. Opus 5.6, 두 언어씩 한 호출.
  python3 tools/i18n/tr_missing.py <작업 폴더> [--show]     # 이미 옮긴 것은 건너뜀 → data/i18n/content_tr/<코드>/{newconv,tv}.json 에 더함(옛 문구는 그대로 둠)
"""
import json, os, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
TR = ROOT / 'data/i18n/content_tr'
W = pathlib.Path(sys.argv[1]); (W / 'empty').mkdir(parents=True, exist_ok=True)
NAME = dict(en='영어', ja='일본어', de='독일어', fr='프랑스어', es='스페인어', it='이탈리아어', nl='네덜란드어', pl='폴란드어', pt='포르투갈어(브라질)', ru='러시아어', tr='튀르키예어', vi='베트남어', id='인도네시아어', ms='말레이어', fil='필리핀어(타갈로그어)', hi='힌디어', kk='카자흐어', km='크메르어', mn='몽골어', my='미얀마어', th='태국어', uz='우즈베크어(라틴 문자)', sv='스웨덴어', **{'zh-Hant': '중국어 번체(대만)', 'zh': '중국어 간체'})
PH = re.compile(r'\{[^{}]*\}')
codes = sorted(d.name for d in TR.iterdir() if d.is_dir())
load = lambda c, f: json.loads((TR / c / f'{f}.json').read_text(encoding='utf-8'))
have = {c: {**load(c, 'newconv'), **load(c, 'tv')} for c in codes}
names = {c: load(c, 'names') for c in codes}
eps = []; cur = None
for f in ('tv', 'l1', 'l2', 'l3'):
    for l in (ROOT / f'data/newconv/review/{f}.txt').read_text(encoding='utf-8').split('\n'):
        p = l.split('|')
        if l.startswith('@'):
            cur = dict(area='tv' if f == 'tv' else 'newconv', id=p[0][1:], b=p[1], rows=[('제목', p[2], ''), ('장면', p[-1], '')]); eps.append(cur)
        elif len(p) > 2 and p[0] in 'ABCDE' and p[0]: cur['rows'].append((p[0], p[2], p[1]))
        elif p[0] == '+': cur['rows'] += [('표현', p[2], p[1]), ('쓰임', p[3], '')]
area, items, ctx = {}, [], []
for e in eps:
    if not any(k and any(k not in have[c] for c in codes) for _, k, _ in e['rows']): continue
    ctx.append(f"\n## {e['id']} (상대 {e['b']})")
    for tag, ko, lo in e['rows']:
        if ko and any(ko not in have[c] for c in codes) and ko not in area:
            area[ko] = e['area']; items.append(ko); ctx.append(f'[{len(items)}] {tag}: {ko}' + (f'  ⟵ {lo}' if lo else ''))
        elif tag not in ('표현', '쓰임'): ctx.append(f'{tag}: {ko}')
def prompt(cs): return f"""너는 라오어 학습 앱(12세 이용가)의 번역 담당이다. 도구를 쓰지 말고 글만 답한다.
아래는 회화 원고다. 번호 [n] 이 붙은 줄만 {' 와 '.join(f'{NAME[c]}({c})' for c in cs)} 로 옮긴다. 번호 없는 줄은 앞뒤 흐름을 보라고 넣은 것이다.
규칙:
- 화면에서 라오어 문장 밑에 붙는 뜻풀이다. ⟵ 뒤의 라오어와 한국어 뜻에 맞게, 그 언어 사람이 실제로 말하는 자연스러운 말로 쓴다. 덧붙이거나 빼지 않는다.
- 말투: 한국어가 반말이면 친한 사이 말투(du/tu/タメ口 등), 존댓말이면 정중한 말투.
- A 는 배우는 사람이고 성별과 나라를 모른다. 「우리나라」는 한국이 아니라 「내 나라」로 옮긴다. 성별이 드러나지 않는 말을 고른다.
- {{name}} 같은 자리표는 그대로 한 번씩 남긴다(붙은 한국어 조사는 옮기지 않는다). 한국어 줄에 {{name}} 이 한 번 있으면 번역에도 꼭 한 번만 쓴다(두 번째는 대명사 없이 돌려 말한다). 한국어 줄에 없으면 쓰지 않는다. 이름 표기: {' / '.join(c + ' ' + ', '.join(f'{k}={v}' for k, v in names[c].items()) for c in cs)}.
- 표현 뜻의 「…」 는 살린다. 마크루트 라임을 「kaffir」 로 쓰지 않는다. 한글·라오 글자를 남기지 않는다.
{chr(10).join(ctx)}

줄 앞의 「제목:」「장면:」「표현:」「쓰임:」「A:」 표시는 번역에 넣지 않는다.
출력: JSON 한 개만: {{{', '.join(f'"{c}": {{"1": "…", …}}' for c in cs)}}} — 번호 1~{len(items)} 모두.
"""
print(len(items), '문구 ·', len(codes), '언어', flush=True)
if '--show' in sys.argv: print(prompt(codes[:2])); sys.exit()
for i in range(0, len(codes), 2):
    cs = codes[i:i + 2]; out = W / f"{'_'.join(cs)}.json"
    for k in range(3):
        if not out.exists():
            r = subprocess.run([os.path.expanduser('~/.local/bin/claude'), '-p', '--model', 'claude-opus-5-6', '--output-format', 'json'], input=prompt(cs), cwd=W / 'empty', capture_output=True, text=True, env={**os.environ, 'CLAUDE_CONFIG_DIR': os.environ.get('CLAUDE_CONFIG_DIR') or os.path.expanduser('~/.claude-world')})
            d = json.loads(r.stdout); assert d.get('modelUsage') and all('opus-5-6' in m for m in d['modelUsage']), d
            t = d['result']; out.write_text(t[t.find('{'):t.rfind('}') + 1], encoding='utf-8')
        try: j = json.loads(out.read_text(encoding='utf-8'))
        except ValueError: j = {}
        bad = [(c, n, ko, v) for c in cs for n, ko in enumerate(items, 1) for v in [str(j.get(c, {}).get(str(n), '')).strip()]
               if not v or re.search('[가-힣\u0e80-\u0eff]', PH.sub('', v)) or sorted(PH.findall(v)) != sorted(PH.findall(ko)) or 'kaffir' in v.lower() or re.match(r'(場面|場景|タイトル|標題|Көрініс|Тақырып|Scene|Szene|Scène|Escena|Scena|Cena|Scène|Bối cảnh|Cảnh|Tiêu đề|Title|Titel|Título|Titolo|Sahna|Sarlavha|ฉาก|ชื่อเรื่อง|[ABC])\s*[:：]', v)]
        if not bad: break
        print('어긋남', cs, len(bad), bad[:4], flush=True); out.rename(out.with_suffix(f'.bad{k}'))
    else: sys.exit(f'세 번 어긋남 {cs}')
    for c in cs:
        for a in ('newconv', 'tv'):
            m = load(c, a); m.update({ko: j[c][str(n)].strip() for n, ko in enumerate(items, 1) if area[ko] == a})
            (TR / c / f'{a}.json').write_text(json.dumps(m, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print('끝', *cs, flush=True)
