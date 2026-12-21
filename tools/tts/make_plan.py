#!/usr/bin/python3
"""회화 파일 → 감정 계획 data/tts/plan/<편id>.json (12-21 문법 세션, VoxCPM2 첫 음성).
  python3 tools/tts/make_plan.py <편id>... [--force]   (있으면 건너뜀, --force 면 덮어씀)
- 감정: 턴의 `emotion` 을 voices.json 의 감정 16종으로 옮긴다(EMO). 없으면 문장부호로 어림(! → excited/cheerful, ? → surprised/neutral, … → shy, 그 밖 neutral).
- 조각: 한 턴 = 한 조각(감정 하나). 읽기 = 괄호 지문·그림 글자·따옴표를 빼고 말줄임은 쉼표, 끝에 부호가 없으면 cfg.END 를 붙인다.
- 배역: cfg.CAST(이름 → 목소리) → cfg.TITLES(이름 앞뒤 호칭 정규식) → 편의 speaker_gender/genders 또는 cfg.GENDER → 같은 성별 단역(man_y·man_m / woman_y·woman_m)을 편 안에서 돌려 씀.
  성별을 모르는 이름은 알리고 man_m 으로 둔다."""
import json, os, re, sys
import ttslib as L
import cfg as C
EMO = {'happy': 'cheerful', 'proud': 'cheerful', 'pleased': 'cheerful', 'confident': 'cheerful', 'hopeful': 'gentle', 'shocked': 'surprised', 'confused': 'surprised',
       'curious': 'neutral', 'focused': 'neutral', 'calm': 'gentle', 'warm': 'gentle', 'moved': 'gentle', 'touched': 'gentle', 'relieved': 'gentle', 'laughing': 'amused',
       'playful': 'teasing', 'pouting': 'annoyed', 'bored': 'annoyed', 'angry': 'shout', 'panicked': 'flustered', 'embarrassed': 'flustered', 'nervous': 'worried',
       'apologetic': 'worried', 'tired': 'sad', 'sick': 'sad', 'lonely': 'sad', 'serious': 'stiff', 'firm': 'neutral'}
EMOJI = re.compile(r'[\U0001F300-\U0001FAFF☀-➿]')


def reading(s):
    s = re.sub(r'\([^)]*\)|（[^）]*）', '', s)
    s = EMOJI.sub('', s)
    s = re.sub(r'["“”«»]', '', s)
    s = re.sub(r'\s*(…|\.\.\.)+\s*', ', ', s).strip(' ,')
    s = ' '.join(s.split())
    if s and s[-1] not in '?!.។៕':
        s += C.END
    return s


def guess(sp, text):
    x = text.rstrip()
    if x.endswith('!'): return 'cheerful' if sp == 'A' else 'excited'
    if x.endswith('?'): return 'neutral'
    if '…' in x or '...' in x: return 'shy'
    return 'neutral'


def emotion(t):
    e = (t.get('emotion') or '').strip()
    if not e:
        return guess(t['speaker'], t[C.TK])
    e = EMO.get(e, e)
    return e if e in L.V['emotions'] else 'neutral'


def cast(d):
    out, used = {}, {'m': 0, 'f': 0}
    G = d.get('speaker_gender') or d.get('genders') or {}
    for k, name in d['speakers'].items():
        if k == 'A':
            continue
        v = (d.get('cast') or {}).get(k) or C.CAST.get(name)
        if not v:
            for rx, vv in C.TITLES:
                if re.search(rx, name):
                    v = vv; break
        if not v:
            g = (G.get(k) or C.GENDER.get(name) or '')[:1].lower()
            if g not in ('m', 'f'):
                print('  성별 모름', d['id'], k, name, '→ man_m'); g = 'm'
            v = (['man_y', 'man_m'] if g == 'm' else ['woman_y', 'woman_m'])[used[g] % 2]; used[g] += 1
        out[k] = v
    return out


def main():
    force = '--force' in sys.argv; ids = [x for x in sys.argv[1:] if x != '--force']
    for ep in ids:
        out = f'{L.R}/data/tts/plan/{ep}.json'
        if os.path.exists(out) and not force:
            print('있음', ep); continue
        d = json.load(open(L.EP[ep], encoding='utf-8'))
        T = {}
        for t in d['turns']:
            if not (t.get(C.TK) or '').strip():
                continue
            T[str(t['num'])] = {'segs': [[emotion(t), t[C.TK], reading(t[C.TK])]]}
        os.makedirs(os.path.dirname(out), exist_ok=True)
        json.dump({'ep': ep, 'cast': cast(d), 'turns': T}, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        print('OK', ep, len(T), '턴')


if __name__ == '__main__':
    main()
