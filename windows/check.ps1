# ai-wiki 수업 · 윈도우 사전 진단 (읽기만 합니다 · 아무것도 설치하거나 바꾸지 않습니다)
# 실행: powershell -ExecutionPolicy Bypass -File .\windows\check.ps1
# 또는: irm https://raw.githubusercontent.com/steveaimkt/ai-wiki/main/windows/check.ps1 | iex

$ErrorActionPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$rows = New-Object System.Collections.ArrayList
function Add-Row($item, $now, $judge, $fix) {
    [void]$rows.Add([pscustomobject]@{ '항목' = $item; '지금' = $now; '판정' = $judge; '고치는 법' = $fix })
}
function Get-Ver($cmd, $arg) {
    $c = Get-Command $cmd -ErrorAction SilentlyContinue
    if (-not $c) { return $null }
    try { return ((& $cmd $arg 2>$null) | Select-Object -First 1).ToString().Trim() } catch { return 'found' }
}

# 1. 윈도우 버전 · 칩
$os = Get-CimInstance Win32_OperatingSystem
$build = [int]$os.BuildNumber
$arch = $env:PROCESSOR_ARCHITECTURE
if ($build -ge 17763) { Add-Row 'Windows' "$($os.Caption) (build $build)" 'OK' '' }
else { Add-Row 'Windows' "$($os.Caption) (build $build)" 'STOP' 'Windows 10 1809 이상이 필요합니다 · 손 들기' }
if ($arch -eq 'ARM64') { Add-Row '칩' 'ARM64' 'WARN' 'ARM 노트북은 bun · gbrain 이 막힐 수 있습니다 · gbrain 은 건너뛰고 wiki 파일로 진행' }
else { Add-Row '칩' $arch 'OK' '' }

# 2. AVX2 (bun 이 고르는 판이 달라집니다)
$avx2 = $null
try {
    Add-Type -Namespace W -Name K -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);' -ErrorAction Stop
    $avx2 = [W.K]::IsProcessorFeaturePresent(40)
} catch {}
if ($avx2 -eq $true) { Add-Row 'CPU AVX2' '있음' 'OK' '' }
elseif ($avx2 -eq $false) { Add-Row 'CPU AVX2' '없음' 'WARN' 'bun 설치 스크립트가 baseline 판을 고릅니다 · install.ps1 이 그대로 처리' }
else { Add-Row 'CPU AVX2' '확인 못 함' 'WARN' '설치 때 bun 이 알아서 고릅니다' }

# 3. 사용자 폴더 이름 (한글 · 띄어쓰기)
$userDir = $env:USERPROFILE
if ($userDir -match '[^\x00-\x7F]' -or $userDir -match ' ') {
    Add-Row '사용자 폴더' $userDir 'WARN' 'bun · npm 경로가 깨질 수 있습니다 · install.ps1 이 bun 을 C:\bun 에 설치합니다'
} else { Add-Row '사용자 폴더' $userDir 'OK' '' }

# 4. 바탕화면 위치 (OneDrive)
$desk = [Environment]::GetFolderPath('Desktop')
if ($desk -match 'OneDrive') { Add-Row '바탕화면' $desk 'WARN' 'OneDrive 동기화 폴더입니다 · my-wiki 가 동기화되며 느려질 수 있습니다 · 그대로 진행 가능' }
else { Add-Row '바탕화면' $desk 'OK' '' }

# 5. 실행 정책 · 관리자 · 회사 관리 PC
$pol = Get-ExecutionPolicy -Scope CurrentUser
$machinePol = Get-ExecutionPolicy -Scope LocalMachine
$gpo = Get-ExecutionPolicy -Scope MachinePolicy
if ($gpo -and $gpo -ne 'Undefined') { Add-Row '실행 정책' "회사 정책 $gpo" 'STOP' '회사가 정한 정책입니다 · 손 들기 · 막히면 데스크톱 앱 Code 탭으로' }
elseif ($pol -in @('Restricted','AllSigned') -or ($pol -eq 'Undefined' -and $machinePol -in @('Restricted','AllSigned'))) {
    Add-Row '실행 정책' "사용자 $pol / 컴퓨터 $machinePol" 'WARN' 'install.ps1 을 -ExecutionPolicy Bypass 로 실행합니다 (이 창에서만)'
} else { Add-Row '실행 정책' "사용자 $pol / 컴퓨터 $machinePol" 'OK' '' }
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Add-Row '관리자 창' ($(if ($isAdmin) { '예' } else { '아니오' })) 'OK' 'Git · Node 설치 때 「예」 창이 뜨면 누릅니다'

