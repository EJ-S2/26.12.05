# 블로그 자동화 프로젝트

직장인 부업·기록용 블로그 2개를 Claude Code로 운영한다.

| 블로그 | 목적 | 주제 | 말투 |
|---|---|---|---|
| 네이버 블로그 | 체험단 | 맛집·카페·여행, 뷰티·생활용품·육아, 일상 | `style/tone-naver.md` |
| 티스토리 | 구글 애드센스 (승인 준비 중) | 직장·재테크·회계/세금, 자기계발 | `style/tone-tistory.md` |

블로그 주소와 개인 설정은 `config/blogs.json`에 있다.

## 핸드폰 웹 앱 (글 목록의 기준)

- 블로그 작업실: https://claude.ai/artifact/QsZnrxJ9MYahgPjA4tUXCH (소스: `webapp/blog-studio.html`)
- 핸드폰에서 글감 받기·후기 사진/메모 올리기·초안 수정 요청·법령 수치 확인(Korean-Law 커넥터)·**폰으로 발행**(조각 복사 → 블로그 앱 붙여넣기)까지 한다. PC 없이 전 과정이 된다.
- PC 경로(`/blog-sync`)는 선택이다: 'PC 대기'로 보낸 글만 PC에서 붙여넣는다.
- 웹 앱이 쓰는 저장소 필드: `check: {at, findings[{quote, verdict, replace, source}]}`, `publishedFrom: "phone"|"pc"`.
- v4 (2026-12-05, GPT 'AI Office' 인수인계 반영):
  - `settings/profile`: `{about, interests, hidden, regions, learned[{text, at, from}]}` — 모든 프롬프트가 읽는다. 개인정보라 **이 저장소(공개 GitHub)에 내용을 옮기지 않는다.**
  - 글 작성은 인터뷰 방식: `posts.interview[{q, a, hint}]`, `interviewDone`, status `interview`. 종류(`kind`)별 분량·질문 수는 웹 앱의 `GUIDE` 참고 (study, food, review, date, own, info).
  - 같은 경험 → 블로그별 다른 글: `sourceId`/`siblingId`로 연결. 똑같은 글을 두 블로그에 올리지 않는다.
  - `ledger/<id>`: `{date, type: income|saving|cost|time, source, amount, note, postId?}`. 목표 순경제적 이익 월 10만 원 = 현금 수익 − 운영 비용 + 실제 절감. `reports/<YYYY-MM>`: 월말 보고서.
  - `campaigns/<id>`: 체험단 공고 100점 평가(관심사 25·이동 20·실제 절감 20·의무 15·일정 10·신뢰도 10), 상태 review→applied→chosen/rejected→done.
  - GPT 쪽 구글시트 'AI Office'의 역할 매핑: 총괄·콘텐츠 = 글감+인터뷰+초안, 리서치 = 글감 검색어, 체험단 = 체험단 탭, 성과 = 돈 탭, 영상 = 아직 없음.
- **글 목록과 상태는 웹 앱 저장소(`posts` 컬렉션)가 기준**이다. `ideas/backlog.md`는 예전 방식이라 새 글감은 저장소에 `status: "idea"`로 넣는다. 구조는 `.claude/skills/blog-sync/SKILL.md` 참고.
- 웹 앱을 고치면 같은 파일을 다시 publish 해서 URL을 유지한다.

## 스킬 (슬래시 명령)

- `/blog-sync` — 웹 앱에서 'PC 대기'로 보낸 글을 검수하고 크롬 글쓰기 창에 붙여넣어 임시저장한다

- `/tone-analyze` — 예전 글을 모아 말투 가이드를 만든다
- `/blog-topics` — 글감을 추천하고 `ideas/backlog.md`에 쌓는다
- `/blog-draft` — 초안을 쓴다 (인자 없으면 backlog의 다음 글감)
- `/campaign-finder` — 조건에 맞는 체험단 모집을 찾아 추천한다

## 폴더

- `posts/YYYY-MM-DD-<slug>/` — 글 하나당 폴더: `draft.md`(원본), `paste.html`(붙여넣기용), `photos/`(사진, git 제외)
- `ideas/backlog.md` — 글감 목록과 상태
- `campaigns/` — 체험단 추천 기록
- `style/` — 말투 가이드와 샘플 (`style/samples/`는 git 제외)
- `scripts/` — 보조 스크립트

## 반드시 지킬 규칙

1. **발행은 사용자가 직접 한다.** Claude는 붙여넣기용 원고(`paste.html`)까지만 만든다. 블로그 글쓰기 화면에 입력하거나 발행 버튼을 누르지 않는다.
2. **체험단 신청도 사용자가 직접 한다.** Claude는 모집 공고를 찾아 추천만 한다.
3. **이 저장소는 공개(PUBLIC)다.** 비밀번호·쿠키·API 키·개인 연락처·실명·회사명을 commit하지 않는다. 비밀 값은 `.env`에 둔다(git 제외).
4. **체험단 후기에는 대가성 문구를 글 맨 앞에 넣는다** (공정위 추천·보증 심사지침). 예: `본 포스팅은 ○○로부터 제품(서비스)을 무상으로 제공받아 작성한 솔직한 후기입니다.`
5. **세금·회계·재테크 수치는 근거를 확인한다.** 세율·한도·신고기한 등은 법령 조회 도구나 공식 출처(국세청 등)로 확인하고, 기준 연도를 본문에 적는다. 확인하지 못한 수치는 `[확인 필요]`로 표시한다.
6. **사용자의 실제 경험을 지어내지 않는다.** 후기는 사용자가 준 사진·메모에 있는 내용만 쓴다. 빈 부분은 `[메모 필요: ...]`로 남겨 사용자에게 묻는다.
7. 말투는 `style/tone-*.md`를 따른다. 파일이 없으면 먼저 `/tone-analyze`를 권한다.
