# Start all desktop components. Called once at sign-in.
$root = Join-Path $env:USERPROFILE '.config'
$env:KOMOREBI_CONFIG_HOME = Join-Path $root 'komorebi'
$env:WHKD_CONFIG_HOME = $root
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$settings = Get-Content (Join-Path $root 'okinami\settings.json') -Raw | ConvertFrom-Json
if ($settings.enableWindowManager -and (Get-Command komorebic -ErrorAction SilentlyContinue) -and -not (Get-Process komorebi -ErrorAction SilentlyContinue)) {
    try { & komorebic start --whkd --masir --config (Join-Path $root 'komorebi\komorebi.json') }
    catch { Write-Warning "Komorebi failed to start: $_" }
}
if (-not (Get-Process yasb -ErrorAction SilentlyContinue)) {
    $app = Get-Command yasb.exe -ErrorAction SilentlyContinue
    if (-not $app) { $app = Get-Command yasb -ErrorAction SilentlyContinue }
    if ($app) { Start-Process $app.Source -WindowStyle Hidden }
    else { Write-Warning 'YASB not on PATH. Reopen Terminal or install AmN.yasb.' }
}
$tacky = Join-Path $root 'tacky-borders\bin\tacky-borders.exe'
if ($settings.enableTackyBorders -and (Test-Path $tacky) -and -not (Get-Process tacky-borders -ErrorAction SilentlyContinue)) {
    Start-Process $tacky -WindowStyle Hidden
}
if ($settings.enableDesktopCliWidgets) {
    & (Join-Path $root 'okinami\scripts\desktop-panels.ps1')
}
