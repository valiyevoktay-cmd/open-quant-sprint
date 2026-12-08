# Follow-up of December 8, 2026 (addendum-2026-12-08.md). Not an official run.
# Reruns janice_leadlag alone with the command of design.md section 6:
#   on the R1 files as they are (folder runs\gaptest-followup-R1), and
#   on the five one-gap scenarios R1a, R1b, R1c, R1i, R1j built by make_followup_gaps_2026-12-08.py.
# Same checks as run_gaptest.ps1. Writes only under D:\oqs-dryrun\runs\gaptest-followup-*.
#
#   powershell -ExecutionPolicy Bypass -File <this file> [-ListOnly]

[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Repo = "D:\oqs-dryrun",
    [switch]$ListOnly
)

$ErrorActionPreference = "Stop"
$Py = "C:\Users\user\AppData\Local\Microsoft\WindowsApps\PythonSoftwareFoundation.Python.3.12_qbz5n2kfra8p0\python.exe"
$Tag = "186a4afc20ae06059aa9180238b9ad1d94d818a4"
$Name = "janice_leadlag"
$Scenarios = @("R1", "R1a", "R1b", "R1c", "R1i", "R1j")

if (-not (Test-Path (Join-Path $Repo ".git"))) { Write-Host "$Repo is not a git clone."; exit 1 }
$env:PYTHONUTF8 = "1"
Set-Location $Repo
$Common = Join-Path $Repo "runs\gaptest-followup-common"
$Log = Join-Path $Common "run_log.txt"
if (-not $ListOnly) { New-Item -ItemType Directory -Force $Common | Out-Null }
function Write-Step($msg) {
    $line = "{0:yyyy-MM-dd HH:mm:ss}Z  {1}" -f (Get-Date).ToUniversalTime(), $msg
    Write-Host $line
    if (-not $ListOnly) { Add-Content -Path $Log -Value $line -Encoding ascii }
}
function Stop-Run($msg) { Write-Step "STOP: $msg"; exit 1 }
trap { Stop-Run "unexpected error: $_" }

function Join-Args([string[]]$a) { ($a | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' ' }
function Invoke-Py([string[]]$PyArgs, [string]$StdOut) {
    $p = Start-Process -FilePath $Py -ArgumentList (Join-Args $PyArgs) -WorkingDirectory $Repo -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $StdOut -RedirectStandardError "$StdOut.stderr"
    return $p.ExitCode
}
function Get-Sha([string]$path) { (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLower() }

if ($ListOnly) { Write-Step "LIST ONLY. Nothing is run and nothing is written." }
Write-Step "gap test follow-up of December 8, $Name on $($Scenarios -join ', ')"

$busy = @(Get-CimInstance Win32_Process -Filter "Name like 'python%'" | Where-Object { $_.CommandLine -match 'src\.audit|data\.build_dataset' })
if ($busy.Count -gt 0) { Stop-Run "another audit or build is running (process $($busy[0].ProcessId))" }
if (-not (Select-String -Path (Join-Path $Repo "runs\gaptest-common\run_log.txt") -Pattern "ALL DONE" -SimpleMatch -Quiet)) { Stop-Run "the gap test has not reached ALL DONE" }
Write-Step "gap test ended with ALL DONE, no other audit running"

$head = (git rev-parse HEAD).Trim()
$dirty = git status --porcelain --untracked-files=no
Write-Step "HEAD $head"
if ($head -ne $Tag -or $dirty) { Stop-Run "the dry clone is not the freeze tag or has changes" }

foreach ($s in $Scenarios) {
    $lines = @(Get-Content (Join-Path $Repo "data\gaptest\$s\sha256.txt") | Where-Object { $_.Trim() })
    if ($lines.Count -ne 2) { Stop-Run "data\gaptest\$s\sha256.txt does not have two lines" }
    foreach ($line in $lines) {
        $want, $path = $line.Trim() -split '\s+', 2
        if ((Get-Sha (Join-Path $Repo $path)) -ne $want) { Stop-Run "$path does not match its recorded hash" }
    }
    if (Test-Path (Join-Path $Repo "runs\gaptest-followup-$s")) { Stop-Run "runs\gaptest-followup-$s exists" }
}
Write-Step "every gap file matches its recorded hash, no follow-up folder exists"

$seedScript = "import json; [print(r['causality_seed']) for r in map(json.loads, open('runs/dryrun-train/log.jsonl', encoding='utf-8')) if r['strategy'] == '$Name.py']"
$seed = (& $Py -c $seedScript | Select-Object -First 1).Trim()
if (-not ($seed -match '^\d+$')) { Stop-Run "no baseline seed for $Name" }
Write-Step "baseline seed of $Name is $seed"

if ($ListOnly) {
    foreach ($s in $Scenarios) {
        Write-Host "[$s] python -m src.audit strategies/$Name.py --data data/gaptest/$s/panel/panel_1h.parquet --holdout data/gaptest/$s/period/panel_1h.parquet --n-random-cuts 60 --seed $seed --log runs/gaptest-followup-$s/log.jsonl"
    }
    Write-Step "list only: every precondition holds"
    exit 0
}

Add-Type -Namespace OqsGapF -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
[OqsGapF.Power]::SetThreadExecutionState([uint32]2147483649) | Out-Null

$code = Invoke-Py @("--version") (Join-Path $Common "versions.txt")
$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Common "freeze_check.txt")
Write-Step "freeze check exit $code"
if ($code -ne 0) { Stop-Run "freeze check failed" }

foreach ($s in $Scenarios) {
    $out = Join-Path $Repo "runs\gaptest-followup-$s"
    New-Item -ItemType Directory -Force (Join-Path $out "reports") | Out-Null
    $panel = "data/gaptest/$s/panel/panel_1h.parquet"; $period = "data/gaptest/$s/period/panel_1h.parquet"
    $code = Invoke-Py @("-m", "src.contrib.yousof", "--continuation", $panel, $period, "--as-of", "2026-09-12T15:30", "--end", "2026-09-12T14:00") (Join-Path $out "continuation.txt")
    Write-Step "$s continuation check exit $code"
    $t0 = Get-Date
    Write-Step "$s start $Name"
    $report = Join-Path $out "reports\$Name.txt"
    $code = Invoke-Py @("-m", "src.audit", "strategies/$Name.py", "--data", $panel, "--holdout", $period,
        "--n-random-cuts", "60", "--seed", $seed, "--log", "runs/gaptest-followup-$s/log.jsonl") $report
    Set-Content -Path (Join-Path $out "reports\$Name.exit") -Value $code -Encoding ascii
    Write-Step ([string]::Format([Globalization.CultureInfo]::InvariantCulture, "{0} done  {1}  exit {2}  {3:F1} min", $s, $Name, $code, ((Get-Date) - $t0).TotalMinutes))
}

$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Common "freeze_check_after.txt")
Write-Step "freeze check after the follow-up exit $code"
$changed = @()
foreach ($s in $Scenarios) {
    foreach ($line in @(Get-Content (Join-Path $Repo "data\gaptest\$s\sha256.txt") | Where-Object { $_.Trim() })) {
        $want, $path = $line.Trim() -split '\s+', 2
        if ((Get-Sha (Join-Path $Repo $path)) -ne $want) { $changed += $path }
    }
}
Write-Step "gap files unchanged after the follow-up: $($changed.Count -eq 0) $($changed -join ', ')"
Write-Step "ALL DONE"
[OqsGapF.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
