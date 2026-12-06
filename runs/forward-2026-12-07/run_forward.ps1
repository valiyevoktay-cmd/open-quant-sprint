# Official forward run, Sprint 01 (RULES "The two official runs", Dec 7). Run once.
# Builds the forward panel and period, checks them, waits for a decision, waits until the network
# is off, checks the freeze, then runs every strategy once, each as its own command.
#
#   Official run, after 00:05 UTC on Dec 7, in a fresh clone of the tag:
#     powershell -ExecutionPolicy Bypass -File <this file> -Repo D:\oqs-forward
#   Dry run on the training panel only (no download, nothing from the forward period):
#     powershell -ExecutionPolicy Bypass -File <this file> -DryRun -Repo D:\oqs-dryrun
#
# -AutoContinue and -Only exist only for testing the dry run; the official run refuses them.

param(
    [string]$Repo = "D:\oqs-forward",
    [switch]$DryRun,
    [switch]$AutoContinue,
    [switch]$NoNetworkWait,
    [string[]]$Only = @()
)

$ErrorActionPreference = "Stop"
$Py = "C:\Users\user\AppData\Local\Microsoft\WindowsApps\PythonSoftwareFoundation.Python.3.12_qbz5n2kfra8p0\python.exe"
$Tag = "186a4afc20ae06059aa9180238b9ad1d94d818a4"
$Strategies = @("angelo_closeloc", "arhaan_contrarian", "arnav_carry", "baseline_flow", "hongyu_zhu_strategy",
    "janice_gradual_catchup", "janice_leadlag", "janice_slow_momentum", "leaky_example", "tanmay_flow", "template")

if (-not $DryRun -and ($AutoContinue -or $NoNetworkWait -or $Only.Count -gt 0)) {
    Write-Host "-AutoContinue, -NoNetworkWait and -Only are for the dry run only."; exit 1
}
if ($Only.Count -gt 0) { $Strategies = $Only }

if ($DryRun) {
    $RunName = "dryrun-train"
    $DataDir = "data/dryrun"
    $PeriodEnd = "2026-09-12T14:00"
    $PanelFirst = "2025-01-01 00:00"; $PanelLast = "2026-08-28 14:00"; $PanelBars = 14511
    $PeriodFirst = "2026-08-28 15:00"; $PeriodLast = "2026-09-12 14:00"; $PeriodBars = 360
} else {
    $RunName = "forward-2026-12-07"
    $DataDir = "data/forward"
    $PeriodEnd = "2026-12-06T23:00"
    $PanelFirst = "2025-01-01 00:00"; $PanelLast = "2026-11-21 23:00"; $PanelBars = 16560
    $PeriodFirst = "2026-11-22 00:00"; $PeriodLast = "2026-12-06 23:00"; $PeriodBars = 360
}
$Panel = "$DataDir/panel/panel_1h.parquet"
$Period = "$DataDir/period/panel_1h.parquet"
$LogFile = "$DataDir/log.jsonl"

$env:PYTHONUTF8 = "1"
Set-Location $Repo
$Out = Join-Path $Repo "runs\$RunName"
New-Item -ItemType Directory -Force (Join-Path $Out "reports") | Out-Null
$Log = Join-Path $Out "run_log.txt"
function Write-Step($msg) { $line = "{0:yyyy-MM-dd HH:mm:ss}Z  {1}" -f (Get-Date).ToUniversalTime(), $msg; Write-Host $line; Add-Content -Path $Log -Value $line -Encoding ascii }
function Stop-Run($msg) { Write-Step "STOP: $msg"; if (-not $AutoContinue) { Read-Host "Press Enter to close" }; exit 1 }

# Keep the machine awake while this window runs (no system setting is changed).
Add-Type -Namespace Oqs -Name Power -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
[Oqs.Power]::SetThreadExecutionState([uint32]2147483649) | Out-Null

