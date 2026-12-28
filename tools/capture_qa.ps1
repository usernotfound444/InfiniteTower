param(
    [Parameter(Mandatory=$true)][string]$Executable,
    [Parameter(Mandatory=$true)][string]$OutputDirectory,
    [string]$LogDirectory = "build"
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $OutputDirectory,$LogDirectory | Out-Null
$OutputDirectory = (Resolve-Path $OutputDirectory).Path
$LogDirectory = (Resolve-Path $LogDirectory).Path
$arguments = '-- --qa-capture --capture-dir="' + $OutputDirectory + '"'
$process = Start-Process -FilePath (Resolve-Path $Executable).Path -ArgumentList $arguments -PassThru -RedirectStandardOutput (Join-Path $LogDirectory "qa-output.log") -RedirectStandardError (Join-Path $LogDirectory "qa-errors.log")
$handle = $process.Handle
$timer = [Diagnostics.Stopwatch]::StartNew()
$peakWorking = 0L
$peakPrivate = 0L
while (-not $process.HasExited) {
    $process.Refresh()
    try {
        $peakWorking = [Math]::Max($peakWorking, $process.WorkingSet64)
        $peakPrivate = [Math]::Max($peakPrivate, $process.PrivateMemorySize64)
    } catch [System.InvalidOperationException] {}
    if ($timer.Elapsed.TotalSeconds -gt 120) {
        Stop-Process -Id $process.Id -Force
        throw "QA capture timed out"
    }
    Start-Sleep -Milliseconds 150
}
$process.WaitForExit()
$timer.Stop()
$metrics = @{
    seconds = [Math]::Round($timer.Elapsed.TotalSeconds,2)
    peak_working_set_mib = [Math]::Round($peakWorking / 1MB,1)
    peak_private_mib = [Math]::Round($peakPrivate / 1MB,1)
    exit_code = $process.ExitCode
}
$metrics | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $OutputDirectory "metrics.json")
Get-Content (Join-Path $LogDirectory "qa-output.log"),(Join-Path $LogDirectory "qa-errors.log")
$metrics | ConvertTo-Json
if ($process.ExitCode -ne 0) { exit $process.ExitCode }
