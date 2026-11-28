# 제안 Agent — 프론트

러닝메이트랩 제안 Agent의 화면입니다. 추천 공고 목록 → 대표 결정 → 담당자 업무 → 발주처 문의·답변을 보여 줍니다.

> **현재 버전: 초기 기능 우선 버전 (v0)**
> 기능이 끝까지 이어지는지 확인하는 것을 우선한 버전입니다. 화면 구성·메뉴·페이지 흐름 등 **전반적인 IA(정보 구조)는 아직 정리 전이며, 이후 전면 수정할 예정**입니다. 지금 화면 구조를 최종안으로 보지 마세요.

- 데이터와 Agent 파이프라인(STEP 01~03, 매일 08:00 서버 실행)은 [`codepresso-ff/backend`](https://github.com/codepresso-ff/backend)에 있습니다.
- 백엔드가 결과를 **Firebase Firestore**에 올리고, 프론트는 Firestore를 읽습니다. 컬렉션 구조는 backend의 `docs/server_firestore.md`에 있습니다.

## 주소

https://codepresso-proposal-v0.web.app (Firebase Hosting, 프로젝트 `factcheck-s05-e871f5`의 별도 사이트 `codepresso-proposal-v0`)

## 화면

1. **로그인**: 실제 계정 없이 역할 버튼(대표·제안담당자·교육기획·사업운영·통합)으로 들어갑니다(Firebase 익명 로그인). 역할 설정은 `site/index.html`의 `ACCOUNTS`.
2. **공고 표** (`#/`): 공고 · 등급(추천도) · 마감 · 대표 승인 여부 · 바로 가기(나라장터). 행을 누르면 상세로.
3. **공고 상세** (`#/n/<공고ID>`): 요약 · 참여 자격과 **위키(llm-wiki) 보유 정보** 대조 · 위키의 유사 실적 · 대표 결정(참여/보류/불참).

- 대표 결정은 **대표·통합**만 할 수 있습니다. 다른 역할은 결과만 봅니다. 역할 권한은 화면에서만 나누며 보안 장치가 아닙니다.
- 위키 보유 판정(백엔드 `agent/wiki_coverage.py`): 자격 항목마다 위키 '핵심 값' 표의 값을 확인 / 확인 필요(충돌·미확인) / 자료 없음으로 나눠 `있음 · 일부 있음 · 확인 필요 · 없음 · 공고 조건`으로 표시합니다. 정합성 확인 앱에서 확정된 값은 '확인'으로 봅니다.
- 담당자 업무·발주처 문의 화면은 v0 IA 정리 중이라 빠져 있습니다(다음 단계).
- 링크를 아는 사람은 공고 요약과 발주처 담당자 연락처(공개 공고 정보)를 볼 수 있습니다. 검색엔진 노출은 `X-Robots-Tag: noindex`로 막았습니다.

## 데이터

Firebase 프로젝트 `factcheck-s05-e871f5`의 `(default)` DB입니다. 정합성 확인 앱(`facts`·`logs`)과 같은 DB라 이 프로젝트의 컬렉션은 모두 `proposal_`로 시작합니다. 백엔드가 매일 08:00 실행 뒤 올리므로 화면은 다시 배포하지 않아도 최신 데이터를 보여 줍니다.

| 용도 | Firestore | 화면 권한 |
|---|---|---|
| 공고 목록 | `proposal_site/summary` 문서의 `list` | 읽기 |
| 공고 요약·자격 검토·위키 보유 판정·유사 실적 | `proposal_site_details/{공고번호-차수}` | 읽기 |
| 대표 결정 | `proposal_decisions/{id}` | 읽기·쓰기(삭제 불가) |
| 담당자 업무·발주처 문의(다음 단계에서 사용) | `proposal_tasks/{id}`, `proposal_inquiries/{id}` | 읽기·쓰기(삭제 불가) |
| 공고 원본·이력, 자격 검토·RFP 분석 전체, 알림, 동기화 기록 | `proposal_notices`, `proposal_qualifications`, `proposal_rfp_analyses`, `proposal_notifications`, `proposal_meta` | 막힘(백엔드만) |

보안 규칙은 정합성 확인 앱의 규칙 파일(`ff/verify-app/firestore.rules`)에 `proposal_` 경로를 덧붙여 함께 배포합니다. **전체 허용 규칙(`match /{document=**}`)은 쓰지 마세요.** 정합성 확인 앱의 보호가 풀립니다.

## 배포

```bash
firebase deploy --only hosting --project factcheck-s05-e871f5
```

로컬 확인: `firebase serve --only hosting --port 5055 --project factcheck-s05-e871f5` → http://localhost:5055 (실제 Firestore 데이터 사용). 파일을 직접 열면 `/__/firebase/init.json`이 없어 연결되지 않습니다.
