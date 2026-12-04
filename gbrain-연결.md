# gbrain 연결하기

`wiki/` 에 만든 노트를 [gbrain](https://github.com/garrytan/gbrain) 에 넣고, 클로드 코드가 거기서 찾아 답하게 합니다.

## 왜 gbrain 인가

- 강사가 실제 업무에 쓰는 지식 저장소입니다
- 맥에서 설치를 확인했습니다 · 윈도우는 gbrain 설치 조건(macOS · Linux)에 아직 없어 막힐 수 있습니다
- API 키 없이 씁니다 (`--pglite --no-embedding`)
- 노트 모양(속성 · 지금 정리 · Timeline)을 그대로 읽습니다 · 한글 폴더 · 한글 type 도 됩니다
- `[[링크]]` 로 이어진 노트를 백링크로 따라갑니다

## 1. 설치 · 맥

터미널에서 한 줄씩 붙여 넣습니다.

```
curl -fsSL https://bun.sh/install | bash
```

- 터미널을 닫고 새 터미널을 엽니다

```
bun install -g github:garrytan/gbrain#stable
gbrain init --pglite --no-embedding
```

## 1. 설치 · 윈도우

윈도우는 설치 중 오류가 나기 쉬워서 진단 스크립트와 설치 스크립트를 씁니다.

① 먼저 진단합니다 · 읽기만 하고 아무것도 바꾸지 않습니다

```
powershell -ExecutionPolicy Bypass -File .\windows\check.ps1
```

- 칩 · AVX2 · 사용자 폴더 한글 · OneDrive · 실행 정책 · 도구 버전 · 디스크 · 접속을 표로 보여 줍니다
- STOP 이 있으면 설치 전에 강사에게 알립니다

② 빠진 것만 설치합니다 · 이미 있는 것은 건드리지 않습니다

```
powershell -ExecutionPolicy Bypass -File .\windows\install.ps1 -WithGbrain
```

- Git · Node · Claude Code · uv · bun · gbrain 순서로 없는 것만 설치합니다
- 사용자 폴더 이름에 한글이나 띄어쓰기가 있으면 bun 을 `C:\bun` 에 설치합니다
- 「이 앱이 디바이스를 변경하도록 허용하시겠어요?」 창이 뜨면 「예」를 누릅니다
- 끝나면 안티그래비티(PowerShell)를 닫고 다시 엽니다

③ gbrain 을 처음 준비합니다

```
gbrain init --pglite --no-embedding
```

- 실습 폴더를 받기 전이면 주소로 바로 부릅니다: `irm https://raw.githubusercontent.com/steveaimkt/ai-wiki/main/windows/check.ps1 | iex`

## 2. 위키 넣기

실습 폴더(수업에서는 바탕화면 `my-wiki`)로 이동한 뒤 세 줄을 붙여 넣습니다.

```
gbrain config set link_resolution.global_basename true
gbrain import ./wiki --no-embed
gbrain extract links --source db
```

- 윈도우는 둘째 줄을 `gbrain import .\wiki --no-embed` 로 씁니다
- 첫 줄은 처음 한 번만 합니다 · `[[러닝허브]]` 처럼 이름만 쓴 링크를 찾게 합니다
- 셋째 줄이 있어야 백링크가 잡힙니다

## 3. 클로드 코드에 연결

같은 실습 폴더에서 한 줄을 붙여 넣습니다.

```
claude mcp add gbrain --scope project -- gbrain serve
```

- 클로드 코드를 다시 열고 `/mcp` 에서 gbrain 이 연결됐는지 봅니다
- 처음 쓸 때 도구 사용 허락을 물으면 허락합니다

## 4. 새 노트 반영

노트는 늘 `wiki/` 에 파일로 먼저 씁니다. 그다음 채팅창에서 클로드에게 넣어 달라고 합니다.

```
방금 wiki 에 쓴 노트를 gbrain 에 넣어 줘 · 파일 내용 그대로 넣고 링크도 다시 잡아 줘
```

- 클로드가 gbrain 도구(`put_pages`)로 파일 내용을 그대로 넣습니다
- 클로드 코드가 gbrain 에 연결된 동안에는 터미널 `gbrain import` 가 「잠겨 있음」 으로 멈춥니다 · 그래서 2번 세 줄은 처음 한 번만 씁니다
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

- `bun` · `gbrain` 을 찾을 수 없다고 나오면 터미널(PowerShell)을 새로 엽니다
- 윈도우에서 스크립트 실행이 막히면 먼저 `Set-ExecutionPolicy -Scope Process Bypass` 를 붙여 넣고 다시 합니다
- 윈도우에서 새 창을 열어도 `gbrain` 을 못 찾으면 `$env:USERPROFILE\.bun\bin\gbrain.exe` 로 직접 부릅니다
- 윈도우에서 경로 오류가 나면 `gbrain config set database_path C:\gbrain\brain.pglite` 로 저장 위치를 짧은 경로로 바꿉니다
- 백링크가 비어 있으면 `gbrain extract links --source db` 를 다시 합니다
- 새 노트가 안 보이면 「4. 새 노트 반영」 두 줄을 다시 합니다
