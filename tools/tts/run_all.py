#!/usr/bin/env python3
"""전편 회화 음성 생성 진행기(M6 에서 길게 돈다). 묶음마다: 작업 파일 → PC 생성 → 받아 오기 → 받아쓰기 검사·재생성(두 번까지) → mp4·R2·D1.
  <venv>/bin/python tools/tts/run_all.py <작업폴더> [묶음 크기=12] [--refs]     끝난 편은 <작업폴더>/done.txt 에 적히고 다시 돌리면 건너뛴다. 참고 음성(PC 에 없는 것만)은 늘 먼저 만든다(--refs 는 다른 앱과 맞춘 표시).
TTS_ENGINE=vox = 문장도 2060 VoxCPM2(vox_jobs.json, language 칸 없음), TTS_POST=<1|2|3> = pack 음질 후처리 단계, TTS_EPS=<파일> = 그 파일의 편만 그 순서로(12-13 hi 85149f4·tr 8e8bb89·pt 503f922·04db1a7 이식).
PC 쪽은 작업 스케줄러 'TTS job 2060'(run_job.sh)이 돈다 — 참고 음성 2060, 문장 3090(vox 면 2060). 중간에 멈춰도 있는 파일은 건너뛰고 이어서 한다. 멈춤 = <작업폴더>/PAUSE(묶음 경계)."""
import glob, json, os, queue, subprocess, sys, threading, time
import ttslib as L
import cfg as C
PC = 'Administrator@100.127.143.37'; HERE = os.path.dirname(os.path.abspath(__file__))
_a = [x for x in sys.argv[1:] if not x.startswith('--')]; work = _a[0]; N = int(_a[1]) if len(_a) > 1 else 12
ENGINE = os.environ.get('TTS_ENGINE', 'moss')
os.makedirs(f'{work}/job', exist_ok=True); os.makedirs(f'{work}/wav', exist_ok=True)
GPU = threading.Lock()   # 2060 은 한 번에 한 작업 — 묶음 생성과 재생성이 번갈아 쓴다
log = lambda *a: print(time.strftime('%H:%M:%S'), *a, flush=True)


def sh(*a, check=True, **k):
    # PC PowerShell 오류문은 한국어 코드페이지(cp949)라 utf-8 로 못 읽으면 실행이 죽는다(pt 11-23, tr 과 같게) — 못 읽는 글자는 바꿔 넣는다
    # PC 연결이 끊기면(ssh·scp 255) 2분마다 최대 60번 다시 한다 — 12-22 km·lo 가 연결 한 번 끊긴 것으로 멈췄다. 보내는 명령은 두 번 해도 되는 것뿐이다
    for n in range(60):
        r = subprocess.run(a, capture_output=True, text=True, encoding='utf-8', errors='replace', **k)
        if r.returncode != 255 or a[0] not in ('ssh', 'scp'):
            break
        log('PC 연결 끊김, 다시', n + 1, a[0]); time.sleep(120)
    if check:
        r.check_returncode()
    return r


def pc_run(kind='moss'):
    """작업 스케줄러를 돌리고 JOB_END 까지 기다린다."""
    while 'Ready' not in sh('ssh', PC, "(Get-ScheduledTask -TaskName 'TTS job 2060').State", check=False).stdout:
        time.sleep(30)                     # 앞선 작업(참고 음성 등)이 끝날 때까지
    if ENGINE == 'vox' and kind == 'moss':   # 같은 목록(out·text·reference)을 VoxCPM2 가 읽는다
        os.replace(f'{work}/job/moss_jobs.json', f'{work}/job/vox_jobs.json'); kind = 'vox'
    other = 'vox' if kind == 'moss' else 'moss'
    J = 'D:\\tts_test\\job\\'
    # 작업 파일 이름은 여러 앱 공용(uk 11-22) — 다른 앱이 미리 올려 둔 파일이면 지우지 않고 잠시 옮겼다가 끝나면 되돌린다(tr·pt run_all 과 같게)
    held = False
    o = sh('ssh', PC, f"if (Test-Path {J}{other}_jobs.json) {{ if (Select-String -Path {J}{other}_jobs.json -Pattern 'ref_{C.LC}/' -SimpleMatch -Quiet) {{ 'MINE' }} else {{ 'OTHER' }} }} else {{ 'NONE' }}", check=False).stdout
    if 'OTHER' in o:
        sh('ssh', PC, f"Move-Item -Force {J}{other}_jobs.json {J}{other}_jobs.json.held_by_{C.LC}"); held = True
        log('다른 앱의', f'{other}_jobs.json', '잠시 옮김')
    elif 'MINE' in o:
        sh('ssh', PC, f"Remove-Item {J}{other}_jobs.json -ErrorAction SilentlyContinue")
    sh('scp', '-q', f'{work}/job/{kind}_jobs.json', f'{PC}:D:/tts_test/job/')
    sh('ssh', PC, "Start-ScheduledTask -TaskName 'TTS job 2060'")
    time.sleep(20)
    try:
        while True:
            r = sh('ssh', PC, "(Get-ScheduledTask -TaskName 'TTS job 2060').State", check=False).stdout
            if 'Ready' in r:
                break
            time.sleep(30)
    finally:
        sh('ssh', PC, f"Remove-Item {J}{kind}_jobs.json -ErrorAction SilentlyContinue", check=False)   # 끝난 이 언어 작업 파일은 남기지 않는다
        if held:
            sh('ssh', PC, f"Move-Item -Force {J}{other}_jobs.json.held_by_{C.LC} {J}{other}_jobs.json", check=False); log('되돌림', f'{other}_jobs.json')


