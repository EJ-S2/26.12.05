---
name: blog-sync
description: 핸드폰 웹 앱(블로그 작업실)에서 'PC 대기'로 보낸 글을 가져와 검수하고, 크롬의 블로그 글쓰기 화면에 붙여넣어 임시저장할 때 사용 (예: "/blog-sync", "PC 대기 글 올려줘")
---

# PC 동기화: 웹 앱 → 블로그 글쓰기 창

웹 앱: https://claude.ai/artifact/QsZnrxJ9MYahgPjA4tUXCH (저장소는 `ArtifactData` 도구로 읽고 쓴다)

## 저장소 구조
- `posts/<id>`: `{blog: "naver"|"tistory", kind: "info"|"review"|"own"|"daily", title, keyword, place, provider, required, memo, photos: [assetId], draft: {titles[], body, tags[], checks[]}, status, history[], createdAt, updatedAt}`
- `status`: `idea` 글감 → `queued` 쓰기 대기 → `draft` 초안 → `ready` PC 대기 → `pasted` 붙여넣음 → `published` 발행 / `dropped` 버림
- `settings/tone`: `{naver, tistory}` 말투 가이드 원문 (`style/tone-*.md`와 같아야 한다)
- 쓸 때는 항상 읽은 `version`을 `if_version`으로 넘긴다. 사용자가 핸드폰에서 동시에 고칠 수 있다.

## 1. 가져오기
1. `ArtifactData` query: collection `posts`, where `status == ready`.
2. 없으면 "PC 대기 글이 없어요"라고 알리고 끝낸다.
3. 글마다 `posts/YYYY-MM-DD-<영문-slug>/` 폴더를 만들고:
   - `draft.md`: 제목 후보, 본문, 태그, 확인할 것
   - `paste.html`: `templates/paste.html`의 `{{TITLE}}`, `{{BODY}}`를 채운다. 본문 변환: `## ` 줄 → `<h2 style="font-size:20px;margin:28px 0 8px">`, `[사진 N: …]` → `<p style="color:#1f6f63;background:#e2efe9;padding:6px 10px">[사진 N: …]</p>`, 그 밖의 줄 → `<p>` (빈 줄은 `<p><br></p>`). 텍스트는 HTML 이스케이프한다.
   - `paste.txt`: 제목 한 줄, 빈 줄, 본문 그대로, 빈 줄, 태그 (서식 없는 예비용)
   - `photos/`: `photos`의 각 asset id를 `Artifact` read (`url` + `path: <assetId>`, `out_dir`: 그 폴더)로 받아 `01.jpg`, `02.jpg` 순서로 이름을 바꾼다. (git 제외 폴더)

## 2. 검수 (붙여넣기 전에)
- 본문에 `[메모 필요`, `[경험 한 줄`이 남아 있으면 사용자에게 목록을 보여 주고 내용을 받는다. 받은 내용으로 `draft.body`를 고쳐 저장소에 `update`한다.
- 티스토리 정보글: 세율·한도·기한 같은 수치와 `[확인 필요` 표시를 법령 도구(Korean-Law의 search_law → get_law_text)나 공식 출처로 확인한다. 틀린 곳은 고친 문장과 근거 조문을 사용자에게 보여 주고, 승인을 받으면 저장소에 반영한다.
- 체험단(`kind: review`): 본문 첫 줄에 대가성 문구가 있는지, `required`의 키워드·조건이 모두 들어갔는지 체크리스트로 확인한다.

## 3. 붙여넣기 (Claude in Chrome — 사용자의 로그인된 크롬)
1. 클립보드에 넣기: `Get-Content -Raw -Encoding UTF8 <폴더>\paste.html | Set-Clipboard -AsHtml` (Windows PowerShell 5.1). 서식이 깨지면 `paste.txt`(일반 텍스트)를 `Set-Clipboard`로 넣는다.
2. 글쓰기 화면 열기:
   - 네이버: `https://blog.naver.com/angel1678?Redirect=Write`
   - 티스토리: `https://mystory5955.tistory.com/manage/newpost`
   - 로그인 화면이 나오면 사용자에게 로그인을 부탁한다. 비밀번호는 입력하지 않는다.
3. 제목 칸에 `draft.titles[0]`(사용자가 고른 제목이 있으면 그것)를 입력하고, 본문 칸을 클릭한 뒤 Ctrl+V.
4. 사진: 사진 자리 표시에 맞춰 `photos/`의 파일을 사용자가 넣는다. (파일 업로드 도구로 넣어 볼 수는 있지만, 위치가 틀리기 쉬우니 사용자에게 먼저 묻는다.)
5. 태그를 태그 칸에 넣는다.
6. **임시저장**까지만 한다. **발행 버튼은 절대 누르지 않는다.** 화면이 예상과 다르면 멈추고 스크린샷과 함께 사용자에게 묻는다.

## 4. 마무리
- 붙여넣은 글은 저장소 `status`를 `pasted`로 `update`한다 (`if_version` 필수).
- 사용자에게 글마다 결과를 한 줄씩 보고: 제목 / 블로그 / 임시저장 됐는지 / 사용자가 할 일(사진, 발행).
- 사용자가 발행했다고 하면 `status: published`, `publishedAt`을 쓴다. (핸드폰의 "발행했어요" 버튼도 같은 일을 한다.)

## 말투 가이드 동기화
`style/tone-*.md`를 고쳤으면 두 파일 내용을 `settings/tone`에 `set`(if_version)해서 핸드폰 웹 앱도 새 말투로 쓰게 한다.
