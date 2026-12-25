# 심사 메모 · 앱 개인정보 답 — 라오어유니버스 (2026-12-13 다시 씀)

> 외부 리뷰(12-13): 태국어앱 문서를 그대로 두었던 것을 라오어앱 사실(상품 ID·열린 기능)에 맞춰 다시 씀. 앱 ID `com.talkverse.lo`.
> 지금 열린 기능: 회화 160편(필수 10 · L1 40 · L2 30 · L3 80) · 토크버스 커리큘럼 1~3단계 · 라오 문자(자음 27·모음). 문장 말하기·시험 연습·낱말 메뉴는 아직 가려 두었다(마이크를 쓰는 화면 없음).
> 데모 계정 비밀번호는 Doppler `TALKVERSE_REVIEW_ACCOUNT` 에만 있다 — 이 문서에 적지 말 것.

## App Store Connect "심사 정보 → 메모"

```
[로그인] 로그인은 선택입니다. 모든 학습 기능은 로그인 없이 사용할 수 있고, 로그인은 구매 복원·기기 간 이용권 공유에만 쓰입니다.
- 로그인 화면: 프로필 탭 → 계정 → 로그인. Apple·Google·네이버·Kakao 로그인 + 이메일 로그인(심사·테스트용).
- 데모 계정(이메일 로그인): review@talkverse.uk / 비밀번호: <Doppler 에서 복사해 여기 입력>
- 계정 삭제: 프로필 탭 → 계정 → 계정 삭제(확인 창, 스토어 구독은 따로 해지 안내) → 서버에서 개인정보가 삭제되고 모든 기기에서 로그아웃됩니다.
[인앱 구입] 자동 갱신 구독 lang_lo_1m·lang_lo_3m·lang_lo_1y, 비소모성 lang_lo_life(서비스 운영 기간 동안), 종합 패키지 all_1y(구독)·all_life. 잠긴 회화 편 → [이용권 보기], 또는 프로필 탭 → 계정 → [이용권 보기] → 상품 선택 → [구매], [이전 구매 복원]. 결제 시트에 기간·자동 갱신·해지 방법·약관·개인정보처리방침과 닫기 단추가 있습니다. Sandbox 계정으로 시험할 수 있고, 로그인 없이도 구매·복원이 됩니다.
[무료 범위] 필수 회화 10편 전부, L1 회화 절반, L2·L3 회화 네다섯 편씩, 라오 문자 전부.

[Sign-in] Optional. Every learning feature works without an account; sign-in is only for restoring purchases and sharing the pass across devices.
- Where: Profile tab → Account → Sign in (Apple, Google, NAVER, Kakao, or email sign-in for review/testing).
- Demo account (email sign-in): review@talkverse.uk / password: <paste from Doppler>
- Account deletion: Profile tab → Account → Delete account (confirmation; it also reminds that store subscriptions must be cancelled separately) → personal data is deleted server-side and all sessions are revoked.
[IAP] Auto-renewable subscriptions lang_lo_1m · lang_lo_3m · lang_lo_1y, non-consumable lang_lo_life (for as long as the service runs), bundle all_1y (subscription) · all_life. Tap a locked episode → [View passes], or Profile tab → Account → [View passes] → choose → [Buy], or [Restore purchases]. The sheet shows period, auto-renewal, how to cancel, Terms, Privacy Policy and a close button. Works with a Sandbox account; sign-in is not required.
[Free] Half of L1 conversations, four or five each from L2 and L3, and the whole Lao script section.
```

## App Store "앱 개인정보 보호" 답
- 데이터 수집: **예**(로그인한 사용자만). 모두 "사용자와 연결됨", 추적 아님.
  - 연락처 정보 → 이메일 주소(계정 관리)
  - 연락처 정보 → 이름(로그인 제공자가 주는 범위, 선택)
  - 식별자 → 사용자 ID(Talkverse 계정 ID)
  - 구매 → 구매 내역(이용권 복원)
  - **사용 데이터 → 제품 상호작용**(어느 유료 화면을 열었는지 — 로그인한 동안만, 하루 한 번씩. 환불 문의 응대에 씀. 외부 리뷰 12-13 에서 빠졌다고 지적된 항목)
- 수집하지 않음: 위치·건강·금융(카드 정보는 Apple/Google 이 처리)·광고·진단·검색 기록·음성. 추적(ATT) 없음.

## Google Play 데이터 보안 답
- 수집: 예 — 이메일 주소·이름(계정 관리, 선택), 사용자 ID, 구매 내역, **앱 활동 → 앱 상호작용**(유료 화면 열람 기록, 로그인 시). 전송 암호화 예.
- **사용자가 삭제 요청 가능: 예** — 앱 안 "계정 삭제" + 웹 안내 https://talkverse.uk/account/delete
- 공유: 없음(결제 처리는 Google Play). 광고 없음.
- 권한: 인터넷만(마이크·APK 설치 권한 없음).

## 개인정보처리방침
- 지금 앱은 Talkverse 공용 방침 https://talkverse.uk/privacy/ 에 링크한다(라오어 전용 페이지 없음). 공용 방침에 「유료 화면 열람 기록(로그인한 경우)」 항목이 있는지 uk 에 확인 요청.

## 사용자가 할 일(한 번만)
1. 개발자 포털 → App ID `com.talkverse.lo` → **Sign in with Apple** capability 켜기.
2. App Store Connect·Play Console 상품 등록: 구독 `lang_lo_1m`·`_3m`·`_1y`, 비소모성 `lang_lo_life`, 종합 `all_1y`·`all_life` — 가격은 `~/talkverse/PRICING.md`.
3. 데모 계정 review@talkverse.uk 에 이용권 `lo` 부여 — talkverse.uk 세션에 요청.