function Join-Args([string[]]$a) { ($a | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' ' }
function Invoke-Py([string[]]$PyArgs, [string]$StdOut) {
    $err = "$StdOut.stderr"
    $p = Start-Process -FilePath $Py -ArgumentList (Join-Args $PyArgs) -WorkingDirectory $Repo -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $StdOut -RedirectStandardError $err
    if ((Get-Item $err).Length -eq 0) { Remove-Item $err }
    return $p.ExitCode
}
function Test-Online {
    try { Invoke-WebRequest -Uri "https://api.github.com" -Method Head -TimeoutSec 5 -UseBasicParsing | Out-Null; return $true }
    catch { return ($null -ne $_.Exception.Response) }
}

if ($DryRun) { Write-Step "DRY RUN on the training panel. Not an official run." }

# 1. The checkout is the freeze tag, unchanged.
$head = (git rev-parse HEAD).Trim()
$dirty = git status --porcelain --untracked-files=no
Write-Step "HEAD $head"
if ($head -ne $Tag -or $dirty) { Stop-Run "the checkout is not the freeze tag or has changes" }

$code = Invoke-Py @("--version") (Join-Path $Out "versions.txt")
$code = Invoke-Py @("-m", "pip", "freeze") (Join-Path $Out "pip_freeze.txt")
Write-Step "python and package versions written"

# 2. Data. Official run: download after 00:05 UTC on Dec 7. Dry run: cut the training panel.
New-Item -ItemType Directory -Force "$DataDir/panel", "$DataDir/period" | Out-Null
function Build-Data([bool]$Overwrite) {
    if ($DryRun) {
        $split = "import pandas as pd; d = pd.read_parquet('data/train_1h.parquet'); c = pd.Timestamp('2026-08-28 15:00', tz='UTC'); " +
            "d[d['timestamp'] < c].to_parquet('$Panel', index=False); d[d['timestamp'] >= c].to_parquet('$Period', index=False)"
        $code = Invoke-Py @("-c", $split) (Join-Path $Out "build.txt")
        Write-Step "dry-run files cut from data/train_1h.parquet, exit $code"
        return (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm")
    }
    $ow = @(); if ($Overwrite) { $ow = @("--overwrite") }
    $suffix = ""; if ($Overwrite) { $suffix = "_rebuild" }
    $code = Invoke-Py (@("-m", "data.build_dataset", "--start", "2025-01-01T00:00", "--end", "2026-11-22T00:00", "--holdout-frac", "0",
        "--out-dir", "$DataDir/panel") + $ow) (Join-Path $Out "build_panel$suffix.txt")
    Write-Step "panel built, exit $code"
    $asOf = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm")
    $code = Invoke-Py (@("-m", "data.build_dataset", "--start", "2026-11-22T00:00", "--end", "2026-12-07T00:00", "--holdout-frac", "0",
        "--out-dir", "$DataDir/period") + $ow) (Join-Path $Out "build_period$suffix.txt")
    Write-Step "period built, exit $code, download time $asOf UTC"
    return $asOf
}

if (-not $DryRun) {
    $earliest = New-Object DateTime 2026, 12, 7, 0, 5, 0, ([DateTimeKind]::Utc)
    if ((Get-Date).ToUniversalTime() -lt $earliest) { Stop-Run "too early, the download starts after 00:05 UTC on Dec 7" }
    if (-not (Test-Online)) { Stop-Run "no network for the download" }
}

$bars = "import sys, pandas as pd; [print(f, pd.read_parquet(f).groupby('symbol')['timestamp'].agg(['min', 'max', 'count']), sep='\n') for f in sys.argv[1:]]"
$expect = "import sys, pandas as pd; ok = True" +
    "`nfor f, first, last, n in ((sys.argv[1], sys.argv[3], sys.argv[4], int(sys.argv[5])), (sys.argv[2], sys.argv[6], sys.argv[7], int(sys.argv[8]))):" +
    "`n    g = pd.read_parquet(f).groupby('symbol')['timestamp'].agg(['min', 'max', 'count'])" +
    "`n    bad = g[(g['min'] != pd.Timestamp(first, tz='UTC')) | (g['max'] != pd.Timestamp(last, tz='UTC')) | (g['count'] != n)]" +
    "`n    print(f, 'symbols', len(g), 'expected', first, '-', last, n, 'bars each:', 'OK' if len(g) == 20 and bad.empty else 'DIFFERS')" +
    "`n    ok = ok and len(g) == 20 and bad.empty" +
    "`n    print(bad.to_string()) if not bad.empty else None" +
    "`nprint('BARS OK' if ok else 'BARS DIFFER')"
$quality = "import sys, pandas as pd; from src.schema import enforce_schema; from src.quality import audit_dataset; " +
    "[print(f, audit_dataset(enforce_schema(pd.read_parquet(f))), sep='\n') for f in sys.argv[1:]]"

function Test-Data([string]$asOf, [string]$suffix) {
    $c = Invoke-Py @("-m", "src.contrib.yousof", "--continuation", $Panel, $Period, "--as-of", $asOf, "--end", $PeriodEnd) (Join-Path $Out "continuation$suffix.txt")
    Write-Step "continuation check exit $c"
    $b = Invoke-Py @("-c", $bars, $Panel, $Period) (Join-Path $Out "bars$suffix.txt")
    $e = Invoke-Py @("-c", $expect, $Panel, $Period, $PanelFirst, $PanelLast, "$PanelBars", $PeriodFirst, $PeriodLast, "$PeriodBars") (Join-Path $Out "bars_expected$suffix.txt")
    $q = Invoke-Py @("-c", $quality, $Panel, $Period) (Join-Path $Out "quality$suffix.txt")
    Write-Step "bars exit $b, expected-bars exit $e, quality exit $q"
    Get-FileHash -Algorithm SHA256 $Panel, $Period |
        ForEach-Object { "{0}  {1}" -f $_.Hash.ToLower(), (Resolve-Path -Relative $_.Path) } |
        Set-Content -Path (Join-Path $Out "data_sha256$suffix.txt") -Encoding ascii
    Write-Step "data hashes written"
    Write-Host ""
    Write-Host "----- continuation -----"; Get-Content (Join-Path $Out "continuation$suffix.txt")
    Write-Host "----- bars -----"; Get-Content (Join-Path $Out "bars_expected$suffix.txt")
    Write-Host "----- data quality (dqs must be >= 80) -----"; Get-Content (Join-Path $Out "quality$suffix.txt")
    Write-Host ""
}

$asOf = Build-Data $false
Test-Data $asOf ""

# 3. Decision (RULES step 2). Continue only on "no problems", BARS OK and DQS >= 80.
$rebuilt = $false
while ($true) {
    if ($AutoContinue) { $answer = "c" }
    else {
        $prompt = "c = continue, s = stop"
        if (-not $DryRun -and -not $rebuilt) { $prompt = "c = continue, r = build both files again once with --overwrite, s = stop" }
        $answer = Read-Host $prompt
    }
    if ($answer -eq "c") { break }
    if ($answer -eq "s") { Stop-Run "stopped after the data checks" }
    if ($answer -eq "r" -and -not $DryRun -and -not $rebuilt) {
        $rebuilt = $true
        Write-Step "building both files again, once"
        $asOf = Build-Data $true
        Test-Data $asOf "_rebuild"
    }
}
Write-Step "data accepted"

# 4. Network off, then the freeze check.
if ($NoNetworkWait) { Write-Step "network wait skipped (dry-run test)" }
else {
    Write-Host "Waiting for the network to go off. Switch Wi-Fi off now (and unplug any cable)."
    $off = 0
    while ($off -lt 3) {
        if (Test-Online) { $off = 0; Write-Host ("{0:HH:mm:ss}  still online" -f (Get-Date)) } else { $off++ }
        Start-Sleep -Seconds 5
    }
    Write-Step "network off, starting"
}

$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Out "freeze_check.txt")
Write-Step "freeze check exit $code"
if ($code -ne 0) { Stop-Run "freeze check failed" }
Write-Step "strategy files were read before the holdout run; the freeze check shows they are unchanged"

# 5. Every strategy once (RULES step 4).
foreach ($s in $Strategies) {
    $t0 = Get-Date
    Write-Step "start $s"
    $code = Invoke-Py @("-m", "src.audit", "strategies/$s.py", "--data", $Panel, "--holdout", $Period,
        "--n-random-cuts", "60", "--log", $LogFile) (Join-Path $Out "reports\$s.txt")
    Write-Step ([string]::Format([Globalization.CultureInfo]::InvariantCulture, "done  {0}  exit {1}  {2:F1} min", $s, $code, ((Get-Date) - $t0).TotalMinutes))
}

$reports = $Strategies | ForEach-Object { "runs/$RunName/reports/$_.txt" }
$code = Invoke-Py (@("-m", "src.contrib.yousof", "--data", $Panel, "--holdout", $Period) + $reports) (Join-Path $Out "tables.md")
Write-Step "tables exit $code"

# 6. Closing checks, beyond the protocol: freeze and data hashes again, the log as strict JSON.
$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Out "freeze_check_after.txt")
Write-Step "freeze check after the run exit $code"
Get-FileHash -Algorithm SHA256 $Panel, $Period |
    ForEach-Object { "{0}  {1}" -f $_.Hash.ToLower(), (Resolve-Path -Relative $_.Path) } |
    Set-Content -Path (Join-Path $Out "data_sha256_after.txt") -Encoding ascii
$hashFile = "data_sha256.txt"; if ($rebuilt) { $hashFile = "data_sha256_rebuild.txt" }
$same = (Get-Content (Join-Path $Out $hashFile) -Raw) -eq (Get-Content (Join-Path $Out "data_sha256_after.txt") -Raw)
Write-Step "data hashes after the run match: $same"
Copy-Item $LogFile (Join-Path $Out "log.jsonl")
$code = Invoke-Py @("-c", "import json, sys; n = [json.loads(l, parse_constant=lambda c: 1 / 0) for l in open(sys.argv[1], encoding='utf-8')]; print(len(n), 'records, strict JSON ok')", $LogFile) (Join-Path $Out "log_check.txt")
Write-Step "log.jsonl strict JSON check exit $code"

Write-Step "ALL DONE. Wi-Fi can go back on."
[Oqs.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
if (-not $AutoContinue) { Read-Host "Press Enter to close" }
