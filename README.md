# 제안 Agent — 프론트

러닝메이트랩 제안 Agent의 화면입니다. 추천 공고 목록 → 대표 결정 → 담당자 업무 → 발주처 문의·답변을 보여 줍니다.

> **현재 버전: 초기 기능 우선 버전 (v0)**
> 기능이 끝까지 이어지는지 확인하는 것을 우선한 버전입니다. 화면 구성·메뉴·페이지 흐름 등 **전반적인 IA(정보 구조)는 아직 정리 전이며, 이후 전면 수정할 예정**입니다. 지금 화면 구조를 최종안으로 보지 마세요.

- 데이터와 Agent 파이프라인(STEP 01~03, 매일 08:00 서버 실행)은 [`codepresso-ff/backend`](https://github.com/codepresso-ff/backend)에 있습니다.
- 백엔드가 결과를 **Firebase Firestore**에 올리고, 프론트는 Firestore를 읽습니다. 컬렉션 구조는 backend의 `docs/server_firestore.md`에 있습니다.

## 주소

https://codepresso-proposal-v0.web.app (Firebase Hosting, 프로젝트 `factcheck-s05-e871f5`의 별도 사이트 `codepresso-proposal-v0`)

## 로그인 (시연용 역할 버튼)

실제 계정 없이 역할 버튼을 눌러 들어갑니다(Firebase 익명 로그인). 역할 설정은 `site/index.html` 맨 위 `ACCOUNTS`에 모여 있습니다.

| 버튼 | 보는 화면 | 할 수 있는 일 |
|---|---|---|
| 대표 | 대표 | 참여·보류·불참 결정 |
| 제안담당자 | 제안담당자 | 모든 담당자 업무 체크, 발주처 질의 발송·답변 입력 |
| 교육기획 | 교육기획 | 자기 업무 체크 |
| 사업운영 | 사업운영 | 자기 업무 체크(제출서류·증빙·인력 자료) |
| 통합 | 4개 화면 전환 | 모든 권한 |

- 역할별 권한은 **화면에서만** 나눕니다. 본인 확인이 없어 누구나 아무 역할로 들어올 수 있으므로 보안 장치가 아닙니다.
- 링크를 아는 사람은 공고 요약과 발주처 담당자 연락처(공개 공고 정보)를 볼 수 있습니다. 검색엔진 노출은 `X-Robots-Tag: noindex`로 막았습니다.

## 데이터

Firebase 프로젝트 `factcheck-s05-e871f5`의 `(default)` DB입니다. 정합성 확인 앱(`facts`·`logs`)과 같은 DB라 이 프로젝트의 컬렉션은 모두 `proposal_`로 시작합니다. 백엔드가 매일 08:00 실행 뒤 올리므로 화면은 다시 배포하지 않아도 최신 데이터를 보여 줍니다.

| 용도 | Firestore | 화면 권한 |
|---|---|---|
| 공고 목록 | `proposal_site/summary` 문서의 `list` | 읽기 |
| 공고 요약·담당자 할 일·질의 | `proposal_site_details/{공고번호-차수}` | 읽기 |
| 대표 결정 | `proposal_decisions/{id}` | 읽기·쓰기(삭제 불가) |
| 담당자 업무 | `proposal_tasks/{id}` | 읽기·쓰기(삭제 불가) |
| 발주처 문의·답변 | `proposal_inquiries/{id}` | 읽기·쓰기(삭제 불가) |
| 공고 원본·이력, 자격 검토·RFP 분석 전체, 알림, 동기화 기록 | `proposal_notices`, `proposal_qualifications`, `proposal_rfp_analyses`, `proposal_notifications`, `proposal_meta` | 막힘(백엔드만) |

보안 규칙은 정합성 확인 앱의 규칙 파일(`ff/verify-app/firestore.rules`)에 `proposal_` 경로를 덧붙여 함께 배포합니다. **전체 허용 규칙(`match /{document=**}`)은 쓰지 마세요.** 정합성 확인 앱의 보호가 풀립니다.

## 배포

```bash
firebase deploy --only hosting --project factcheck-s05-e871f5
```

로컬에서 열면 `/__/firebase/init.json`이 없어 Firebase에 연결되지 않습니다. 확인은 `firebase serve --only hosting` 또는 배포 주소에서 합니다.
