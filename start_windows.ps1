[CmdletBinding()]
param([switch]$NoBrowser)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$runtime = Join-Path $root ".runtime"
New-Item -ItemType Directory -Force $runtime | Out-Null
. (Join-Path $root 'server_state.ps1')
$stateFile = Join-Path $runtime 'run.json'
$lock = [IO.File]::Open((Join-Path $runtime 'server.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
  if (Test-Path -LiteralPath $stateFile) {
    $state = Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json
    if (Get-InspectorServer $state) {
      $url = "http://127.0.0.1:$($state.port)/"
      if (-not $NoBrowser) { Start-Process $url }
      Write-Host "Sequence Inspector: $url"
      return
    }
  }

  # Track the interpreter that owns the socket, not the py.exe launcher.
  $python = if (Get-Command py.exe -ErrorAction SilentlyContinue) {
    py.exe -3 -c 'import sys; print(sys.executable)'
  } else {
    python.exe -c 'import sys; print(sys.executable)'
  }
  if (!$python -or !(Test-Path -LiteralPath $python)) { throw "Python 3 was not found." }

  $port = $null
  foreach ($candidate in 8765..8785) {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $candidate)
    try {
      $listener.Start()
      $port = $candidate
      break
    } catch {
      continue
    } finally {
      $listener.Stop()
    }
  }
  if (-not $port) { throw "No free localhost port was found in 8765-8785." }

  $stdout = Join-Path $runtime "server.log"
  $stderr = Join-Path $runtime "server.error.log"
  $process = Start-Process $python -ArgumentList "-m","http.server",$port,"--bind","127.0.0.1" -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
  try {
    $url = "http://127.0.0.1:$port/"
    $ready = $false
    foreach ($attempt in 1..20) {
      if ($process.HasExited) { break }
      try {
        $response = Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 2
        if ($response.StatusCode -eq 200 -and $response.Content -match '<title>Sequence Inspector</title>') { $ready = $true; break }
      } catch {
        Start-Sleep -Milliseconds 200
      }
    }
    if (-not $ready -or $process.HasExited) {
      throw "Sequence Inspector failed to start. See $stderr"
    }
    @{ pid = $process.Id; port = $port; url = $url; executable = $process.Path; root = $root
       startedUtc = $process.StartTime.ToUniversalTime().Ticks.ToString()
    } | ConvertTo-Json | Set-Content -LiteralPath $stateFile -Encoding UTF8
  } catch {
    if (!$process.HasExited) { Stop-Process -InputObject $process -ErrorAction SilentlyContinue }
    throw
  }
} finally {
  $lock.Dispose()
}
if (-not $NoBrowser) { Start-Process $url }
Write-Host "Sequence Inspector: $url"
Write-Host "Use stop_windows.ps1 to stop."
