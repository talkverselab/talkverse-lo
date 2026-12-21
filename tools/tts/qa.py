#!/usr/bin/env python3
"""생성된 문장 조각을 받아쓰기로 검사하고, 나쁜 조각의 재생성 작업을 만든다(mlx-whisper 필요, 12-21 문법 세션 — 폴란드어앱 qa.py 구조).
  python qa.py <wav폴더> <편id>... [--jobs <작업.json>]   결과는 <wav폴더>/qa.json 에 쌓인다(조각 → sim·dur·tries·ok)
cfg.KEEP 글자만 남겨 견준다(띄어쓰기·문장부호 무시). 나쁨 = 비슷함 cfg.PASS 미만 또는 길이가 글자 수에 견줘 지나치게 길거나 짧음, 거의 무음.
cfg.ASR = 'mms:<iso3>' 인 언어(whisper 가 못 읽는 lo·km)는 Meta MMS(~/.venvs/mms, mms_asr.py)로 받아쓴다. cfg.WHISPER = False 면 길이·무음·소리 크기만 본다.
받아쓰기의 숫자는 numread.py 가 있으면 읽기 후보로 바꿔 가장 가까운 것으로 견준다(id cefa0c9 와 같은 방식).
재생성본은 PC 의 out/<언어>/retake/<편>/<조각>.t<N>.wav — 받아 온 뒤 다시 돌리면 가장 잘 나온 판을 본 파일로 고른다. 세 번 해도 나쁘면 가장 나은 판을 쓰고 qa.json 에 ok=false 로 남긴다."""
import difflib, glob, json, os, re, shutil, subprocess, sys
import mlx_whisper
import ttslib as L
import cfg as C
try:
    import numread
except ImportError:
    numread = None
M = 'mlx-community/whisper-large-v3-turbo'
def norm(s):
    for a, b in getattr(C, 'NORM', {}).items():
        s = s.replace(a, b)
    return re.sub(C.KEEP, '', s.lower())


ASR = getattr(C, 'ASR', 'whisper'); HYP = {}
MMS_PY = os.path.expanduser('~/.venvs/mms/bin/python')


def mms_batch(files):
    """MMS 받아쓰기를 한 번에(모델 읽기 9초) — 결과는 HYP 에."""
    files = [f for f in files if f not in HYP and os.path.exists(f)]
    if not files:
        return
    import tempfile
    o = tempfile.mktemp(suffix='.json')
    subprocess.run([MMS_PY, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mms_asr.py'), ASR.split(':')[1], o, *files], capture_output=True)
    if os.path.exists(o):
        HYP.update(json.load(open(o))); os.remove(o)


def dur(f):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)


def peak(f):
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'volumedetect', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'max_volume: (-?[\d.]+) dB', o)
    return float(m.group(1)) if m else -99.0


def score(f, text):
    w = norm(text); d = dur(f); n = len(w) * C.CHW   # CHW = 글자 하나의 무게(음절 문자는 1보다 큼)
    if d <= 0 or peak(f) < -30:            # 거의 무음으로 나온 조각(생성 실패)
        return 0.0, d
    if d > 2.0 + 0.17 * n or d < 0.025 * n:
        return 0.0, d
    if not C.WHISPER or len(w) <= 3:      # 받아쓰기를 믿을 수 없는 언어·아주 짧은 말 — 길이만 본다
        return (1.0 if d <= 2.0 + 0.12 * n else 0.0), d
    if ASR.startswith('mms'):
        mms_batch([f]); raw = HYP.get(f, '')
    else:
        raw = mlx_whisper.transcribe(f, path_or_hf_repo=M, language=C.WL, condition_on_previous_text=False)['text']
    vs = numread.variants(raw) if numread else [raw]
    return max(difflib.SequenceMatcher(None, w, norm(g)).ratio() for g in vs), d


def main():
    a = sys.argv[1:]; jobs_out = None
    if '--jobs' in a:
        i = a.index('--jobs'); jobs_out = a[i + 1]; a = a[:i] + a[i + 2:]
    wav, eps = a[0], a[1:]
    qf = f'{wav}/qa.json'; Q = json.load(open(qf, encoding='utf-8')) if os.path.exists(qf) else {}
    jobs = []; bad = 0
    if ASR.startswith('mms'):   # 이 편들의 본 조각·재생성본을 한 번에 받아쓴다
        mms_batch([f'{wav}/{ep}/{n}' for ep in eps for n, *_ in L.seg_files(ep)] + [c for ep in eps for c in glob.glob(f'{wav}/retake/{ep}/*.wav')])
    for ep in eps:
        for name, voice, emo, text in L.seg_files(ep):
            k = f'{ep}/{name}'; f = f'{wav}/{k}'; q = Q.setdefault(k, {'tries': 0})
            if not os.path.exists(f):
                q.update(sim=0.0, ok=False); bad += 1; continue
            if 'sim' not in q:
                q['sim'], q['dur'] = score(f, text)
            for c in sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav')):          # 받아 온 재생성본 중 더 나은 것을 본 파일로
                s, d = score(c, text)
                if s > q['sim']:
                    shutil.copy(c, f); q['sim'], q['dur'] = s, d
                os.remove(c)
            q['ok'] = q['sim'] >= C.PASS
            if not q['ok']:
                bad += 1
                if q['tries'] < 3:
                    q['tries'] += 1
                    jobs.append({'out': f"{C.LC}/retake/{k[:-4]}.t{q['tries']}.wav", 'text': text, **L.lang(), 'reference': f'out/ref_{C.LC}/{voice}_{emo}.wav', 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    if jobs_out:
        json.dump(jobs, open(jobs_out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'QA 편 {len(eps)} 나쁨 {bad} 재생성 {len(jobs)}')


if __name__ == '__main__':
    main()
