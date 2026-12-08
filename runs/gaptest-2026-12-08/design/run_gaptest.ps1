# Gap test runner (design.md in this folder, section 6). Not an official run.
# Runs the frozen audit in the dry clone on the gap files made by make_gaps.py, one command at a time.
#
#   List the commands and check every precondition, run nothing:
#     powershell -ExecutionPolicy Bypass -File <this file> -ListOnly
#   The test, every scenario in the order of the design:
#     powershell -ExecutionPolicy Bypass -File <this file>
#   Only some scenarios (each still refuses if its folder exists):
#     powershell -ExecutionPolicy Bypass -File <this file> -Scenarios R2,R3
#
# If the window is closed or the machine stops midway: rename runs\gaptest-<s> of the scenario that was
# running to runs\gaptest-<s>-interrupted1 (nothing is deleted), then start again with that scenario and
# the ones after it. The report names the interruption and the rerun.
#
# Writes only under D:\oqs-dryrun\runs\gaptest-*. Never touches D:\oqs-forward.

[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Repo = "D:\oqs-dryrun",
    [string[]]$Scenarios = @("S0", "R1", "R2", "R3", "R4"),
    [switch]$ListOnly
)

$ErrorActionPreference = "Stop"
# With -File, "-Scenarios R2,R3" arrives as one string.
$Scenarios = @($Scenarios | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$Py = "C:\Users\user\AppData\Local\Microsoft\WindowsApps\PythonSoftwareFoundation.Python.3.12_qbz5n2kfra8p0\python.exe"
$Tag = "186a4afc20ae06059aa9180238b9ad1d94d818a4"
$Official = "D:\oqs-forward\runs\forward-2026-12-07\run_log.txt"
$All = @("angelo_closeloc", "arhaan_contrarian", "arnav_carry", "baseline_flow", "hongyu_zhu_strategy",
    "janice_gradual_catchup", "janice_leadlag", "janice_slow_momentum", "leaky_example", "tanmay_flow", "template")
$Plan = [ordered]@{
    "S0" = @("template")
    "R1" = $All
    "R2" = $All
    "R3" = $All
    "R4" = @("janice_gradual_catchup", "janice_leadlag", "janice_slow_momentum", "template")
}

foreach ($s in $Scenarios) { if (-not $Plan.Contains($s)) { Write-Host "Unknown scenario $s. Known: $($Plan.Keys -join ', ')"; exit 1 } }
$Scenarios = @($Plan.Keys | Where-Object { $Scenarios -contains $_ })   # always in the design's order

if (-not (Test-Path (Join-Path $Repo ".git"))) { Write-Host "$Repo is not a git clone."; exit 1 }
$env:PYTHONUTF8 = "1"
Set-Location $Repo
$Common = Join-Path $Repo "runs\gaptest-common"
# Each start keeps its own versions and freeze checks; run_log.txt is shared and only appended to.
$Start = Join-Path $Common ("start-{0:yyyyMMdd-HHmmss}" -f (Get-Date).ToUniversalTime())
if (-not $ListOnly) { New-Item -ItemType Directory -Force $Start | Out-Null }
$Log = Join-Path $Common "run_log.txt"
function Write-Step($msg) {
    $line = "{0:yyyy-MM-dd HH:mm:ss}Z  {1}" -f (Get-Date).ToUniversalTime(), $msg
    Write-Host $line
    if (-not $ListOnly) { Add-Content -Path $Log -Value $line -Encoding ascii }
}
function Stop-Run($msg) { Write-Step "STOP: $msg"; if (-not $ListOnly) { Read-Host "Press Enter to close" }; exit 1 }
trap { Stop-Run "unexpected error: $_" }

function Join-Args([string[]]$a) { ($a | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' ' }
# Standard output, standard error and the exit code each go to a file. The stderr file is kept even when empty.
function Invoke-Py([string[]]$PyArgs, [string]$StdOut) {
    $p = Start-Process -FilePath $Py -ArgumentList (Join-Args $PyArgs) -WorkingDirectory $Repo -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $StdOut -RedirectStandardError "$StdOut.stderr"
    return $p.ExitCode
}
function Get-Sha([string]$path) { (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLower() }

if ($ListOnly) { Write-Step "LIST ONLY. Nothing is run and nothing is written." }
Write-Step "gap test, scenarios $($Scenarios -join ', ')"

# 1. Not at the same time as an official run: the forward run has ended, and no audit is running.
if (-not (Test-Path $Official) -or -not (Select-String -Path $Official -Pattern "ALL DONE" -SimpleMatch -Quiet)) {
    Stop-Run "the official forward run has not reached ALL DONE"
}
$busy = @(Get-CimInstance Win32_Process -Filter "Name like 'python%'" | Where-Object { $_.CommandLine -match 'src\.audit|data\.build_dataset' })
if ($busy.Count -gt 0) { Stop-Run "another audit or build is running (process $($busy[0].ProcessId))" }
Write-Step "official forward run ended with ALL DONE, no other audit running"

# 2. The dry clone is the freeze tag, unchanged.
$head = (git rev-parse HEAD).Trim()
$dirty = git status --porcelain --untracked-files=no
Write-Step "HEAD $head"
if ($head -ne $Tag -or $dirty) { Stop-Run "the dry clone is not the freeze tag or has changes" }

# 3. Every gap file still has the hash make_gaps.py recorded (sha256.txt has CRLF line ends).
foreach ($s in $Scenarios) {
    $lines = @(Get-Content (Join-Path $Repo "data\gaptest\$s\sha256.txt") | Where-Object { $_.Trim() })
    if ($lines.Count -ne 2) { Stop-Run "data\gaptest\$s\sha256.txt does not have two lines" }
    foreach ($line in $lines) {
        $want, $path = $line.Trim() -split '\s+', 2
        if ((Get-Sha (Join-Path $Repo $path)) -ne $want) { Stop-Run "$path does not match its recorded hash" }
    }
}
Write-Step "every gap file matches its recorded hash"

# 4. Seeds of the baseline records.
$seedScript = "import json; [print(r['strategy'][:-3], r['causality_seed']) for r in map(json.loads, open('runs/dryrun-train/log.jsonl', encoding='utf-8'))]"
$seeds = @{}
foreach ($line in (& $Py -c $seedScript)) { $name, $seed = $line.Trim() -split ' '; $seeds[$name] = $seed }
foreach ($name in $All) { if (-not ($seeds[$name] -match '^\d+$')) { Stop-Run "no baseline seed for $name" } }
Write-Step "baseline seeds read for all 11 strategies"

# 5. A scenario that already has a folder is never run again here.
foreach ($s in $Scenarios) {
    if (Test-Path (Join-Path $Repo "runs\gaptest-$s")) { Stop-Run "runs\gaptest-$s exists; rename it first, a rerun is labelled as one" }
}

if ($ListOnly) {
    foreach ($s in $Scenarios) {
        $panel = "data/gaptest/$s/panel/panel_1h.parquet"; $period = "data/gaptest/$s/period/panel_1h.parquet"
        Write-Host ""
        Write-Host "[$s] python -m src.contrib.yousof --continuation $panel $period --as-of 2026-09-12T15:30 --end 2026-09-12T14:00"
        foreach ($name in $Plan[$s]) {
            Write-Host "[$s] python -m src.audit strategies/$name.py --data $panel --holdout $period --n-random-cuts 60 --seed $($seeds[$name]) --log runs/gaptest-$s/log.jsonl"
        }
    }
    Write-Host ""
    Write-Step "list only: every precondition holds"
    exit 0
}

# Keep the machine awake while this window runs (no system setting is changed).
Add-Type -Namespace OqsGap -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
[OqsGap.Power]::SetThreadExecutionState([uint32]2147483649) | Out-Null

$code = Invoke-Py @("--version") (Join-Path $Start "versions.txt")
$code = Invoke-Py @("-m", "pip", "freeze") (Join-Path $Start "pip_freeze.txt")
$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Start "freeze_check.txt")
Write-Step "freeze check exit $code"
if ($code -ne 0) { Stop-Run "freeze check failed" }

foreach ($s in $Scenarios) {
    $out = Join-Path $Repo "runs\gaptest-$s"
    New-Item -ItemType Directory -Force (Join-Path $out "reports") | Out-Null
    $panel = "data/gaptest/$s/panel/panel_1h.parquet"; $period = "data/gaptest/$s/period/panel_1h.parquet"
    Write-Step "scenario $s"
    $code = Invoke-Py @("-m", "src.contrib.yousof", "--continuation", $panel, $period, "--as-of", "2026-09-12T15:30", "--end", "2026-09-12T14:00") (Join-Path $out "continuation.txt")
    Write-Step "$s continuation check exit $code"
    foreach ($name in $Plan[$s]) {
        $t0 = Get-Date
        Write-Step "$s start $name"
        $report = Join-Path $out "reports\$name.txt"
        $code = Invoke-Py @("-m", "src.audit", "strategies/$name.py", "--data", $panel, "--holdout", $period,
            "--n-random-cuts", "60", "--seed", $seeds[$name], "--log", "runs/gaptest-$s/log.jsonl") $report
        Set-Content -Path (Join-Path $out "reports\$name.exit") -Value $code -Encoding ascii
        Write-Step ([string]::Format([Globalization.CultureInfo]::InvariantCulture, "{0} done  {1}  exit {2}  {3:F1} min", $s, $name, $code, ((Get-Date) - $t0).TotalMinutes))
    }
    $logFile = Join-Path $out "log.jsonl"
    if (Test-Path $logFile) {
        $code = Invoke-Py @("-c", "import json, sys; n = [json.loads(l, parse_constant=lambda c: 1 / 0) for l in open(sys.argv[1], encoding='utf-8')]; print(len(n), 'records, strict JSON ok')", "runs/gaptest-$s/log.jsonl") (Join-Path $out "log_check.txt")
        Write-Step "$s log.jsonl strict JSON check exit $code"
    } else { Write-Step "$s has no log.jsonl" }
}

$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Start "freeze_check_after.txt")
Write-Step "freeze check after the test exit $code"
$changed = @()
foreach ($s in $Scenarios) {
    foreach ($line in @(Get-Content (Join-Path $Repo "data\gaptest\$s\sha256.txt") | Where-Object { $_.Trim() })) {
        $want, $path = $line.Trim() -split '\s+', 2
        if ((Get-Sha (Join-Path $Repo $path)) -ne $want) { $changed += $path }
    }
}
Write-Step "gap files unchanged after the test: $($changed.Count -eq 0) $($changed -join ', ')"
Write-Step "ALL DONE"
[OqsGap.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
Read-Host "Press Enter to close"
