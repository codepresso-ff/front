# 제안 Agent — 프론트

러닝메이트랩 제안 Agent의 화면입니다. 추천 공고 목록 → 대표 결정 → 담당자 업무 → 발주처 문의·답변을 보여 줍니다.

> **현재 버전: 초기 기능 우선 버전 (v0)**
> 기능이 끝까지 이어지는지 확인하는 것을 우선한 버전입니다. 화면 구성·메뉴·페이지 흐름 등 **전반적인 IA(정보 구조)는 아직 정리 전이며, 이후 전면 수정할 예정**입니다. 지금 화면 구조를 최종안으로 보지 마세요.

- 데이터와 Agent 파이프라인(STEP 01~03, 매일 08:00 서버 실행)은 [`codepresso-ff/backend`](https://github.com/codepresso-ff/backend)에 있습니다.
- 백엔드가 결과를 **Firebase Firestore**에 올리고, 프론트는 Firestore를 읽습니다. 컬렉션 구조는 backend의 `docs/server_firestore.md`에 있습니다.

## 지금 있는 것

- `site/index.html`: [`codepresso-ff/proposal-agent`](https://github.com/codepresso-ff/proposal-agent)에서 가져온 시연 사이트(단일 HTML). 아직 예전 방식으로 동작합니다.
  - 데이터: 같은 폴더의 `site_data.json`을 `fetch`로 읽습니다(backend `agent/site_export.py`가 만들던 파일).
  - 저장: 대표 결정·담당자 업무·문의는 Claude 아티팩트 공유 저장소(`window.claude.use("db")`의 `decisions`·`tasks`·`inquiries`)에 씁니다. 아티팩트 밖에서는 읽기 전용입니다.

## Firestore로 바꿀 때 읽을 곳

Firebase 프로젝트 `factcheck-s05-e871f5`의 `(default)` DB입니다. 정합성 확인 앱(`facts`·`logs`)과 같은 DB라 이 프로젝트의 컬렉션은 모두 `proposal_`로 시작합니다.

| 화면 | Firestore |
|---|---|
| 공고 목록 | `proposal_site/summary` 문서의 `list` |
| 공고 요약·담당자 할 일·질의 | `proposal_site_details/{공고번호-차수}` |
| 공고 원본·변경 이력 | `proposal_notices/{공고번호}`, `proposal_notices/{공고번호}/history` |
| 자격 검토·RFP 분석 전체 | `proposal_qualifications/{id}`, `proposal_rfp_analyses/{id}` (1MB를 넘는 문서는 `chunks/` 조각을 이어 붙여 파싱) |
| 알림 | `proposal_notifications` |
| 마지막 갱신 시각 | `proposal_meta/sync` |

지금 규칙(`ff/verify-app/firestore.rules`)은 `facts`·`logs`만 열어 두어, 프론트는 아직 `proposal_*`를 읽을 수 없습니다. 읽기를 열 때는 `proposal_` 경로만, 익명이 아닌 로그인 사용자에게만 허용하는 규칙을 그 파일에 추가해 배포합니다(전체 허용 규칙 금지: 정합성 확인 앱 보호가 풀림). 대표 결정처럼 화면에서 쓰는 데이터는 `proposal_` 컬렉션을 따로 정해 그 경로만 쓰기를 엽니다.
