"""Meta MMS(mms-1b-all) 받아쓰기 — qa.py 가 부른다(12-21 문법 세션, whisper 가 못 읽는 lo·km). python mms_asr.py <iso3> <출력.json> <wav...>"""
import json, subprocess, sys
import numpy as np, torch
from transformers import Wav2Vec2ForCTC, AutoProcessor
iso, out, files = sys.argv[1], sys.argv[2], sys.argv[3:]
M = 'facebook/mms-1b-all'
proc = AutoProcessor.from_pretrained(M, target_lang=iso); model = Wav2Vec2ForCTC.from_pretrained(M, target_lang=iso, ignore_mismatched_sizes=True)
proc.tokenizer.set_target_lang(iso); model.load_adapter(iso); model.eval()
R = {}
for f in files:
    b = subprocess.run(['ffmpeg', '-v', 'quiet', '-i', f, '-ac', '1', '-ar', '16000', '-f', 's16le', '-'], capture_output=True).stdout
    a = np.frombuffer(b, np.int16).astype(np.float32) / 32768
    if len(a) < 1600:
        R[f] = ''; continue
    with torch.no_grad():
        R[f] = proc.decode(torch.argmax(model(**proc(a, sampling_rate=16000, return_tensors='pt')).logits, -1)[0])
json.dump(R, open(out, 'w'), ensure_ascii=False)
