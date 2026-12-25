#!/usr/bin/env python3
"""낱말 뜻(data/cliff/lo_top1500_ko.tsv, 조각 뺌) → 20개 언어 data/cliff/tr/<코드>.json {순위: 뜻}.
번역 = Opus 5.6(claude -p, 글만). 한 번에 한 호출. 이미 있는 언어는 건너뛴다.  python3 tools/i18n/gloss_tr.py <빈 작업 폴더> [코드…]"""
import json, os, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
MODEL = 'claude-opus-5-6'
NAMES = {'en':'영어','ja':'일본어','zh-Hant':'번체 중국어(대만)','vi':'베트남어','th':'태국어','es':'스페인어','de':'독일어','fr':'프랑스어','it':'이탈리아어','nl':'네덜란드어','pt':'포르투갈어(브라질)','id':'인도네시아어','ms':'말레이어','fil':'필리핀어(타갈로그)','km':'크메르어','my':'미얀마어','hi':'힌디어','kk':'카자흐어(키릴 문자)','mn':'몽골어(키릴 문자)','uz':'우즈베크어(라틴 문자)'}
rows = [l.split('\t') for l in (ROOT / 'data/cliff/lo_top1500_ko.tsv').read_text(encoding='utf-8').split('\n') if l]
rows = [r for r in rows if r[4] not in ('조각', '겹침', '구')]
work = pathlib.Path(sys.argv[1]); work.mkdir(parents=True, exist_ok=True)
out = ROOT / 'data/cliff/tr'; out.mkdir(exist_ok=True)

def ask(code, part):
    body = '\n'.join(f'{r[0]}\t{r[1]}\t{r[2]}\t{r[3]}' for r in part)
    p = f"""너는 라오어 학습 앱의 낱말 뜻풀이 번역 담당이다. 도구를 쓰지 말고 글만 답한다.
아래 라오어 낱말의 뜻을 {NAMES[code]}({code})로 쓴다. 줄 형식: 번호<TAB>라오어<TAB>품사<TAB>한국어 뜻(검수를 마친 것). 그 언어 사용자가 보는 낱말 카드에 실린다.
규칙:
- 한국어 뜻과 같은 뜻을, 같은 차례로, 그 언어 사전처럼 짧게(최대 세 개, 쉼표로 구분). 한국어가 모호하면 라오어 낱말의 뜻을 보고 고른다. 새 뜻을 보태지 않는다.
- 한 낱말에 한국어 뜻이 여럿이어도 그 언어에서 한 낱말이면 하나로 합친다.
- 기능어·분류사·끝말은 그 언어로 구실을 짧게 적는다(예: 영어 「classifier for boats」, 「question particle」). 「~」는 그 언어에서 자연스러운 꼴로.
- 한글과 라오 글자를 쓰지 않는다. 라틴 문자 언어는 문장처럼 대문자로 시작하지 않는다(고유명사·독일어 명사는 그 언어 규칙대로).
출력: JSON 한 개만, 다른 글 없이 {{"번호": "뜻", ...}}. {len(part)}개를 하나도 빠뜨리지 말 것.

{body}
"""
    r = subprocess.run([os.path.expanduser('~/.local/bin/claude'), '-p', '--model', MODEL, '--output-format', 'json'], input=p, cwd=work, capture_output=True, text=True,
                       env={**os.environ, 'CLAUDE_CONFIG_DIR': os.environ.get('CLAUDE_CONFIG_DIR') or os.path.expanduser('~/.claude-world')})
    d = json.loads(r.stdout)
    assert d.get('modelUsage') and all(MODEL in m for m in d['modelUsage']), d.get('modelUsage')
    t = d['result']
    return json.loads(t[t.index('{'):t.rindex('}') + 1])

for code in sys.argv[2:] or NAMES:
    f = out / f'{code}.json'
    got = json.loads(f.read_text(encoding='utf-8')) if f.exists() else {}
    for turn in range(3):
        need = [r for r in rows if r[0] not in got]
        if not need: break
        for i in range(0, len(need), 700):
            try: a = ask(code, need[i:i + 700])
            except Exception as e: print(code, '실패', repr(e)[:200], flush=True); continue
            ok = {r[0] for r in need[i:i + 700]}
            for k, v in a.items():
                if k in ok and isinstance(v, str) and v.strip() and not re.search('[가-힣ㄱ-ㅣ\u0e80-\u0eff]', v): got[k] = v.strip()
            f.write_text(json.dumps(dict(sorted(got.items(), key=lambda x: int(x[0]))), ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(code, len(got), '/', len(rows), flush=True)
    if len(got) < len(rows) and not got: sys.exit('멈춤')
