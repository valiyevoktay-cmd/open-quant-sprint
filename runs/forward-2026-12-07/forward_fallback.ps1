# Fallback paths for the official forward run, Sprint 01 (RULES "The two official runs", Dec 7).
# Used only if run_forward.ps1 cannot finish on its own. It never replaces run_forward.ps1.
#
#   -Mode Resume -From <strategy>
#       The machine or the harness failed while strategies were running (RULES: "A run is repeated
#       only if the harness or the machine failed, and the log shows both runs"). Runs <strategy> and
#       every strategy after it in the usual order, with the network off, on the data files already
#       built. Any report of these strategies that is already there is kept as <name>.attempt1.txt.
#   -Mode Seam -FirstFullHour <yyyy-MM-ddTHH:00>
#       The period still does not start one hour after the panel ends after the one rebuild (RULES step
#       2). FirstFullHour is the first hour after the gap that every symbol has. As RULES and CHANGELOG
#       v1.10 say, the seam moves to the hour after it: the panel is built up to that hour and the period
#       from it. Checks them, waits for a decision and the network going off, then runs every strategy
#       once. Only before any strategy ran.
#   -Mode Close
#       Every strategy finished but the machine failed during the closing steps (tables, checks, log
#       copy). Runs only those steps on the accepted data. No strategy runs again.
#   -Mode Reset
#       The download itself failed (a build exited with an error or a file is missing), so no data
#       exists to accept or reject. Keeps the records of the attempt as runs\forward-2026-12-07-attemptN
#       and the partial data as data\forward-attemptN (nothing is deleted), so run_forward.ps1 can
#       start again. Only before any strategy ran.
#
#   Official:  powershell -ExecutionPolicy Bypass -File <this file> -Repo D:\oqs-forward -Mode Resume -From tanmay_flow
#              powershell -ExecutionPolicy Bypass -File <this file> -Repo D:\oqs-forward -Mode Seam -FirstFullHour 2026-11-22T02:00
#              powershell -ExecutionPolicy Bypass -File <this file> -Repo D:\oqs-forward -Mode Reset
#   Dry tests: add -DryRun and use D:\oqs-dryrun (training data only, nothing from the forward period).
#
# -AutoContinue, -NoNetworkWait and -Only exist only for testing the dry run; the official run refuses them.

param(
    [string]$Repo = "D:\oqs-forward",
    [ValidateSet("Resume", "Seam", "Reset", "Close")][string]$Mode,
    [string]$From = "",
    [string]$FirstFullHour = "",
    [switch]$DryRun,
    [switch]$AutoContinue,
    [switch]$NoNetworkWait,
    [string[]]$Only = @()
)

$ErrorActionPreference = "Stop"
$Py = "C:\Users\user\AppData\Local\Microsoft\WindowsApps\PythonSoftwareFoundation.Python.3.12_qbz5n2kfra8p0\python.exe"
$Tag = "186a4afc20ae06059aa9180238b9ad1d94d818a4"
$All = @("angelo_closeloc", "arhaan_contrarian", "arnav_carry", "baseline_flow", "hongyu_zhu_strategy",
    "janice_gradual_catchup", "janice_leadlag", "janice_slow_momentum", "leaky_example", "tanmay_flow", "template")

if (-not $Mode) { Write-Host "Give -Mode Resume, Seam, Close or Reset."; exit 1 }
if (-not $DryRun -and ($AutoContinue -or $NoNetworkWait -or $Only.Count -gt 0)) {
    Write-Host "-AutoContinue, -NoNetworkWait and -Only are for the dry run only."; exit 1
}

