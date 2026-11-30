# Stop desktop additions without deleting configuration.
if (Get-Command komorebic -ErrorAction SilentlyContinue) {
    try { & komorebic stop --whkd --masir } catch { Write-Warning "Komorebi: $_" }
}
Get-Process yasb,tacky-borders -ErrorAction SilentlyContinue | Stop-Process -ErrorAction SilentlyContinue
Write-Host 'Desktop components stopped. Startup remains enabled.'
