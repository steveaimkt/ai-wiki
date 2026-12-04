# gbrain 연결하기

`wiki/` 에 만든 노트를 [gbrain](https://github.com/garrytan/gbrain) 에 넣고, 클로드 코드가 거기서 찾아 답하게 합니다.

## 왜 gbrain 인가

- 강사가 실제 업무에 쓰는 지식 저장소입니다
- 맥에서 설치를 확인했습니다 · 윈도우는 공식 지원 전이라 진단 스크립트로 먼저 확인하고 설치합니다 · 막히면 wiki 파일만으로 진행합니다
- API 키 없이 씁니다 (`--pglite --no-embedding`)
- 노트 모양(속성 · 지금 정리 · Timeline)을 그대로 읽습니다 · 한글 폴더 · 한글 type 도 됩니다
- `[[링크]]` 로 이어진 노트를 백링크로 따라갑니다

모든 단계는 안티그래비티의 Claude Code 확장 채팅창에서 합니다. 문장을 보내면 클로드가 명령을 실행하고, 나는 「허용」 만 누릅니다.

## 1. 설치

채팅창에 보냅니다.

```
gbrain 을 설치해 줘. 맥이면 bun 을 설치하고 bun install -g github:garrytan/gbrain#stable 로 깔아 줘. 윈도우면 PowerShell 로 windows/check.ps1 을 먼저 실행해 결과 표를 보여 주고, 그다음 windows/install.ps1 -WithGbrain 을 실행해 줘. 끝나면 gbrain init --pglite --no-embedding 까지 하고 버전 표를 보여 줘.
```

- 맥은 bun → gbrain 순서로 설치합니다
- 윈도우는 진단 스크립트(읽기만)로 먼저 확인한 뒤 빠진 것만 설치합니다 · 사용자 폴더 이름에 한글이나 띄어쓰기가 있으면 bun 을 `C:\bun` 에 설치합니다
- 윈도우 「이 앱이 디바이스를 변경하도록 허용하시겠어요?」 창이 뜨면 「예」를 누릅니다
- 설치가 끝나면 안티그래비티를 닫고 다시 엽니다

## 2. 위키 넣기

실습 폴더(수업에서는 바탕화면 `my-wiki`)를 연 채로 채팅창에 보냅니다.

```
gbrain 에 wiki 폴더를 넣어 줘. gbrain config set link_resolution.global_basename true 를 처음 한 번 하고, gbrain import ./wiki --no-embed 와 gbrain extract links --source db 를 차례로 실행해 줘. 윈도우면 .\wiki 로 써 줘.
```

- 첫 설정은 `[[러닝허브]]` 처럼 이름만 쓴 링크를 찾게 합니다
- 마지막 단계가 있어야 백링크가 잡힙니다

## 3. 클로드 코드에 연결

```
이 폴더에 gbrain 을 연결해 줘. claude mcp add gbrain --scope project -- gbrain serve 를 실행해 줘.
```

- 새 대화(New session)를 열고 `/mcp` 에서 gbrain 이 연결됐는지 봅니다
- 처음 쓸 때 도구 사용 허락을 물으면 허락합니다

## 4. 새 노트 반영

노트는 늘 `wiki/` 에 파일로 먼저 씁니다. 그다음 채팅창에서 클로드에게 넣어 달라고 합니다.

```
방금 wiki 에 쓴 노트를 gbrain 에 넣어 줘 · 파일 내용 그대로 넣고 링크도 다시 잡아 줘
```

- 클로드가 gbrain 도구(`put_pages`)로 파일 내용을 그대로 넣습니다
- 클로드 코드가 gbrain 에 연결된 동안에는 `gbrain import` 가 「잠겨 있음」 으로 멈춥니다 · 그래서 2번은 처음 한 번만 합니다
- gbrain 에만 쓰고 파일에 안 쓰면 옵시디언에서 보이지 않습니다 · 꼭 파일 먼저 씁니다
- 노트 지우기는 이 수업에서 다루지 않습니다

## 자주 쓰는 기능

키 없이 되는 것만 모았습니다. 클로드에게 우리말로 시키면 알아서 고릅니다.

| 기능 | 하는 일 | 이렇게 시킵니다 |
|---|---|---|
| search | 낱말로 노트를 찾습니다 | 「gbrain 에서 보안 검토 찾아 줘」 |
| query | 질문으로 관련 노트를 찾습니다 | 「러닝허브 오픈일이 왜 바뀌었어?」 |
| get_page | 노트 한 장을 통째로 읽습니다 | 「러닝허브 노트 보여 줘」 |
| get_timeline | 노트의 Timeline 을 날짜순으로 봅니다 | 「러닝허브 Timeline 보여 줘」 |
| get_backlinks | 이 노트를 가리키는 노트를 찾습니다 | 「박지훈을 언급한 노트 다 찾아 줘」 |
| entity | 사람 · 프로젝트 한 장 요약을 봅니다 | 「정하은 카드 보여 줘」 |
| orphans | 아무 링크도 없는 노트를 찾습니다 | 「외톨이 노트 찾아 줘」 |
| remember · recall | 사실 한 줄을 기억하고 다시 꺼냅니다 | 「이거 기억해 둬」 · 「기억한 것 꺼내 줘」 |

- remember 는 사실(fact) · 대상(entity) · 출처(provenance) 세 가지를 같이 적습니다
- remember 로 기억한 것은 search 가 아니라 recall 로 꺼냅니다
- think · synthesize 는 API 키가 있어야 해서 이 수업에서 쓰지 않습니다

## 노트 쓰는 규칙

- 노트는 `_틀/` 에서 종류를 골라 만듭니다
- 같은 대상을 새로 만들기 전에 이름 · aliases 를 먼저 찾습니다
- 「지금 정리」 는 새 정보가 오면 다시 씁니다
- Timeline 은 날짜순으로 덧붙이기만 합니다 · 날짜는 `**2026-12-01**` 처럼 굵게 씁니다
- 기록끼리 내용이 다르면 지우지 않고 둘 다 적고 표시합니다
- 질문에 답한 요약은 `_틀/요약.md` (type: synthesis) 로 남기고 근거 링크를 답니다

## 막히면

막히면 채팅창에 그대로 말합니다.

- `bun` · `gbrain` 을 찾을 수 없다고 나오면 안티그래비티를 닫고 다시 연 뒤 «다시 확인해 줘» 를 보냅니다
- 윈도우에서 스크립트 실행이 막히면 «이 창에서만 실행 정책을 풀고 다시 해 줘» 를 보냅니다
- 윈도우에서 `gbrain` 을 못 찾으면 «bun 폴더의 gbrain.exe 를 직접 불러 줘» 를 보냅니다
- 윈도우에서 경로 오류가 나면 «gbrain 저장 위치를 C:\gbrain 으로 바꿔 줘» 를 보냅니다
- 백링크가 비어 있으면 «gbrain extract links --source db 를 다시 실행해 줘» 를 보냅니다
- 새 노트가 안 보이면 「4. 새 노트 반영」 문장을 다시 보냅니다
- 그래도 안 되면 gbrain 은 건너뛰고 wiki 파일만으로 진행합니다
