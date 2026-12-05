---
name: tone-analyze
description: 사용자의 네이버·티스토리 예전 글을 모아 말투 가이드(style/tone-naver.md, style/tone-tistory.md)를 만들거나 갱신할 때 사용
---

# 말투 분석

## 1. 샘플 모으기
1. `config/blogs.json`의 `naver.blogId`, `tistory.name`을 확인한다. 비어 있으면 사용자에게 블로그 주소를 묻고 채운다.
2. 실행: `powershell -ExecutionPolicy Bypass -File scripts/fetch-posts.ps1`
   - 결과: `style/samples/naver.md`, `style/samples/tistory.md` (RSS 요약본)
3. RSS는 앞부분만 준다. 각 블로그에서 **사용자가 직접 쓴 대표 글 3~5개**(체험단 원고·광고 글 제외)를 골라 링크로 본문 전체를 읽는다.
   - 네이버: 내장 브라우저로는 blog.naver.com이 열리지 않는다. `powershell -ExecutionPolicy Bypass -File scripts/fetch-naver-full.ps1 -LogNos "<번호>,<번호>"` → `style/samples/naver-full.md` (번호는 RSS 링크의 숫자)
   - 티스토리: RSS에 본문 전체가 들어 있는 경우가 많다. 아니면 글 링크를 web-fetch로 읽는다.
4. 글이 5개 미만이거나 비공개면 사용자에게 알리고, 있는 만큼으로 진행한다.

## 2. 분석 항목
블로그별로 아래를 실제 문장 예시와 함께 정리한다.
- 종결어미 (예: ~했어요 / ~했다 / ~했음), 존댓말 수준
- 자주 쓰는 표현·감탄사·이모티콘·ㅋㅋ/ㅎㅎ 사용 빈도
- 문장 길이, 문단 길이, 줄바꿈 습관 (한 줄씩 끊는지)
- 도입부·마무리 패턴 (인사, 요약, 다음 글 예고 등)
- 소제목·목록·굵게·인용구 사용 방식
- 사진과 글의 비율, 사진 설명 쓰는 방식
- 피해야 할 것: 사용자가 거의 안 쓰는 표현

## 3. 결과
- `style/tone-naver.md`, `style/tone-tistory.md`에 저장한다. 형식:
  - **한 줄 요약**
  - **규칙** (10개 이내, "~한다" 형태)
  - **예시 문장** (사용자 글에서 짧게 인용, 문장당 1줄)
  - **금지 표현**
- 글이 없거나 너무 적으면, 사용자에게 원하는 말투를 2~3개 질문해서 가이드를 만든다.
- 끝나면 사용자에게 요약을 보여 주고 고칠 점을 묻는다.
