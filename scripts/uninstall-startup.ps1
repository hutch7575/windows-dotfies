# Disable auto-start only. Preserve original backups and configs.
$link = Join-Path ([Environment]::GetFolderPath('Startup')) 'Okinami Desktop.lnk'
if (Test-Path $link) { Remove-Item $link -Force }
Write-Host 'Okinami startup entry removed.'
