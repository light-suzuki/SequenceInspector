function Get-InspectorServer($State) {
  if ($State.root -ne $PSScriptRoot) { return }
  if (!$State.pid -or !$State.startedUtc -or !$State.executable) { return }
  $process = Get-Process -Id $State.pid -ErrorAction SilentlyContinue
  if ($process -and $process.Path -eq $State.executable -and
      $process.StartTime.ToUniversalTime().Ticks.ToString() -eq $State.startedUtc) {
    return $process
  }
}
