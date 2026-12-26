$ErrorActionPreference = "Stop"
$runtime = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) ".runtime"
$stateFile = Join-Path $runtime "run.json"
if (-not (Test-Path $stateFile)) {
  Write-Host "Sequence Inspector is not running."
  exit 0
}
. (Join-Path $PSScriptRoot 'server_state.ps1')
$lock = [IO.File]::Open((Join-Path $runtime 'server.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
  $state = Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json
  $process = Get-InspectorServer $state
  if ($process) {
    Stop-Process -InputObject $process
    if (!$process.WaitForExit(5000)) { throw "Server did not stop." }
    Write-Host "Sequence Inspector stopped."
  } else {
    Write-Warning "Stale or unverified server record. No process was stopped."
  }
  Remove-Item -LiteralPath $stateFile -Force
} finally {
  $lock.Dispose()
}
