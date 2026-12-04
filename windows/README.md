# 윈도우 진단 · 설치 스크립트

수업에서는 직접 실행하지 않습니다. 안티그래비티 Claude Code 확장 채팅창에서 클로드가 PowerShell 로 실행합니다. 아래 명령은 클로드가 쓰는 줄입니다.

- `check.ps1` · 사전 진단 · 읽기만 합니다 · 결과는 OK · WARN · STOP 표
- `install.ps1` · 빠진 것만 설치합니다 · Git · Node · Claude Code · uv · bun (· `-WithGbrain` 이면 gbrain)

## 실습 폴더를 받은 뒤 (채팅창: «windows 진단 스크립트를 실행해 줘»)

```
powershell -ExecutionPolicy Bypass -Command "iex (Get-Content -Raw -Encoding UTF8 .\windows\check.ps1)"
powershell -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create((Get-Content -Raw -Encoding UTF8 .\windows\install.ps1))) -WithGbrain"
```

## 실습 폴더를 받기 전

```
irm https://raw.githubusercontent.com/steveaimkt/ai-wiki/main/windows/check.ps1 | iex
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/steveaimkt/ai-wiki/main/windows/install.ps1))) -WithGbrain
```

## 알아 둘 것

- 진단은 아무것도 바꾸지 않습니다
- 설치 스크립트는 이 창에서만 실행 정책을 풉니다 (`-Scope Process`)
- 사용자 폴더 이름에 한글이나 띄어쓰기가 있으면 bun 을 `C:\bun` 에 설치합니다
- gbrain 은 윈도우를 아직 공식 지원하지 않습니다 · 실패하면 건너뛰고 wiki 파일로 진행합니다
- 끝나면 안티그래비티를 닫고 다시 엽니다
