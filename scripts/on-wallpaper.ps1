# Invoked by YASB after wallpaper changes. Unmapped images use defaultTheme.
param([Parameter(Mandatory)][string]$Image)
$root = Join-Path $env:USERPROFILE '.config'
$cfg = Get-Content (Join-Path $root 'okinami\settings.json') -Raw | ConvertFrom-Json
$map = Get-Content (Join-Path $root 'okinami\wallpaper-themes.json') -Raw | ConvertFrom-Json -AsHashtable
$theme = [string]$cfg.defaultTheme
$file = [IO.Path]::GetFileName($Image)
$stem = [IO.Path]::GetFileNameWithoutExtension($Image)
if ($map.ContainsKey($file)) { $theme = [string]$map[$file] }
elseif ($map.ContainsKey($stem)) { $theme = [string]$map[$stem] }
& (Join-Path $root 'yasb\theme_switcher.ps1') set $theme
Set-Content (Join-Path $root 'okinami\last-wallpaper.txt') $Image
Set-Content (Join-Path $root 'okinami\last-theme.txt') $theme