# 6. 이미 있는 도구
$need = @(
    @{ n='winget'; a='--version'; f='Microsoft Store 「앱 설치 관리자」 업데이트 · 없으면 install.ps1 이 다른 길로 설치' },
    @{ n='git';    a='--version'; f='install.ps1 이 설치 (winget Git.Git)' },
    @{ n='node';   a='-v';        f='install.ps1 이 설치 (winget OpenJS.NodeJS.LTS)' },
    @{ n='npm';    a='-v';        f='Node 와 같이 설치됩니다' },
    @{ n='claude'; a='--version'; f='install.ps1 이 설치 (claude.ai/install.ps1)' },
    @{ n='uv';     a='--version'; f='install.ps1 이 설치 (astral.sh)' },
    @{ n='bun';    a='--version'; f='install.ps1 이 설치 (bun.sh/install.ps1)' },
    @{ n='gbrain'; a='--version'; f='선택 · install.ps1 -WithGbrain (윈도우는 아직 공식 지원 전)' }
)
foreach ($t in $need) {
    $v = Get-Ver $t.n $t.a
    if ($v) {
        $judge = 'OK'; $fix = ''
        if ($t.n -eq 'node') {
            $major = 0; [int]::TryParse(($v -replace '^v','').Split('.')[0], [ref]$major) | Out-Null
            if ($major -lt 18) { $judge = 'WARN'; $fix = 'Node 18 이상이 필요합니다 · install.ps1 이 LTS 로 올립니다' }
        }
        Add-Row $t.n $v $judge $fix
    } else {
        $judge = $(if ($t.n -eq 'gbrain') { 'WARN' } else { 'WARN' })
        Add-Row $t.n '없음' $judge $t.f
    }
}

# 7. 디스크
$drive = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':'))
$freeGB = [math]::Round($drive.Free / 1GB, 1)
if ($freeGB -ge 2) { Add-Row '남은 디스크' "$freeGB GB" 'OK' '' }
else { Add-Row '남은 디스크' "$freeGB GB" 'STOP' '2GB 이상 비워야 합니다' }

# 8. 긴 경로
$lp = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name LongPathsEnabled).LongPathsEnabled
if ($lp -eq 1) { Add-Row '긴 경로' '켜짐' 'OK' '' }
else { Add-Row '긴 경로' '꺼짐' 'WARN' 'bun 전역 설치가 긴 경로에서 실패하면 C:\bun 위치로 다시 설치합니다' }

# 9. 접속
$hosts = @('github.com','raw.githubusercontent.com','bun.sh','nodejs.org','registry.npmjs.org','astral.sh','claude.ai')
foreach ($h in $hosts) {
    $ok = $false
    try { $r = Invoke-WebRequest -Uri "https://$h" -Method Head -UseBasicParsing -TimeoutSec 8; $ok = $true } catch {
        if ($_.Exception.Response) { $ok = $true }
    }
    if ($ok) { Add-Row "접속 $h" '됨' 'OK' '' }
    else { Add-Row "접속 $h" '안 됨' 'STOP' '회사 망 · 방화벽일 수 있습니다 · 핫스팟으로 바꿔 다시 진단' }
}

# 결과
$rows | Format-Table -AutoSize -Wrap | Out-String -Width 220 | Write-Output
$stop = @($rows | Where-Object { $_.'판정' -eq 'STOP' }).Count
$warn = @($rows | Where-Object { $_.'판정' -eq 'WARN' }).Count
Write-Output "요약: STOP $stop · WARN $warn · 이 진단은 아무것도 바꾸지 않았습니다"
if ($stop -gt 0) { Write-Output '다음: STOP 항목은 손을 들어 강사에게 알립니다' }
Write-Output '다음: 빠진 것 설치는 windows\install.ps1 (빠진 것만 설치합니다)'
