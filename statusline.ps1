# Claude Code status line: records plan rate-limit % to plan-usage.json and prints a short status.
$raw = [Console]::In.ReadToEnd()
try { $d = $raw | ConvertFrom-Json } catch { exit 0 }
$rl = $d.rate_limits
$out = Join-Path $PSScriptRoot "plan-usage.json"
if ($rl) {
  $snap = [ordered]@{ updatedAt = (Get-Date).ToUniversalTime().ToString("o") }
  foreach ($k in "five_hour","seven_day") {
    $w = $rl.$k
    if ($w -and $null -ne $w.used_percentage) {
      $snap[$k] = [ordered]@{ pct = [double]$w.used_percentage; resetsAt = $w.resets_at }
    }
  }
  if ($snap.Count -gt 1) {
    try { $tmp = "$out.tmp"; [IO.File]::WriteAllText($tmp, ($snap | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false)); Move-Item -Force $tmp $out } catch {}
  }
}
$parts = @()
if ($rl.five_hour -and $null -ne $rl.five_hour.used_percentage) { $parts += ("5h {0:N0}%" -f $rl.five_hour.used_percentage) }
if ($rl.seven_day -and $null -ne $rl.seven_day.used_percentage) { $parts += ("wk {0:N0}%" -f $rl.seven_day.used_percentage) }
if ($parts.Count) { Write-Output ($parts -join " | ") } else { Write-Output "" }