if ($DryRun) {
    $RunName = "dryrun-fallback-" + $Mode.ToLower()
    $DataDir = "data/dryrun"
    if ($Mode -eq "Seam") { $DataDir = "data/dryrun_seamtest" }
    if ($Mode -eq "Reset") { $DataDir = "data/dryrun_resettest" }
    if ($Mode -eq "Close") { $RunName = "dryrun-fallback-resume" }
    $PanelFirstText = "2025-01-01 00:00"
    $PeriodStartDefault = "2026-08-28T15:00"; $PeriodEnd = "2026-09-12T14:00"; $PeriodEndExcl = "2026-09-12T15:00"
} else {
    $RunName = "forward-2026-12-07"
    $DataDir = "data/forward"
    $PanelFirstText = "2025-01-01 00:00"
    $PeriodStartDefault = "2026-11-22T00:00"; $PeriodEnd = "2026-12-06T23:00"; $PeriodEndExcl = "2026-12-07T00:00"
}
$Panel = "$DataDir/panel/panel_1h.parquet"
$Period = "$DataDir/period/panel_1h.parquet"
$LogFile = "$DataDir/log.jsonl"
if ($DryRun -and ($Mode -eq "Resume" -or $Mode -eq "Close")) { $LogFile = "$DataDir/log_resume_test.jsonl" }

$env:PYTHONUTF8 = "1"
Set-Location $Repo
$Out = Join-Path $Repo "runs\$RunName"
New-Item -ItemType Directory -Force (Join-Path $Out "reports") | Out-Null
$Log = Join-Path $Out "run_log.txt"
function Write-Step($msg) { $line = "{0:yyyy-MM-dd HH:mm:ss}Z  {1}" -f (Get-Date).ToUniversalTime(), $msg; Write-Host $line; Add-Content -Path $Log -Value $line -Encoding ascii }
function Stop-Run($msg) { Write-Step "STOP: $msg"; if (-not $AutoContinue) { Read-Host "Press Enter to close" }; exit 1 }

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
function Wait-NetworkOff {
    if ($NoNetworkWait) { Write-Step "network wait skipped (dry-run test)"; return }
    Write-Host "Waiting for the network to go off. Switch Wi-Fi off now (and unplug any cable)."
    $off = 0
    while ($off -lt 3) {
        if (Test-Online) { $off = 0; Write-Host ("{0:HH:mm:ss}  still online" -f (Get-Date)) } else { $off++ }
        Start-Sleep -Seconds 5
    }
    Write-Step "network off, starting"
}
function Get-Hashes {
    Get-FileHash -Algorithm SHA256 $Panel, $Period |
        ForEach-Object { "{0}  {1}" -f $_.Hash.ToLower(), (Resolve-Path -Relative $_.Path) }
}
function Test-LogEmpty { return (-not (Test-Path $LogFile)) -or ((Get-Item $LogFile).Length -eq 0) }

