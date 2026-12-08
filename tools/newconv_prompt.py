#!/usr/bin/env python3
"""회화 밑글(data/newconv/draft/l*.txt) → Gemini 검수 프롬프트(data/newconv/gemini/prompts/<단계>_<첫편>-<끝편>.md).
  python3 tools/newconv_prompt.py data/newconv/draft/l1.txt 1 5     # 1~5번째 편을 한 프롬프트로
"""
import sys
from pathlib import Path

HEAD = """당신은 비엔티안에서 나고 자란 라오어 원어민 편집자입니다. 한국인이 소리 내어 따라 말하며(섀도잉) 익힐 라오어 회화를 검수해 주세요.
A 는 라오어를 배우는 외국인({name} 은 이름 자리), B 는 라오 사람입니다. 표기는 지금 라오스에서 쓰는 표준 철자입니다.
보는 것: ① 문법·철자 오류(성조 부호·모음 기호 포함) ② 비엔티안 사람이 실제로 이렇게 말하는지(어색한 말, 교과서 같은 말, 태국어식 표현) ③ 말씨(ເຈົ້າ·ຂ້ອຍ, 끝말 ເດີ້·ເນາະ·ແດ່)가 장면과 두 사람 사이에 맞는지 ④ 한국어 뜻이 맞는지 ⑤ [표현] 풀이가 맞는지.
표나 코드 블록 없이 보통 글로 답해 주세요. 고칠 것이 없는 줄은 적지 말고, 고칠 줄만 한 줄에 하나씩 이렇게:
- <편 id> 줄 <번호 또는 표현>: <고친 라오어> → 뜻: <고친 한국어(바뀔 때만)> → 이유: <한국어 한 줄>
편 전체가 괜찮으면 「- <편 id>: 고칠 것 없음」. 마지막 줄에 「검수 끝」.
"""


def episodes(path):
    eps = []
    for l in Path(path).read_text(encoding='utf-8').splitlines():
        if not l or l.startswith('#'):
            continue
        p = l.split('|')
        if l.startswith('@'):
            eps.append({'id': p[0][1:], 'b': p[1], 'title': p[2], 'scene': p[3], 'turns': [], 'chunks': []})
        elif p[0] == '+':
            eps[-1]['chunks'].append(p[1:])
        else:
            eps[-1]['turns'].append(p)
    return eps


def main(src, a, b):
    eps = episodes(src)[a - 1:b]
    out = [HEAD]
    for e in eps:
        out.append(f"### {e['id']} — {e['title']} ({e['scene']} B 의 이름: {e['b']})")
        for i, (sp, lo, ko) in enumerate(e['turns'], 1):
            out.append(f'{i}. {sp}: {lo}  — {ko}')
        for c in e['chunks']:
            out.append(f'   [표현] {c[0]} — {c[1]} ({c[2]})')
        out.append('')
    lv = Path(src).stem
    dst = Path(src).parents[1] / 'gemini' / 'prompts' / f'{lv}_{a:02d}-{b:02d}.md'
    dst.write_text('\n'.join(out), encoding='utf-8')
    print(dst)


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
