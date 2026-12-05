# 제안 Agent — 프론트

러닝메이트랩 제안 Agent의 화면입니다. 디자인 시안 「제안 프로세스 통합 웹앱」을 따라 왼쪽 메뉴(홈 · 공고·승인 · 제안 진행 · 자료 DB)로 구성했습니다. 공고 수집 → 대표 참여 결정 → 담당자별 업무 → 최종 승인 → 제출 · 발표 · 결과, 그리고 회사 자료와 정합성 확인까지 한 곳에서 봅니다. (발주처 문의·답변 화면은 다음 단계)

> **현재 버전: 초기 기능 우선 버전 (v0)** — 시안의 IA를 반영했고, 시연용 역할 로그인을 씁니다.

- 데이터와 Agent 파이프라인(STEP 01~03, 매일 08:00 서버 실행)은 [`codepresso-ff/backend`](https://github.com/codepresso-ff/backend)에 있습니다.
- 백엔드가 결과를 **Firebase Firestore**에 올리고, 프론트는 Firestore를 읽습니다. 컬렉션 구조는 backend의 `docs/server_firestore.md`에 있습니다.

## 주소

https://codepressorunningmate.web.app (Firebase Hosting, 프로젝트 `codepressorunningmate`)

## 화면

주소는 `#/`(홈) · `#/bids`(공고·승인) · `#/n/<공고ID>`(공고 상세) · `#/projects[/<공고ID>]`(제안 진행) · `#/library`(자료 DB, `#/library/check`는 정합성 확인으로 이동).

1. **로그인**: 실제 계정 없이 역할 버튼(권도윤 대표 · 서하늘 사업운영팀 매니저 · 문가람 교육기획팀장 · 오은재 경영지원팀장 · 통합)으로 들어갑니다(Firebase 익명 로그인). 역할 설정은 `site/index.html`의 `ACCOUNTS`.
2. **홈**
   - 알림 3종: **만료 자료**(위키 인증 페이지의 유효기간이 60일 이내·지남, 원본 없는 증빙) · **정합성 확인 필요**(정합성 앱 `facts` 중 확정 전, 필수·충돌 먼저) · **새로 들어온 요청**(참여 결정된 프로젝트의 내 업무, 대표는 최종 승인 가능 건, 최근 7일 나에게 보이는 메모).
   - 결정 필요 띠: 참여 결정을 기다리는 공고 수 · 가장 빠른 마감.
   - 해야 할 일 표: 진행 중 프로젝트의 단계 · 내 할 일 · 팀 진행률 · 다음 마감.
3. **공고 · 승인** (2·3번 통합)
   - **참여 결정 대기 1~3순위**: 적합도 80점 이상 · 마감 전 · 자격 미충족 없음 · 공고 요약이 준비된 공고를 우선순위순으로(계산식 표시). 카드에서 참여 · 보류 · 불참(대표 · 사업운영팀 매니저 · 통합), 방금 한 결정은 되돌리기.
   - **주간 작성 한도 2건**: 참여 확정 · 제출 전 · 마감 7일 이내 제안서가 2건이면, 마감 7일 미만 결정 대기 공고를 자동 불참으로 기록(대표가 상세에서 취소). 3건째 참여는 한 번 더 묻습니다.
   - **공고 직접 추가**: 나라장터 밖 공고 링크를 넣으면 `proposal_direct`에 '자동 분석 중'으로 저장 → 서버(`web_inputs.py`, 10분마다)가 공고문을 받아 자격 검토 · 공고 요약을 채웁니다.
   - 공고 표: 적합도 · 우선순위(80점 미만은 '추천 제외') · 상태(결정 대기 · 기간 만료 · 자동 분석 중 · 분석 실패 · 자동 불참 등).
   - **불러온 공고 전체**: 표(공고번호 · 등급 · 공고명 · 수요기관 · 추정가격 · 마감 · 추천도 · 상태 · 나라장터). 검색, 상태 필터, '마감 · 추천도 50% 미만 숨기기'.
   - **공고 상세** 탭: ① 공고 요약(한 줄 개요 · 종합 판정 · 유리한 점/리스크/결정 전 확인 · 제출까지 · 투입 · 평가 방식) ② 세부 과업(요구사항과 연결된 목차 · 평가, 질의 대상 표시, 질의 초안) ③ 자격 검토(공고 근거와 위키 보유 판정) ④ 평가 기준 ⑤ 제출 서류(넘어갈 업무 · 담당). 옆 칸: 참여 결정(적합도 · 우선순위 계산 내역, 자동 불참 취소, 기간 만료 안내) · 주요 일정 · 발주처 담당자 · 첨부 파일.
4. **제안 진행** (참여 결정된 공고, IA P-01 · 디자인 시안 기준)
   - 주소: `#/projects/<공고ID>/<탭>` — 탭 `status · work · tasks · inquiry · pres · result`, 작업 화면 `w1~w6`.
   - 왼쪽 목록(진행 중 / 완료, 내 작업 남음), 오른쪽 위 단계(참여 확정 → 작성 중 → 검증 → 최종 검수 → 제출 → 발표 → 결과).
   - **① 현황 · 최종 제출**: 팀별 진행 상황(04-1~04-4 · 05 숫자 검증 · 06 제출 검수, Agent 상태), **최종 수치 검수**(숫자 · 사실 검증 결과를 보고 대표 · 매니저가 '수치 확인 · 승인', 통합본이 바뀌면 다시 승인), 최종 제출 문서 칸.
   - **② 담당자별 작업**: 카드 4장(커리큘럼 · 증빙 · 서류 · 제안서 본문 · 통합). 상태 초안 준비됨 → 작업 중 → 작업 완료, 내 카드 파란 테두리, 통합 카드는 세 명 완료 전 잠김(이유 표시).
   - **작업 화면 W1~W6**: W1 커리큘럼(요구 칩 · 차시표 편집 · 합계 vs 요구 시간 · 강사 후보 선택), W2 증빙 · 서류(서류 판단 · 정량 점수 · 실적 경고 · 참여인력), W3 제안서 본문(① 차별화 선택 · 목차/미배정 요구사항 ② 목차별 본문 · DB 태그 ③ 보고서), W4 통합(규격 신호등 · 못 채운 DB 태그), W5 숫자 · 사실 검증(분류별 건수 · 표시 항목), W6 제출 검수(보완 필요 · 서류 체크 · 고정 항목 · 규격 · 검수 승인/감수하고 승인 · 투찰 · 제출 완료). 담당 탭 오른쪽 **업무 Agent** 패널(초안 다시 만들기 · 작업 기록). 편집 · 작업 완료 표시는 그 담당자만.
   - **③ 업무 리스트**: 내 업무 · 전체 진행(메모), 추가 업무(발주처 답변 반영 등 Agent가 더한 업무 + 사람이 추가, 본인 업무만 체크).
   - **④ 발주처 질의**: 전화할 곳 · 질의 마감 · 통화 스크립트(문안 복사) · 질의 카드마다 통화 기록(일시 · 통화한 분 · 답변) → 영향받는 담당자 업무 자동 추가.
   - **⑤ 제안 발표**: '발표 없음' 또는 일시 · 발표자 · 분위기 · 질문/답변.
   - **⑥ 결과 · 회고**: 개찰 결과(나라장터 자동, 있을 때), 결과(수주 · 협상 결렬 · 수주 실패 · 유찰 · 공고 취소), 점수 공개(기술 · 가격 · 합계 · 순위만), 평가 의견 원문 · 잘된 점 · 아쉬운 점 → '결과 확정'이면 회고 Agent(A11)로 보내고 정리(고칠 것 · 강점 · 차별화 성과) → '회고 확인'.
   - 화면은 Agent 결과를 `proposal_work/{공고}`(백엔드 `work_export.py`)에서 읽고, 누른 것은 `proposal_work_inputs`에 '요청'으로 남깁니다. 서버(`web_inputs.py`, 10분마다)가 Agent 명령으로 반영하면 '반영됨'·'실패(사유)'로 바뀌고 화면이 따라 바뀝니다.
5. **자료 DB**
   - **자료 올리기**: 기밀 자료 확인 체크 뒤 파일 선택. 지금은 서버로 보내지 않습니다(저장소 연결 전). 새 자료는 서버의 위키 `inbox/`에 넣으면 backend `wiki_ingest.py`가 반영안을 만들고 사람이 승인합니다.
   - **보유 자료**: 위키 원본 문서(대외비 제외) 분류별 표 · 유효기간 · 상태(만료/만료 임박/원본 없음/확인 필요/보유).
   - **기준 데이터 정합성 확인**: `facts` 항목별 후보 값과 근거, 채택 · 새 값 입력 · 둘 다 맞음 · 보류 · 의견으로 기록(정합성 확인 앱과 같은 규칙으로 `facts`·`logs`에 저장, 이유 필수, 버전 증가). 카드마다 **관련 PDF**(후보 값의 원본 + 이 기준값과 연결된 위키 페이지의 원본)를 누르면 오른쪽에 PDF 창이 열려 함께 봅니다.
   - **LLM Wiki 계층 보기**: 폴더(개요 · 엔티티(회사 · 사람 · 실적 · 인증 · 커리큘럼 · 지난 입찰) · 개념 · 종합 · 충돌 · 원본 문서) 트리와 페이지 본문 · 원본 문서(PDF 보기) · 연결된 기준값 · 링크. 데이터는 backend `wiki_export.py` → `proposal_site/wiki`(트리) · `proposal_site/wikipage__{id}`(본문, 대외비 페이지는 본문 제외). PDF는 배포 때 `scripts/shared/10_docs.sh`가 정합성 확인 앱의 PDF 사본을 `site/docs/`로 복사합니다(git 제외).
   - **회사 정보 값 · 변경 기록**: 위키 핵심 값(정합성 앱 확정 값 우선)과 결정 · 위키 반영 기록.

- 화면 테마: 왼쪽 아래(로그인 화면은 카드 위) `시스템 · 라이트 · 다크`. 고른 값은 브라우저에 저장됩니다.
- 화면을 다시 그릴 때 입력 중인 글·커서는 유지하고, 한글 조합 중에는 다시 그리지 않습니다.
- 역할 권한은 화면에서만 나누며 보안 장치가 아닙니다. 메모의 '볼 사람'도 화면에서만 가립니다.
- **예외: 최종 제출 문서**(제안 진행 → 상태 탭)는 화면이 아니라 **규칙이 막습니다.** 대표 · 매니저 역할에서 'Google 계정으로 확인'을 누르고, 허용 메일(`proposal_acl/finals.emails`)이어야 파일을 올리고 내려받습니다. 파일은 Firebase Storage `finals/{공고}/…`, 기록은 `proposal_final_docs`. 올린 파일은 고치거나 지울 수 없고 새 판으로만 올라갑니다. 서버가 받아 다음 제안의 AI 초안 참고 자료로 씁니다.
- 서버가 만든 한글 초안 · 통합본(`.hwpx`)은 Storage `work/{공고}/`에서 내려받습니다(본문 탭 ③ 보고서 · 통합 결과 탭). 본문 탭 ② 내용 구성에는 목차별 AI 초안이 보이고 '본문에 넣기'로 가져와 고칩니다.
- 역할 이름은 백엔드 페르소나와 맞췄습니다: biz=사업운영팀 매니저(제안담당자), edu=교육기획팀장, admin=경영지원팀장.
- 링크를 아는 사람은 공고 요약과 발주처 담당자 연락처(공개 공고 정보)를 볼 수 있습니다. 검색엔진 노출은 `X-Robots-Tag: noindex`로 막았습니다.

## 데이터

Firebase 프로젝트 `factcheck-s05-e871f5`의 `(default)` DB입니다. 정합성 확인 앱(`facts`·`logs`)과 같은 DB라 이 프로젝트의 컬렉션은 모두 `proposal_`로 시작합니다. 백엔드가 매일 08:00 실행 뒤 올리므로 화면은 다시 배포하지 않아도 최신 데이터를 보여 줍니다.

| 용도 | Firestore | 화면 권한 |
|---|---|---|
| 공고 목록 | `proposal_site/summary` 문서의 `list` | 읽기 |
| 회사 정보(위키 핵심 값·충돌·작업 기록·보유 자료 목록과 유효기간) | `proposal_site/company` (백엔드 `agent/company_export.py`) | 읽기 |
| 정합성 항목·결정 기록 | `facts`, `logs` (정합성 확인 앱과 공유) | 읽기·결정 기록(정합성 앱 규칙 그대로) |
| 공고 요약·자격 검토·위키 보유 판정·유사 실적 | `proposal_site_details/{공고번호-차수}` | 읽기 |
| 참여 결정 | `proposal_decisions/{id}` (`대기` = 되돌림·자동 불참 취소) | 읽기·쓰기(삭제 불가). 서버 `web_inputs.py`가 파이프라인(검토표·공고 DB·STEP 03 ⑧)에 반영 |
| 공고 직접 추가 요청 | `proposal_direct/{id}` | 읽기·만들기(링크·메모만), 결과는 서버가 씀 |
| 담당자 업무 진행·최종 승인 | `proposal_tasks/{공고 id}` — `{notice, items:[{id, persona, status, by, at, memos:[{id, text, vis, by, role, at, edited}]}], final:{by, at, note, edited}\|null, log:[최근 100건], updatedAt}` (`vis`: `"all"` 또는 역할 목록). 트랜잭션으로 한 항목씩 고침 | 읽기·쓰기(삭제 불가) |
| 제안 진행 기록 | `proposal_projects/{공고 id}` — `{notice, docs:{tech·price·pres·etc: {name, url, ver, by, at}}, pres:{mode, at, presenter, mood, qa:[{q,a}], by, updatedAt}, result:{outcome(win·nego·lose·fail·cancel), scoreOpen, tech, price, rank, top, winner, amount, tags, review, good, bad, confirmed, by, at}, numcheck:{by, at, version, status}\|null, edit:{w1:{rows, instructors}, w3:{목차id: 본문}}, updatedAt, updatedBy}` | 읽기·쓰기(삭제 불가) |
| Agent 작업 상태 | `proposal_work/{공고}` — 백엔드 `work_export.py`가 씀: `{notice, parts{04-1..04-4: {view, by, at, version}}, tasks, w1..w6, retro}` | 읽기만 |
| 제안 진행 요청 | `proposal_work_inputs/{자동 id}` — `{notice, action(draft·reopen·complete·choose·answer·integrate·recheck·approve·mark·result·retro·retro_confirm), by{name, role}, at, payload, status:'요청'}` → 백엔드가 '반영됨'·'실패'와 `result`를 씀 | 만들기만 |
| 발주처 문의(다음 단계) | `proposal_inquiries/{id}` | 읽기·쓰기(삭제 불가) |
| 공고 원본·이력, 자격 검토·RFP 분석 전체, 알림, 동기화 기록 | `proposal_notices`, `proposal_qualifications`, `proposal_rfp_analyses`, `proposal_notifications`, `proposal_meta` | 막힘(백엔드만) |

보안 규칙은 정합성 확인 앱의 규칙 파일(`ff/verify-app/firestore.rules`)에 `proposal_` 경로를 덧붙여 함께 배포합니다. **전체 허용 규칙(`match /{document=**}`)은 쓰지 마세요.** 정합성 확인 앱의 보호가 풀립니다.

최종 제출 문서 규칙은 `rules/`에 있습니다.
- `rules/storage.rules`: Storage 전체 규칙(`finals/` 대표 · 매니저만, `work/` 로그인 사용자 읽기, 나머지 막음). `firebase deploy --only storage --project factcheck-s05-e871f5 --config rules/firebase.json`
- `rules/firestore.final_docs.rules`: 위 Firestore 규칙 파일에 합칠 조각. 기존 `proposal_.*` 읽기 규칙에서 `proposal_final_docs` · `proposal_acl`을 꼭 빼세요.
- 처음 한 번: Authentication에서 Google 로그인 사용 · 승인된 도메인에 `codepressorunningmate.web.app` 추가, Firestore에 `proposal_acl/finals` 문서(`emails` 배열) 만들기. Storage를 처음 켤 때 요금제를 Blaze로 바꾸라고 할 수 있습니다(쓰는 양은 무료 사용량 안).

## 배포

```bash
firebase deploy --only hosting   # 화면은 codepressorunningmate 프로젝트 Hosting, 데이터는 factcheck-s05-e871f5
```

로컬 시험(실제 DB를 건드리지 않음): `ff/verify-app`에서 auth·firestore 에뮬레이터를 띄우고 공고 데이터를 넣은 뒤, `localhost`로 열고 주소에 `?emu`를 붙이면 에뮬레이터에 연결합니다.

자료 DB 오른쪽 위 **LLM Wiki 구조도** 버튼은 팝업으로 위키 구조도(층 구조 · 폴더 · 페이지 유형 · 연결 그래프 · 충돌)를 보여 줍니다. 배포 때 `scripts/shared/20_wiki_map.sh`가 위키 공개본(`ff/verify-app/public/wiki/index.html`, `build_html.py --public` 결과)을 `site/wiki/structure.html`로 복사합니다(git 제외).

로컬 확인: `sh scripts/predeploy.sh` 뒤 `firebase serve --only hosting --port 5055` → http://localhost:5055 (실제 Firestore 데이터 사용). Firebase 설정은 `site/index.html`의 `FIREBASE_CONFIG`에 고정돼 있습니다(화면과 데이터가 다른 프로젝트라서).