# Every strategy runs with the command of RULES step 4, exactly as in run_forward.ps1.
function Invoke-Strategies([string[]]$list) {
    foreach ($s in $list) {
        $rep = Join-Path $Out "reports\$s.txt"
        if (Test-Path $rep) {
            $n = 1; while (Test-Path (Join-Path $Out "reports\$s.attempt$n.txt")) { $n++ }
            Rename-Item $rep "$s.attempt$n.txt"
            if (Test-Path "$rep.stderr") { Rename-Item "$rep.stderr" "$s.attempt$n.txt.stderr" }
            Write-Step "earlier report of $s kept as $s.attempt$n.txt (and its stderr, if any)"
        }
        $t0 = Get-Date
        Write-Step "start $s"
        $code = Invoke-Py @("-m", "src.audit", "strategies/$s.py", "--data", $Panel, "--holdout", $Period,
            "--n-random-cuts", "60", "--log", $LogFile) $rep
        Write-Step ([string]::Format([Globalization.CultureInfo]::InvariantCulture, "done  {0}  exit {1}  {2:F1} min", $s, $code, ((Get-Date) - $t0).TotalMinutes))
    }
}
function Close-Run([string[]]$tableList, [string]$hashFile) {
    $reports = $tableList | ForEach-Object { "runs/$RunName/reports/$_.txt" } | Where-Object { Test-Path (Join-Path $Repo $_) }
    $tab = Join-Path $Out "tables.md"
    if (Test-Path $tab) {
        $n = 1; while (Test-Path (Join-Path $Out "tables.attempt$n.md")) { $n++ }
        Rename-Item $tab "tables.attempt$n.md"; Write-Step "earlier tables kept as tables.attempt$n.md"
        if (Test-Path "$tab.stderr") { Rename-Item "$tab.stderr" "tables.attempt$n.md.stderr" }
    }
    $code = Invoke-Py (@("-m", "src.contrib.yousof", "--data", $Panel, "--holdout", $Period) + $reports) $tab
    Write-Step "tables exit $code"
    $code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Out "freeze_check_after_$RunTag.txt")
    Write-Step "freeze check after the run exit $code"
    Get-Hashes | Set-Content -Path (Join-Path $Out "data_sha256_after_$RunTag.txt") -Encoding ascii
    if ($hashFile -and (Test-Path (Join-Path $Out $hashFile))) {
        $same = (Get-Content (Join-Path $Out $hashFile) -Raw) -eq (Get-Content (Join-Path $Out "data_sha256_after_$RunTag.txt") -Raw)
        Write-Step "data hashes after the run match $hashFile`: $same"
    } else { Write-Step "no earlier hash file to compare with" }
    Copy-Item $LogFile (Join-Path $Out "log.jsonl") -Force
    $code = Invoke-Py @("-c", "import json, sys; n = [json.loads(l, parse_constant=lambda c: 1 / 0) for l in open(sys.argv[1], encoding='utf-8')]; print(len(n), 'records, strict JSON ok')", $LogFile) (Join-Path $Out "log_check_$RunTag.txt")
    Write-Step "log.jsonl strict JSON check exit $code"
    Write-Step "ALL DONE. Wi-Fi can go back on."
}
function Get-RunLog { if (Test-Path $Log) { return [string](Get-Content $Log -Raw) }; return "" }
# A strategy has started once run_log.txt has its "start" line. The audit writes its log.jsonl record
# only when it finishes, so an empty log.jsonl does not mean that no strategy has seen the period.
function Test-StrategyStarted { return ((Get-RunLog) -match '(?m)Z  start \w+\s*$') }
function Test-StrategyDone([string]$s) { return ((Get-RunLog) -match "(?m)Z  done  $s  exit") }
function Get-Recorded {
    if (Test-LogEmpty) { return @() }
    try {
        return @(Get-Content $LogFile -Encoding utf8 | Where-Object { $_.Trim() } |
            ForEach-Object { ($_ | ConvertFrom-Json).strategy -replace '\.py$', '' })
    } catch { Stop-Run "a line of $LogFile cannot be read as JSON (the machine may have failed while it was written); look at it before going on" }
}
# The hash file of the data that were accepted, from the last "data accepted" line of run_log.txt.
# No such line means no data were accepted, and nothing may run.
function Get-AcceptedHashFile {
    $acc = [regex]::Matches((Get-RunLog), '(?m)Z  data accepted([^\r\n]*)')
    if ($acc.Count -eq 0) { return "" }
    $last = $acc[$acc.Count - 1].Groups[1].Value
    if ($last -match '\((data_sha256_seam\d*\.txt)\)') { return $Matches[1] }
    if ((Get-RunLog) -match 'building both files again, once') { return "data_sha256_rebuild.txt" }
    return "data_sha256.txt"
}
# The exit code of the last line that matches a pattern, or $null.
function Get-LastExit([string]$pattern) {
    $m = [regex]::Matches((Get-RunLog), "(?m)Z  $pattern[^\r\n]*?exit (-?\d+)")
    if ($m.Count -eq 0) { return $null }
    return [int]$m[$m.Count - 1].Groups[1].Value
}
# Files of a repeated fallback step get a number, so nothing from an earlier attempt is overwritten.
$RunTag = $Mode.ToLower()
$k = 2
while ((Test-Path (Join-Path $Out "data_sha256_$RunTag.txt")) -or (Test-Path (Join-Path $Out "freeze_check_$RunTag.txt")) -or (Test-Path (Join-Path $Out "data_sha256_after_$RunTag.txt"))) { $RunTag = $Mode.ToLower() + $k; $k++ }

if ($DryRun) { Write-Step "DRY RUN of forward_fallback.ps1 -Mode $Mode on the training panel. Not an official run." }
else { Write-Step "forward_fallback.ps1 -Mode $Mode" }

# The checkout is the freeze tag, unchanged.
$head = (git rev-parse HEAD).Trim()
$dirty = git status --porcelain --untracked-files=no
Write-Step "HEAD $head"
if ($head -ne $Tag -or $dirty) { Stop-Run "the checkout is not the freeze tag or has changes" }