def fetch(path):
    os.makedirs(os.path.dirname(f'{work}/wav/{path}'), exist_ok=True)
    # 받다가 끊기면 다시 받는다(12-23 lo: 끊긴 채 넘어가 빠진 조각이 「나쁨」으로 잡히고 편이 실패했다). 폴더가 PC 에 없으면(재생성 없음) 그냥 넘어간다
    for n in range(20):
        r = sh('scp', '-q', '-r', f'{PC}:D:/tts_test/job/out/{C.LC}/{path}', os.path.dirname(f'{work}/wav/{path}') + '/', check=False)
        if r.returncode == 0 or 'No such file' in r.stderr or 'not found' in r.stderr.lower():
            return
        log('받기 실패, 다시', path, n + 1, r.stderr.strip()[-120:]); time.sleep(30)


done = set(open(f'{work}/done.txt').read().split()) if os.path.exists(f'{work}/done.txt') else set()
ids = [e for e in L.planned() if e not in done]   # 편 고르기는 TTS_EPS
if os.environ.get('TTS_EPS'):    # 편 목록 파일(공백·줄바꿈 구분)의 편만, 그 순서대로
    _keep = open(os.environ['TTS_EPS']).read().split(); _s = set(ids); ids = [e for e in dict.fromkeys(_keep) if e in _s]
log('남은 편', len(ids))
if ids:   # 참고 음성(2060) 먼저 — 없으면 문장 생성이 첫 조각에서 멈춘다(11-24 65편 전부 실패). 이미 있는 파일은 PC 가 건너뜀
    for n in ('vox_jobs.json', 'moss_jobs.json'):
        if os.path.exists(f'{work}/job/{n}'):
            os.remove(f'{work}/job/{n}')
    log(sh(sys.executable, f'{HERE}/make_jobs.py', f'{work}/job', '--refs', *ids).stdout.strip())
    pc_run('vox')
    if os.path.exists(f'{work}/job/vox_jobs.json'):
        os.remove(f'{work}/job/vox_jobs.json')
    log('참고 음성 끝')


def finish(eps):
    """받기 → 받아쓰기 검사·재생성 → 묶어 올리기. 다음 묶음을 만드는 동안 옆에서 돈다(12-25: 전에는 이 시간 내내 2060 이 쉬었다)."""
    for ep in eps:
        fetch(ep)
    for rnd in range(3):
        # whisper 가 한 파일에서 멈추는 일이 있어(일본어 7시간) 편별 하위 프로세스 + 600초 제한. 넘기면 그 편 재생성본은 버리고 넘어간다.
        for ep in eps:
            try:
                r = subprocess.run([sys.executable, f'{HERE}/qa.py', f'{work}/wav', ep, '--jobs', f'{work}/job/qa_{ep}.json'], capture_output=True, text=True, timeout=600)
                log(r.stdout.strip() or r.stderr.strip()[-200:])
            except subprocess.TimeoutExpired:
                log('TIMEOUT', ep)
                for f in glob.glob(f'{work}/wav/retake/{ep}/*.wav'):
                    os.remove(f)
        jobs = []
        for ep in eps:
            p = f'{work}/job/qa_{ep}.json'
            if os.path.exists(p):
                jobs += json.load(open(p)); os.remove(p)
        if not jobs:
            break
        with GPU:
            json.dump(jobs, open(f'{work}/job/moss_jobs.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
            pc_run()
        for ep in eps:
            fetch(f'retake/{ep}')
    for ep in eps:   # 마지막 회차에 받아 온 재생성본도 검사·반영하고 묶는다(fr a39cf4b — 11-24 tr 127조각의 t3 이 빠졌다)
        try:
            r = subprocess.run([sys.executable, f'{HERE}/qa.py', f'{work}/wav', ep], capture_output=True, text=True, timeout=600)
            log('마지막', r.stdout.strip() or r.stderr.strip()[-200:])
        except subprocess.TimeoutExpired:
            log('TIMEOUT(마지막)', ep)
    for ep in eps:
        r = sh(sys.executable, f'{HERE}/pack.py', f'{work}/wav', ep, '--upload', check=False)
        if r.returncode:
            log('실패', ep, (r.stderr or r.stdout)[-300:]); continue
        log(r.stdout.strip()); open(f'{work}/done.txt', 'a').write(ep + '\n')


todo = queue.Queue(maxsize=1)   # 받을 묶음이 둘 넘게 밀리면 생성이 기다린다(PC·M6 디스크에 쌓이지 않게)
bad = []


def worker():
    while (eps := todo.get()) is not None:
        try:
            finish(eps)
        except Exception as e:   # 한 묶음이 죽어도 다음 묶음은 이어 간다. done.txt 에 없으니 다시 돌리면 이 편부터 한다
            bad.append(eps); log('묶음 실패', eps, repr(e)[-300:])


w = threading.Thread(target=worker); w.start()
paused = False
try:
    for i in range(0, len(ids), N):
        if os.path.exists(f'{work}/PAUSE'):      # 묶음 경계에서 멈춤(파일을 지우고 다시 실행하면 done.txt 로 이어간다) — pt 와 같게. 이미 만든 묶음은 끝까지 마친다
            log('PAUSE 로 멈춤 — 남은 편', len(ids) - i); paused = True; break
        eps = ids[i:i + N]
        with GPU:
            sh(sys.executable, f'{HERE}/make_jobs.py', f'{work}/job', *eps); pc_run()
        todo.put(eps)
finally:
    todo.put(None); w.join()
if bad:
    log('실패한 묶음', len(bad)); sys.exit(1)
if not paused:
    log('끝')
