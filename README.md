# ai-wiki · 클로드 코드로 만드는 나만의 AI 업무 위키

흩어진 업무 기록(회의록 · 메일 · 메신저 · 업무일지)을 클로드 코드가 「사람 · 프로젝트 · 회의 · 결정 · 용어 · 업무」 노트로 정리하고 서로 연결합니다. 옵시디언으로 보고, gbrain 에 넣어 위키에 묻고, 새 기록이 오면 스킬 한 줄로 다시 정리합니다.

- 윈도우 · 맥 모두 됩니다. 필요한 것은 폴더 하나와 클로드 코드, 옵시디언, gbrain 입니다
- 실습 기록은 가상 회사 「온새미 에듀」 자료입니다. 실존 회사 · 인물이 아닙니다

## 폴더

| 폴더 | 내용 |
|---|---|
| `raw/` | 흩어진 업무 기록 18개 · 원본이라 고치지 않습니다 |
| `wiki/` | 클로드가 정리해 채울 곳 · 처음에는 비어 있습니다 |
| `새기록/` | 스킬을 시험할 새 기록 2개 |
| `_틀/` | 노트 틀 · 사람 · 프로젝트 · 회의 · 결정 · 용어 · 업무 · 요약 + 모양 예시 |
| `시작하기.md` | 처음 읽을 안내 |
| `gbrain-연결.md` | gbrain 설치 · 연결 · 새 노트 반영 · 자주 쓰는 기능 |

## 받는 법

빈 폴더라면:

```
git clone https://github.com/steveaimkt/ai-wiki.git
```

이미 만들어 둔 폴더(옵시디언 설정이 있어도 됩니다) 안으로 받으려면 그 폴더에서:

```
git init
git pull https://github.com/steveaimkt/ai-wiki.git main
```

## 노트 한 장의 모양

노트 모양은 [gbrain](https://github.com/garrytan/gbrain) 의 페이지 형식을 따릅니다. gbrain 은 윈도우 · 맥 모두 설치되고 API 키 없이 씁니다. 설치와 연결은 `gbrain-연결.md` 를 봅니다.

```markdown
---
type: 프로젝트
title: 러닝허브
aliases: [LH, 학습 플랫폼]
date: 2026-11-03
tags: ['프로젝트']
---

## 지금 정리
- 지금 맞는 내용만 둡니다

<!-- timeline -->
## Timeline
- **2026-11-03** | 회의록 · 킥오프
```

- Timeline 날짜는 꼭 `**날짜**` 처럼 굵게 씁니다. gbrain 이 이 줄을 Timeline 으로 읽습니다
- 종류별 틀은 `_틀/` 에 있습니다 · 사람 · 프로젝트 · 회의 · 결정 · 용어 · 업무 · 요약(type: synthesis)

## 세 동작

- **넣기**: 새 기록을 읽고 노트를 만들거나 고친 뒤 gbrain 에 다시 넣습니다
- **묻기**: gbrain 에서 찾아 근거 링크와 함께 답합니다
- **점검**: 서로 다른 내용 · 빈 곳 · 끊긴 링크를 찾습니다

아이디어 출처: Andrej Karpathy 「LLM Wiki」 (https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)

## 만든 사람

한성국 · WMBB (https://wmbb.kr) · MIT License
