"""라오어(lo) 음성 설정 — 12-21 문법 세션. 본문 칸 이름은 태국어앱에서 물려받아 'th'. whisper 는 라오어를 못 읽어 Meta MMS 로 받아쓴다(표본 12-21 평균 0.89)."""
def voices(nat, extra):
    v = {'am': f'A young {nat} man in his twenties, clear and gentle voice', 'af': f'A young {nat} woman in her twenties, clear and soft voice',
         'man_y': f'A {nat} man around twenty, natural and clear voice', 'man_m': f'A {nat} man in his forties, steady and calm voice',
         'man_o': f'A {nat} man in his seventies, aged and gentle voice', 'woman_y': f'A {nat} woman around twenty, natural and clear voice',
         'woman_m': f'A {nat} woman in her forties, composed and kind voice', 'woman_o': f'A {nat} woman in her seventies, aged and warm voice'}
    v.update({k: d.format(nat=nat) for k, d in extra.items()})
    return {k: {'desc': d} for k, d in v.items()}


LC = 'lo'; TK = 'th'; WL = 'lo'; WHISPER = True; ASR = 'mms:lao'; PASS = 0.70; CHW = 0.55; END = '.'; REFLEN = (25, 80)
KEEP = r'[^\u0e80-\u0eff0-9]'
CAST = {'ສົມໃຈ': 'somjai', 'ແກ້ວ': 'keo',
        # 12-25 역할 이름표(파는 이·집주인·팀장…)에 지어 준 이름 — 이미 만든 음성과 같은 목소리
        **{n: 'woman_m' for n in ['ບົວວັນ', 'ຈັນສຸກ', 'ທອງໃບ', 'ບົວລີ', 'ສຸພາພອນ', 'ຄຳແພງ', 'ບົວຈັນ']},
        **{n: 'man_m' for n in ['ສົມສັກ', 'ບຸນສີ', 'ວິໄຊ', 'ສຸລິຍາ', 'ບຸນທັນ', 'ພອນໄຊ', 'ຄຳສິງ']}}
TITLES = [(r'^(ປ້າ|ແມ່ຄ້າ|ເຈົ້າຂອງເຮືອນ|ອາຈານ)', 'woman_m'), (r'^(ລຸງ|ຫົວໜ້າ|ນາຍເຮືອ|ທ່ານໝໍ|ຊ່າງ$)', 'man_m'), (r'^ຄຳຫຼ້າ$', 'man_o')]
GENDER = {**{n: 'm' for n in ['ຕຸ້ຍ', 'ແສງ', 'ຄຳ', 'ສົມພອນ', 'ບຸນມີ', 'ໄກ໌', 'ເຈົ້າໜ້າທີ່', 'ຕຳຫຼວດ', 'ລູກຄ້າ', 'ນັກສຶກສາຝຶກງານ', 'ອານຸສອນ', 'ຄຳແສນ', 'ສົມບູນ', 'ທອງສຸກ', 'ໄຊຍະ', 'ພູວົງ', 'ທະນົງ']},
          **{n: 'f' for n in ['ຈັນທາ', 'ວຽງ', 'ມາລີ', 'ນ້ອຍ', 'ພອນ', 'ຈັນ', 'ແອນ', 'ວັນນາ', 'ໝໍຢາ', 'ທິບ', 'ພະນັກງານ', 'ນິດ', 'ໝໍແຂ້ວ', 'ຊ່າງຕັດຜົມ', 'ຄູຝຶກ', 'ນັກສຶກສາ', 'ດາວ', 'ວິໄລ', 'ລັດດາ', 'ມະນີວັນ', 'ຈິນດາ', 'ພິມພາ', 'ນາລີ', 'ອຳພອນ', 'ໄພວັນ', 'ສີວັນ', 'ດາລາ', 'ວາດສະໜາ', 'ລັດສະໝີ', 'ຕຸກຕາ', 'ເພັດສະໝອນ', 'ປານີ', 'ນົກ']}}
VOICES = voices('Lao', {'somjai': 'A Lao man in his mid twenties, relaxed, friendly and slightly deep voice', 'keo': 'A Lao woman in her early twenties, bright, sweet and lively voice'})
FILL = {'{name}': {'m': {'text': 'ອາເລັກ', 'rd': '알렉스', 'ko': '알렉스'}, 'f': {'text': 'ສະເຕລລາ', 'rd': '스텔라', 'ko': '스텔라'}},
        '{country}': {'text': 'ການາດາ', 'rd': '까나다', 'ko': '캐나다'}, '{city}': {'text': 'ໂຕລອນໂຕ', 'rd': '또론또', 'ko': '토론토'}, '{lang}': {'text': 'ພາສາອັງກິດ', 'rd': '파싸 앙낏', 'ko': '영어'}}
NORM = {'ໜ': 'ຫນ', 'ໝ': 'ຫມ', 'ຳ': 'ໍາ'}   # MMS 받아쓰기는 합친 글자를 풀어 쓴다
