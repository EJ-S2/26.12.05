# 블로그 자동화

Claude Code로 네이버 블로그(체험단)와 티스토리(애드센스)를 운영하기 위한 저장소입니다.
글감 추천 → 초안 작성 → 붙여넣기용 원고까지 자동으로 만들고, **발행은 직접** 합니다.

## 처음 한 번
1. `config/blogs.json`에 네이버 블로그 ID, 티스토리 이름, 체험단 방문 가능 지역을 적습니다.
2. Claude Code에서 `/tone-analyze` → 내 예전 글 말투를 분석해 `style/`에 저장합니다.

## 평소에 쓰는 명령

| 명령 | 하는 일 |
|---|---|
| `/blog-topics` | 글감 추천 → `ideas/backlog.md`에 저장 |
| `/blog-draft` | 다음 글감으로 초안 + 붙여넣기용 `paste.html` 작성 |
| `/campaign-finder` | 조건에 맞는 체험단 모집 찾기 (신청은 직접) |

체험단 후기는 `posts/<날짜-글>/photos/`에 사진을 넣고 메모와 함께 `/blog-draft`를 부르면 됩니다.

## 올리는 법
`posts/<날짜-글>/paste.html`을 더블클릭 → 흰 영역 Ctrl+A, Ctrl+C → 블로그 글쓰기 화면에 Ctrl+V → 사진 넣고 발행.

## 주의
- 이 저장소는 공개입니다. 비밀번호·API 키·개인정보는 commit하지 마세요 (`.env`는 자동 제외).
- 사진(`photos/`)과 예전 글 샘플(`style/samples/`)은 git에 올라가지 않습니다.
