#!/usr/bin/env python3
"""라오 문자 자료 → assets/data/alphabet/lo_alphabet.json (문자 화면이 읽는 꼴: consonants·vowels).

  python3 tools/alphabet/build_lo.py

자음 27자(기본 자음) — 글자 · 이름(글자 + 본보기 낱말) · 이름의 한글 소리 · 낱말 뜻 · 첫소리 · 받침 소리 · 분류(mid 8 · high 6 · low 13).
모음은 짧은 소리/긴 소리 짝과 겹모음·특수 모음. 「–」 자리에 자음이 들어간다.
"""
import json, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
C = '''ກ|ກ ໄກ່|꺼 까이|닭|ㄲ (k)|ㄱ (k)|mid|꺼
ຂ|ຂ ໄຂ່|커 카이|달걀|ㅋ (kʰ)|-|high|커
ຄ|ຄ ຄວາຍ|커 쿠아이|물소|ㅋ (kʰ)|-|low|커
ງ|ງ ງົວ|응어 응우아|소|응 (ŋ)|ㅇ (ŋ)|low|응어
ຈ|ຈ ຈອກ|쩌 쩍|컵|ㅉ (tɕ)|-|mid|쩌
ສ|ສ ເສືອ|써 쓰아|호랑이|ㅆ (s)|-|high|써
ຊ|ຊ ຊ້າງ|써 쌍|코끼리|ㅆ (s)|-|low|써
ຍ|ຍ ຍຸງ|녀 늉|모기|ㄴ+y (ɲ)|이 (j)|low|녀
ດ|ດ ເດັກ|더 덱|아이|ㄷ (d)|ㅅ받침 (t)|mid|더
ຕ|ຕ ຕາ|떠 따|눈(얼굴)|ㄸ (t)|-|mid|떠
ຖ|ຖ ຖົງ|터 통|자루(주머니)|ㅌ (tʰ)|-|high|터
ທ|ທ ທຸງ|터 퉁|깃발|ㅌ (tʰ)|-|low|터
ນ|ນ ນົກ|너 녹|새(동물)|ㄴ (n)|ㄴ (n)|low|너
ບ|ບ ແບ້|버 배|염소|ㅂ (b)|ㅂ (p)|mid|버
ປ|ປ ປາ|뻐 빠|물고기|ㅃ (p)|-|mid|뻐
ຜ|ຜ ເຜິ້ງ|퍼 픙|꿀벌|ㅍ (pʰ)|-|high|퍼
ຝ|ຝ ຝົນ|f 퍼 폰|비(날씨)|f (f)|-|high|퍼(f)
ພ|ພ ພູ|퍼 푸|산|ㅍ (pʰ)|-|low|퍼
ຟ|ຟ ໄຟ|f 퍼 파이|불|f (f)|-|low|퍼(f)
ມ|ມ ແມວ|머 매우|고양이|ㅁ (m)|ㅁ (m)|low|머
ຢ|ຢ ຢາ|여 야|약|y (j)|-|mid|여
ຣ|ຣ ຣົຖ|러 롯|자동차|ㄹ (r/l)|-|low|러
ລ|ລ ລີງ|러 링|원숭이|ㄹ (l)|-|low|러
ວ|ວ ວີ|워 위|부채(바람)|w (w)|우 (w)|low|워
ຫ|ຫ ຫ່ານ|허 한|거위|ㅎ (h)|-|high|허
ອ|ອ ໂອ|어 오|그릇|소리 없음 (ʔ)|-|mid|어
ຮ|ຮ ເຮືອນ|허 흐안|집|ㅎ (h)|-|low|허'''
V = '''–ະ|아|short|ຈະ|~할 것이다
–າ|아–|long|ຕາ|눈(얼굴)
–ິ|이|short|ຕິ|꾸짖다
–ີ|이–|long|ດີ|좋다
–ຶ|으|short|ຶກ|(깊다 — ເລິກ 의 옛 표기)
–ື|으–|long|ມື|손
–ຸ|우|short|ຍຸງ|모기
–ູ|우–|long|ຫູ|귀
ເ–ະ|에|short|ເຕະ|발로 차다
ເ–|에–|long|ເວລາ|시간
ແ–ະ|애|short|ແກະ|양(동물)
ແ–|애–|long|ແມ່|어머니
ໂ–ະ|오|short|ໂຕະ|책상
ໂ–|오–|long|ໂມງ|시(시각)
ເ–າະ|어|short|ເກາະ|섬
–ໍ|어–|long|ພໍ່|아버지
ເ–ິ|으어(짧게)|short|ເງິນ|돈
ເ–ີ|으어–|long|ເປີດ|열다
ເ–ຍ|이아|long|ເມຍ|아내
ເ–ືອ|으아|long|ເຮືອ|배(탈것)
–ົວ|우아|long|ງົວ|소
ໄ–|아이|short|ໄປ|가다
ໃ–|아이|short|ໃຈ|마음
ເ–ົາ|아오|short|ເຂົາ|그들
–ຳ|암|short|ນ້ຳ|물'''
cons = []
for l in C.split('\n'):
    ch, name, rom, mean, ini, fin, cls, ko = l.split('|')
    cons.append({'char': ch, 'acrophonic': name, 'roman': rom, 'meaning': mean, 'initial': ini, 'final': fin, 'cls': cls, 'ko': ko, 'audio': ''})
vows = []
for l in V.split('\n'):
    form, ko, length, ex, exko = l.split('|')
    if form == '–ຶ': ex, exko = 'ຶ', ''   # 아래에서 바꿈
    vows.append({'form': form, 'roman': ko, 'ko': ko, 'length': length, 'example': ex, 'exampleKo': exko, 'audio': ''})
for v in vows:
    if v['form'] == '–ຶ': v['example'], v['exampleKo'] = 'ຂຶ້ນ', '오르다'
n = {k: sum(c['cls'] == k for c in cons) for k in ('mid', 'high', 'low')}
assert len(cons) == 27 and n == {'mid': 8, 'high': 6, 'low': 13}, n
out = {'meta': {'title': '라오 문자', 'region': 'Laos', 'consonantCount': 27, 'note': 'tools/alphabet/build_lo.py', 'classCount': n}, 'consonants': cons, 'vowels': vows}
json.dump(out, open(R / 'assets/data/alphabet/lo_alphabet.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('자음', len(cons), n, '· 모음', len(vows))
