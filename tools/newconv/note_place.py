"""통째 표현 메모를 그 표현이 있는 턴에 단다 — to_app.py · tv_to_app.py 가 함께 쓴다(2026-12-26).
예전에는 못 찾으면 마지막 턴에 달아 26개가 엉뚱한 줄에 있었다. 이제 못 찾으면 멈춘다 → 아래 PLACE 에 턴 번호를 적는다."""
import re, sys

# (편, 표현) → 턴 번호. 꼴이 조금 다르거나(ຂໍແຕ່ງງານ ↔ ຂໍ…ແຕ່ງງານ) 짧은 말이 다른 낱말 속에 걸리는 것(ຢ່າ ↔ ຢ່າງ, ຫາ ↔ ອາຫານ)
PLACE = {
    ('l1_sh_11', 'ແຖມໃຫ້ແດ່'): 7, ('l1_sh_16', 'ຢ່າ…'): 8, ('l1_sh_17', '…ຫາ…'): 6, ('l2_sh_15', 'ນ້ຳບໍ່ໄຫຼ'): 2,
    ('l3_lf_14', 'ໜ້າຈໍແຕກ'): 1, ('l3_lv_13', 'ຂໍແຕ່ງງານ'): 1, ('l3_tr_07', 'ຂາໄປ / ຂາກັບ'): 12, ('l3_wk_01', 'ຈຸດແຂງ / ຈຸດອ່ອນ'): 8,
    ('l3_wk_07', '…ຫາ…'): 2, ('tv_05', 'ສອງໝື່ນ = ຊາວພັນ'): 13, ('tv_07', 'ອ້າຍ / ເອື້ອຍ / ນ້ອງ'): 6, ('tv_07', 'ປ້າແຖມໃຫ້ຫຼານ'): 12,
    ('tv_08', 'ເສື້ອ / ເສືອ'): 4, ('tv_08', 'ຢູ່ໄກບໍ? — ບໍ່ໄກ, ຢູ່ໃກ້ໆ'): 6, ('tv_09', 'ກິນແລ້ວ / ຈະກິນ'): 9,
    ('tv_09', 'ເຄີຍກິນບໍ? — ບໍ່ເຄີຍ'): 2, ('tv_10', 'ກິນເຂົ້າແລ້ວບໍ? — ຍັງ'): 3,
}


def _norm(s): return re.sub(r'[\s?!.,"“”]', '', s)


def find(eid, lo, turns):
    """표현 lo 의 메모를 달 턴. 「…」와 괄호 자리는 아무 말이나."""
    if (eid, lo) in PLACE: return next(t for t in turns if t['num'] == PLACE[eid, lo])
    parts = [p for p in (_norm(x) for x in re.sub(r'\([^)]*\)', '…', lo).split('…')) if p]
    pat = re.compile('.+'.join(map(re.escape, parts)))
    hit = next((t for t in turns if parts and pat.search(_norm(t['th']))), None)
    if hit is None: sys.exit(f'메모를 달 줄을 못 찾음 — {eid} 「{lo}」. 대사나 표현을 고치거나 tools/newconv/note_place.py 의 PLACE 에 턴 번호를 적을 것')
    return hit


def replace_notes(d):
    """이미 만든 편 파일의 메모를 맞는 턴으로 옮긴다. 옮긴 수를 돌려준다."""
    lines = [(t, l) for t in d['turns'] for l in t['note'].split('\n') if l]
    order = {lo: i for i, lo in enumerate(d['expressions'])}
    moved = 0
    for t in d['turns']: t['note'] = ''
    for t, l in sorted(lines, key=lambda x: order[x[1].rsplit(' = ', 1)[0]]):
        hit = find(d['id'], l.rsplit(' = ', 1)[0], d['turns'])
        hit['note'] += ('\n' if hit['note'] else '') + l
        moved += hit is not t
    return moved
