# 제안 Agent — 프론트

러닝메이트랩 제안 Agent의 화면입니다. 추천 공고 목록 → 대표 결정 → 담당자 업무 → 발주처 문의·답변을 보여 줍니다.

- 데이터와 Agent 파이프라인(STEP 01~03, 매일 08:00 서버 실행)은 [`codepresso-ff/backend`](https://github.com/codepresso-ff/backend)에 있습니다.
- 백엔드가 결과를 **Firebase Firestore**에 올리고, 프론트는 Firestore를 읽습니다. 컬렉션 구조는 backend의 `docs/server_firestore.md`에 있습니다.

## 지금 있는 것

- `site/index.html`: [`codepresso-ff/proposal-agent`](https://github.com/codepresso-ff/proposal-agent)에서 가져온 시연 사이트(단일 HTML). 아직 예전 방식으로 동작합니다.
  - 데이터: 같은 폴더의 `site_data.json`을 `fetch`로 읽습니다(backend `agent/site_export.py`가 만들던 파일).
  - 저장: 대표 결정·담당자 업무·문의는 Claude 아티팩트 공유 저장소(`window.claude.use("db")`의 `decisions`·`tasks`·`inquiries`)에 씁니다. 아티팩트 밖에서는 읽기 전용입니다.

## Firestore로 바꿀 때 읽을 곳

| 화면 | Firestore |
|---|---|
| 공고 목록 | `site/summary` 문서의 `list` |
| 공고 요약·담당자 할 일·질의 | `site_details/{공고번호-차수}` |
| 공고 원본·변경 이력 | `notices/{공고번호}`, `notices/{공고번호}/history` |
| 자격 검토·RFP 분석 전체 | `qualifications/{id}`, `rfp_analyses/{id}` (1MB를 넘는 문서는 `chunks/` 조각을 이어 붙여 파싱) |
| 알림 | `notifications` |
| 마지막 갱신 시각 | `meta/sync` |

Firestore 보안 규칙상 읽기는 로그인한 사용자만 할 수 있습니다. 대표 결정처럼 화면에서 쓰는 데이터는 별도 컬렉션을 정해 그 경로만 쓰기를 엽니다.
