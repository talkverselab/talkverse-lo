#!/usr/bin/env python3
"""문화 점검(사용자 12-25) — 회화 160편·낱말 뜻·글자 예시말을 Opus 5.6 에 여섯 묶음으로 보여 문제될 문장을 찾는다. 고치지 않고 목록만.
  python3 tools/culture_review.py <빈 작업 폴더>  → <폴더>/r_<묶음>.json"""
import glob, json, os, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parents[1]; W = pathlib.Path(sys.argv[1]); W.mkdir(parents=True, exist_ok=True)
eps = [json.loads(open(p, encoding='utf-8').read()) for p in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R[1-4]/*/*.json')))]
eps.sort(key=lambda d: (not d['id'].startswith('tv_'), d['id']))
def show(d):
    who = ' · '.join(f'{k}={v}' for k, v in {'A': '학습자(이름은 쓰는 사람 것, 성별·나라 모름)', **d['speakersKo']}.items())
    return f"### {d['id']} {d['title']}\n장면: {d['scene']}\n{who}\n" + '\n'.join(f"{t['num']} {t['speaker']}: {t['th']} / {t['ko']}" + (f"  [메모 {t['note']}]" if t['note'] else '') for t in d['turns'])
P = {'tv_l1': [d for d in eps if d['id'][:2] in ('tv', 'l1')], 'l2': [d for d in eps if d['id'][:2] == 'l2'], 'l3a': [d for d in eps if d['id'][:5] in ('l3_fr', 'l3_lv', 'l3_wk')], 'l3b': [d for d in eps if d['id'][:5] in ('l3_lf', 'l3_tr')]}
assert sum(map(len, P.values())) == len(eps) == 160
body = {k: '\n\n'.join(map(show, v)) for k, v in P.items()}
words = [l.split('\t') for l in (ROOT / 'data/cliff/lo_top1500_ko.tsv').read_text(encoding='utf-8').split('\n') if l]
body['words'] = '낱말 뜻(순위 라오어 뜻):\n' + '\n'.join(f'{r[0]} {r[1]} {r[3]}' for r in words if r[4] != '조각') + '\n\n글자 화면 자료:\n' + re.sub(r'\s+', ' ', (ROOT / 'assets/data/alphabet/lo_alphabet.json').read_text(encoding='utf-8'))
body['ui'] = '앱 화면 문구(한국어 원문. 태국어앱에서 갈라온 앱이라 태국 이야기가 남은 것도 찾는다. where 에는 문구 앞부분을 적는다):\n' + '\n'.join(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
HEAD = """너는 라오스에서 나고 자라 비엔티안에 사는 문화 감수자이면서, 여러 나라에 앱을 내는 회사의 현지화 검수 책임자다. 도구를 쓰지 말고 글만 답한다.
라오어 학습 앱(12세 이용가)의 자료를 읽고 문화적으로 문제가 될 수 있는 문장을 찾는다. 두 눈으로 본다: ① 라오스 사람(소수 민족 포함) ② 이 앱을 쓰는 사람(동남아 11개국·일본·대만·한국·인도·중앙아시아·유럽·미주).
볼 것: 종교·승려·절 예절, 금기 음식·술, 왕실·정치·영토·전쟁·역사(태국과의 관계, 불발탄, 옛 왕실 포함), 민족·지역·피부색 고정관념, 성별 역할·성희롱으로 읽힐 말·나이 차 연애, 장애·외모·체중 놀림, 죽음·장례·불길한 숫자·색·선물, 손짓·발·머리 만지기, 호칭·반말 무례, 실존 인물·상표, 위법(비자·교통·흥정·뇌물).
지나치게 잡지 않는다: 그 나라에서 흔히 하는 평범한 말은 적지 않는다. 라오스 사실과 어긋난 것은 문화적으로 곤란해질 때만 적는다. 짐작이면 짐작이라고 쓴다.
등급: 상 = 꼭 바꿔야 함 / 중 = 바꾸는 편이 나음 / 하 = 참고.
출력: JSON 배열 한 개만, 다른 글 없이: [{"grade":"상|중|하","where":"편 id 와 줄 번호(낱말은 순위)","quote":"라오어 / 한국어","problem":"무엇이 문제인지 한두 문장","who":"어느 나라·어떤 사람에게","fix":"고칠 안(라오어와 한국어)"}]. 없으면 [].

"""
for k, b in body.items():
    f = W / f'r_{k}.json'
    if f.exists(): continue
    r = subprocess.run([os.path.expanduser('~/.local/bin/claude'), '-p', '--model', 'claude-opus-5-6', '--output-format', 'json'], input=HEAD + b, cwd=W, capture_output=True, text=True,
                       env={**os.environ, 'CLAUDE_CONFIG_DIR': os.environ.get('CLAUDE_CONFIG_DIR') or os.path.expanduser('~/.claude-world')})
    try:
        d = json.loads(r.stdout); assert d.get('modelUsage') and all('opus-5-6' in m for m in d['modelUsage']), d.get('modelUsage')
        t = d['result']; j = json.loads(t[t.index('['):t.rindex(']') + 1]); f.write_text(json.dumps(j, ensure_ascii=False, indent=1), encoding='utf-8'); print(k, len(j), '건', flush=True)
    except Exception as e: print(k, '실패', repr(e)[:200], r.stdout[-200:], flush=True)
