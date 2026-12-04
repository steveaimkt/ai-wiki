# ai-wiki 수업 · 윈도우 설치 (빠진 것만 설치합니다 · 이미 있는 것은 건드리지 않습니다)
# 실행: powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
#       gbrain 까지: powershell -ExecutionPolicy Bypass -File .\windows\install.ps1 -WithGbrain
# 또는: & ([scriptblock]::Create((irm https://raw.githubusercontent.com/steveaimkt/ai-wiki/main/windows/install.ps1)))
param([switch]$WithGbrain)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$log = New-Object System.Collections.ArrayList
function Note($item, $result, $next) { [void]$log.Add([pscustomobject]@{ '항목' = $item; '결과' = $result; '다음' = $next }) }
function Has($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
function Refresh-Path {
    $m = [Environment]::GetEnvironmentVariable('Path','Machine')
    $u = [Environment]::GetEnvironmentVariable('Path','User')
    $env:Path = "$m;$u"
    foreach ($p in @("$env:USERPROFILE\.bun\bin", 'C:\bun\bin', "$env:USERPROFILE\.local\bin", "$env:USERPROFILE\.cargo\bin", "$env:ProgramFiles\Git\cmd", "$env:ProgramFiles\nodejs")) {
        if ((Test-Path $p) -and ($env:Path -notlike "*$p*")) { $env:Path = "$env:Path;$p" }
    }
}
function Winget-Install($id) {
    if (-not (Has 'winget')) { return $false }
    winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent
    return ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq -1978335189)  # 이미 설치됨 코드 포함
}

Write-Output '설치 중에 「이 앱이 디바이스를 변경하도록 허용하시겠어요?」 창이 뜨면 「예」를 누릅니다 (작업 표시줄에서 깜빡일 수 있습니다)'

# 1. Git
if (Has 'git') { Note 'git' "이미 있음 $(git --version)" '' }
else {
    $ok = Winget-Install 'Git.Git'; Refresh-Path
    if (Has 'git') { Note 'git' "설치됨 $(git --version)" '' }
    else { Note 'git' '실패' 'https://git-scm.com 에서 설치 파일을 받아 「다음」만 누릅니다 · 손 들기' }
}

# 2. Node LTS
$nodeOk = $false
if (Has 'node') { $maj = [int]((node -v) -replace '^v','').Split('.')[0]; $nodeOk = ($maj -ge 18) }
if ($nodeOk) { Note 'node' "이미 있음 $(node -v)" '' }
else {
    $ok = Winget-Install 'OpenJS.NodeJS.LTS'; Refresh-Path
    if (Has 'node') { Note 'node' "설치됨 $(node -v)" '' }
    else { Note 'node' '실패' 'https://nodejs.org 에서 LTS .msi 를 받아 설치합니다 · 손 들기' }
}

# 3. Claude Code CLI
if (Has 'claude') { Note 'claude' "이미 있음 $(claude --version)" '' }
else {
    try { irm https://claude.ai/install.ps1 | iex } catch { Write-Output $_ }
    Refresh-Path
    if (Has 'claude') { Note 'claude' "설치됨 $(claude --version)" '' }
    else { Note 'claude' '실패' '채팅창 확장은 그대로 씁니다 · 2교시 gbrain 연결만 건너뜁니다 · 손 들기' }
}

# 4. uv
if (Has 'uv') { Note 'uv' "이미 있음 $(uv --version)" '' }
else {
    try { irm https://astral.sh/uv/install.ps1 | iex } catch { Write-Output $_ }
    Refresh-Path
    if (Has 'uv') { Note 'uv' "설치됨 $(uv --version)" '' } else { Note 'uv' '실패' '오늘 수업은 uv 없이도 진행됩니다' }
}

# 5. bun (사용자 폴더에 한글 · 띄어쓰기가 있으면 C:\bun 에 설치)
if (Has 'bun') { Note 'bun' "이미 있음 $(bun --version)" '' }
else {
    $odd = ($env:USERPROFILE -match '[^\x00-\x7F]' -or $env:USERPROFILE -match ' ')
    if ($odd) {
        $env:BUN_INSTALL = 'C:\bun'
        [Environment]::SetEnvironmentVariable('BUN_INSTALL', 'C:\bun', 'User')
    }
    try { irm https://bun.sh/install.ps1 | iex } catch { Write-Output $_ }
    Refresh-Path
    if (-not (Has 'bun') -and -not $odd) {
        # 첫 시도가 실패하면 짧은 경로로 한 번 더
        $env:BUN_INSTALL = 'C:\bun'
        [Environment]::SetEnvironmentVariable('BUN_INSTALL', 'C:\bun', 'User')
        try { irm https://bun.sh/install.ps1 | iex } catch { Write-Output $_ }
        Refresh-Path
    }
    if (Has 'bun') {
        $bunBin = Split-Path (Get-Command bun).Source
        $userPath = [Environment]::GetEnvironmentVariable('Path','User')
        if ($userPath -notlike "*$bunBin*") { [Environment]::SetEnvironmentVariable('Path', "$userPath;$bunBin", 'User') }
        Note 'bun' "설치됨 $(bun --version) ($bunBin)" ''
    } else { Note 'bun' '실패' 'gbrain 은 건너뛰고 wiki 파일로 진행합니다 · 손 들기' }
}

# 6. gbrain (선택 · 윈도우는 공식 지원 전)
if ($WithGbrain) {
    if (Has 'gbrain') { Note 'gbrain' '이미 있음' '' }
    elseif (-not (Has 'bun')) { Note 'gbrain' '건너뜀' 'bun 이 없어 설치하지 않았습니다' }
    else {
        bun install -g github:garrytan/gbrain#stable
        Refresh-Path
        if (Has 'gbrain') { Note 'gbrain' '설치됨' '다음: gbrain init --pglite --no-embedding' }
        else { Note 'gbrain' '실패' '윈도우는 아직 공식 지원 전입니다 · 건너뛰고 wiki 파일로 진행합니다' }
    }
}

# 결과
$log | Format-Table -AutoSize -Wrap | Out-String -Width 220 | Write-Output
Write-Output '끝: 안티그래비티를 완전히 닫고 다시 엽니다 (새로 설치한 도구를 찾게 됩니다)'