# ---------------------------------------------------------------------------------------------
if ($Mode -eq "Reset") {
    if (-not (Test-LogEmpty) -or (Test-StrategyStarted)) { Stop-Run "a strategy has already started; Reset is only for a failed download" }
    if ((Get-RunLog) -match '(?m)Z  data accepted') { Stop-Run "data were accepted in this attempt; Reset is only for a failed download" }
    if ((Get-RunLog) -match 'seam moved to') { Stop-Run "the seam was already moved; if that download failed, run -Mode Seam again" }
    $pe = Get-LastExit "panel built"; $qe = Get-LastExit "period built"
    $buildFailed = (($null -ne $pe) -and ($pe -ne 0)) -or (($null -ne $qe) -and ($qe -ne 0))
    $missing = (-not (Test-Path $Panel)) -or (-not (Test-Path $Period))
    if (-not $DryRun -and -not $buildFailed -and -not $missing) {
        Stop-Run "the last builds exited with 0 and both files exist: these are data, so only the rebuild of RULES step 2 applies"
    }
    Write-Step "last panel build exit $pe, last period build exit $qe, file missing: $missing"
    if (-not $AutoContinue) {
        $answer = Read-Host "Type yes to set this attempt's records and $DataDir aside"
        if ($answer -ne "yes") { Stop-Run "reset not confirmed" }
    }
    $n = 1; while (Test-Path (Join-Path $Repo "runs\$RunName-attempt$n")) { $n++ }
    $dataLeaf = Split-Path $DataDir -Leaf
    $m = 1; while (Test-Path (Join-Path (Split-Path $DataDir -Parent) "$dataLeaf-attempt$m")) { $m++ }
    Write-Step "records kept as runs\$RunName-attempt$n, $DataDir kept as $dataLeaf-attempt$m"
    [Oqs.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
    Set-Location $Repo
    # Data first: if this rename fails, nothing has moved and Reset can simply be run again.
    if (Test-Path $DataDir) { Rename-Item $DataDir "$dataLeaf-attempt$m" }
    Rename-Item (Join-Path $Repo "runs\$RunName") "$RunName-attempt$n"
    # The new attempt's run_log.txt starts with a pointer to this one; run_forward.ps1 appends to it.
    New-Item -ItemType Directory -Force $Out | Out-Null
    Write-Step "an earlier attempt failed in the download and was set aside: records in runs\$RunName-attempt$n, data in $DataDir-attempt$m"
    Write-Host "Done. Start run_forward.ps1 again when the network works."
    if (-not $AutoContinue) { Read-Host "Press Enter to close" }
    exit 0
}

# ---------------------------------------------------------------------------------------------
if ($Mode -eq "Resume" -or $Mode -eq "Close") {
    if ($Mode -eq "Close") { $list = @() }
    elseif ($Only.Count -gt 0) { $list = $Only }
    else {
        $i = [array]::IndexOf($All, $From)
        if ($i -lt 0) { Stop-Run "-From must be one of: $($All -join ', ')" }
        $list = $All[$i..($All.Count - 1)]
    }
    if (-not (Test-Path $Panel) -or -not (Test-Path $Period)) { Stop-Run "the data files are not there" }
    $accepted = Get-AcceptedHashFile
    if (-not $accepted) { Stop-Run "run_log.txt has no 'data accepted' line, so no data were accepted for this run" }
    if (-not (Test-Path (Join-Path $Out $accepted))) { Stop-Run "$accepted is missing" }
    # A strategy has finished if run_log.txt has its "done" line or log.jsonl has its record.
    $rec = Get-Recorded
    $finished = @($All | Where-Object { ($rec -contains $_) -or (Test-StrategyDone $_) })
    if ($Only.Count -eq 0) {
        $first = $All.Count; if ($list.Count -gt 0) { $first = [array]::IndexOf($All, $list[0]) }
        $notDone = @(); if ($first -gt 0) { $notDone = @($All[0..($first - 1)] | Where-Object { $finished -notcontains $_ }) }
        if ($notDone.Count -gt 0) { Stop-Run "these strategies have not finished yet; resume from the first of them: $($notDone -join ', ')" }
    }
    $again = @($list | Where-Object { $finished -contains $_ })
    if ($again.Count -gt 0) { Stop-Run "these strategies already finished and do not run again: $($again -join ', ')" }
    Get-Hashes | Set-Content -Path (Join-Path $Out "data_sha256_$RunTag.txt") -Encoding ascii
    $same = (Get-Content (Join-Path $Out $accepted) -Raw) -eq (Get-Content (Join-Path $Out "data_sha256_$RunTag.txt") -Raw)
    Write-Step "data hashes now match $accepted`: $same"
    if (-not $same) { Stop-Run "the data files differ from the accepted ones" }
    if ($list.Count -gt 0) {
        Write-Step ("resuming with " + ($list -join ", "))
        Wait-NetworkOff
        $code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Out "freeze_check_$RunTag.txt")
        Write-Step "freeze check exit $code"
        if ($code -ne 0) { Stop-Run "freeze check failed" }
        Invoke-Strategies $list
    } else { Write-Step "closing steps only, no strategy runs" }
    $tableList = $All; if ($Only.Count -gt 0) { $tableList = $list }
    Close-Run $tableList $accepted
    [Oqs.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
    if (-not $AutoContinue) { Read-Host "Press Enter to close" }
    exit 0
}

# ---------------------------------------------------------------------------------------------
# Seam
if (-not (Test-LogEmpty) -or (Test-StrategyStarted)) { Stop-Run "a strategy has already started; the seam can only move before any strategy runs" }
if ((Get-RunLog) -match '(?m)Z  data accepted') { Stop-Run "data were already accepted; there is no further download (use -Mode Resume)" }
if (-not $DryRun -and -not ((Get-RunLog) -match 'building both files again, once')) { Stop-Run "RULES step 2 moves the seam only if it is still wrong after the one rebuild (key r)" }
# A seam download that finished cannot be repeated (RULES step 2, no further download). One that failed can.
$sp = Get-LastExit "panel built up to the moved seam"; $sq = Get-LastExit "period built from the moved seam"
if (($sp -eq 0) -and ($sq -eq 0)) { Stop-Run "the files at the moved seam were already built; there is no further download" }
if ((Get-RunLog) -match 'dry-run files cut from data/train_1h.parquet at the moved seam, exit 0') { Stop-Run "the seam was already moved in this dry run" }
$Sfx = "_seam"; $k = 2
while ((Test-Path (Join-Path $Out "build_panel$Sfx.txt")) -or (Test-Path (Join-Path $Out "build$Sfx.txt")) -or (Test-Path (Join-Path $Out "continuation$Sfx.txt"))) { $Sfx = "_seam$k"; $k++ }
$RunTag = $Sfx.TrimStart("_")
if ($FirstFullHour -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:00$') { Stop-Run "-FirstFullHour must look like 2026-11-22T02:00" }
$FF = [datetime]::ParseExact($FirstFullHour, "yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
$H = $FF.AddHours(1)
$SeamHour = $H.ToString("yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
$P0 = [datetime]::ParseExact($PeriodStartDefault, "yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
$PE = [datetime]::ParseExact($PeriodEnd, "yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
if ($FF -lt $P0 -or $H -gt $PE) { Stop-Run "-FirstFullHour must not lie before $PeriodStartDefault, and the hour after it not after $PeriodEnd" }
$F0 = New-Object DateTime 2025, 1, 1, 0, 0, 0
$PanelLastText = $H.AddHours(-1).ToString("yyyy-MM-dd HH:mm", [Globalization.CultureInfo]::InvariantCulture)
$PanelBars = [int](($H - $F0).TotalHours)
$PeriodFirstText = $H.ToString("yyyy-MM-dd HH:mm", [Globalization.CultureInfo]::InvariantCulture)
$PeriodLastText = $PE.ToString("yyyy-MM-dd HH:mm", [Globalization.CultureInfo]::InvariantCulture)
$PeriodBars = [int](($PE - $H).TotalHours) + 1
Write-Step "first full hour after the gap $FirstFullHour UTC, seam moved to $SeamHour UTC: panel up to $PanelLastText ($PanelBars hours), period $PeriodFirstText to $PeriodLastText ($PeriodBars hours)"

if (-not $DryRun -and -not (Test-Online)) { Stop-Run "no network for the download" }
New-Item -ItemType Directory -Force "$DataDir/panel", "$DataDir/period" | Out-Null
if ($DryRun) {
    $split = "import pandas as pd; d = pd.read_parquet('data/train_1h.parquet'); c = pd.Timestamp('$($H.ToString("yyyy-MM-dd HH:mm", [Globalization.CultureInfo]::InvariantCulture))', tz='UTC'); " +
        "d[d['timestamp'] < c].to_parquet('$Panel', index=False); d[d['timestamp'] >= c].to_parquet('$Period', index=False)"
    $code = Invoke-Py @("-c", $split) (Join-Path $Out "build$Sfx.txt")
    Write-Step "dry-run files cut from data/train_1h.parquet at the moved seam, exit $code"
    if ($code -ne 0) { Stop-Run "the dry-run cut failed" }
    $asOf = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
} else {
    $code = Invoke-Py @("-m", "data.build_dataset", "--start", "2025-01-01T00:00", "--end", $SeamHour, "--holdout-frac", "0",
        "--out-dir", "$DataDir/panel", "--overwrite") (Join-Path $Out "build_panel$Sfx.txt")
    Write-Step "panel built up to the moved seam, exit $code"
    $pcode = $code
    $asOf = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm", [Globalization.CultureInfo]::InvariantCulture)
    $code = Invoke-Py @("-m", "data.build_dataset", "--start", $SeamHour, "--end", $PeriodEndExcl, "--holdout-frac", "0",
        "--out-dir", "$DataDir/period", "--overwrite") (Join-Path $Out "build_period$Sfx.txt")
    Write-Step "period built from the moved seam, exit $code, download time $asOf UTC"
    if ($pcode -ne 0 -or $code -ne 0) { Stop-Run "the download at the moved seam failed; this is not data. Run -Mode Seam again with the same -FirstFullHour when the network works" }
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

$c = Invoke-Py @("-m", "src.contrib.yousof", "--continuation", $Panel, $Period, "--as-of", $asOf, "--end", $PeriodEnd) (Join-Path $Out "continuation$Sfx.txt")
Write-Step "continuation check exit $c"
$b = Invoke-Py @("-c", $bars, $Panel, $Period) (Join-Path $Out "bars$Sfx.txt")
$e = Invoke-Py @("-c", $expect, $Panel, $Period, $PanelFirstText, $PanelLastText, "$PanelBars", $PeriodFirstText, $PeriodLastText, "$PeriodBars") (Join-Path $Out "bars_expected$Sfx.txt")
$q = Invoke-Py @("-c", $quality, $Panel, $Period) (Join-Path $Out "quality$Sfx.txt")
Write-Step "bars exit $b, expected-bars exit $e, quality exit $q"
Get-Hashes | Set-Content -Path (Join-Path $Out "data_sha256$Sfx.txt") -Encoding ascii
Write-Step "data hashes written"
Write-Host ""
Write-Host "----- continuation -----"; Get-Content (Join-Path $Out "continuation$Sfx.txt")
Write-Host "----- bars (the panel may differ where the builder dropped or filled the gap) -----"; Get-Content (Join-Path $Out "bars_expected$Sfx.txt")
Write-Host "----- data quality (dqs must be >= 80) -----"; Get-Content (Join-Path $Out "quality$Sfx.txt")
Write-Host ""

while ($true) {
    if ($AutoContinue) { $answer = "c" } else { $answer = Read-Host "c = continue, s = stop" }
    if ($answer -eq "c") { break }
    if ($answer -eq "s") { Stop-Run "stopped after the data checks at the moved seam" }
}
Write-Step "data accepted at the moved seam (data_sha256$Sfx.txt)"

Wait-NetworkOff
$code = Invoke-Py @("-m", "src.freeze", "check") (Join-Path $Out "freeze_check$Sfx.txt")
Write-Step "freeze check exit $code"
if ($code -ne 0) { Stop-Run "freeze check failed" }
Write-Step "strategy files were read before the holdout run; the freeze check shows they are unchanged"

$list = $All; if ($Only.Count -gt 0) { $list = $Only }
Invoke-Strategies $list
Close-Run $list "data_sha256$Sfx.txt"
[Oqs.Power]::SetThreadExecutionState([uint32]2147483648) | Out-Null
if (-not $AutoContinue) { Read-Host "Press Enter to close" }
