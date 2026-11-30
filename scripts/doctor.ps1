# Quick health check.
$root = Join-Path $env:USERPROFILE '.config'
@('yasb\config.yaml','yasb\styles.css','komorebi\komorebi.json','whkdrc',
  'okinami\settings.json','okinami\wallpaper-themes.json') | ForEach-Object {
  $p = Join-Path $root $_
  Write-Host ('{0,-38} {1}' -f $_, $(if(Test-Path $p){'OK'}else{'MISSING'}))
}
@('pwsh','winget','yasb','komorebic','whkd') | ForEach-Object {
  Write-Host ('{0,-38} {1}' -f $_, $(if(Get-Command $_ -ErrorAction SilentlyContinue){'ON PATH'}else{'NOT FOUND'}))
}
