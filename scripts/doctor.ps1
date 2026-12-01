# Okinami installation health check. Non-destructive.
$root=Join-Path $env:USERPROFILE '.config'
$env:Path=(Join-Path $root 'okinami\bin')+';'+(Join-Path $env:USERPROFILE '.cargo\bin')+';'+$env:Path
Write-Host 'OKINAMI DOCTOR' -ForegroundColor Cyan
$paths=@(
    'yasb\config.yaml',
    'yasb\styles.css',
    'yasb\theme_switcher.ps1',
    'komorebi\komorebi.json',
    'whkdrc',
    'tacky-borders\config.yaml',
    'cava\config',
    'clock-rs\conf.toml',
    'kotofetch\config.toml',
    'okinami\settings.json',
    'okinami\wallpaper-themes.json',
    'okinami\terminal\panels.json',
    'okinami\terminal\profiles.json',
    'okinami\scripts\desktop-panels.ps1',
    'okinami\scripts\install-cli.ps1'
)
foreach($relative in $paths){
    $exists=Test-Path (Join-Path $root $relative)
    Write-Host ('{0,-50} {1}' -f $relative,$(if($exists){'OK'}else{'MISSING'}))
}
$commands=@('pwsh','winget','yasb','komorebic','whkd','masir','wt.exe','cava','clock-rs')
foreach($name in $commands){
    $cmd=Get-Command $name -ErrorAction SilentlyContinue
    Write-Host ('{0,-50} {1}' -f $name,$(if($cmd){'AVAILABLE'}else{'NOT FOUND'}))
}
$portable=Join-Path $root 'okinami\bin\kotofetch.exe'
Write-Host ('{0,-50} {1}' -f 'Kotofetch portable',$(if(Test-Path $portable){'AVAILABLE'}else{'NOT FOUND'}))
$native=Join-Path $env:APPDATA 'kotofetch'
$link=Get-Item $native -ErrorAction SilentlyContinue
Write-Host ('{0,-50} {1}' -f 'Kotofetch native folder junction',$(if($link -and ($link.Attributes -band [IO.FileAttributes]::ReparsePoint)){'LINKED'}else{'NOT LINKED'}))
$shortcut=Join-Path ([Environment]::GetFolderPath('Startup')) 'Okinami Desktop.lnk'
Write-Host ('{0,-50} {1}' -f 'Startup shortcut',$(if(Test-Path $shortcut){'PRESENT'}else{'DISABLED'}))
$yaml=Join-Path $root 'yasb\config.yaml'
if(Test-Path $yaml){
    $content=Get-Content $yaml -Raw
    if($content -match '__WALLPAPER_'){ Write-Warning 'YASB placeholder markers remain; rerun setup.' }
}
try{
    Add-Type -AssemblyName System.Windows.Forms
    $display=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    Write-Host ('{0,-50} {1}' -f 'Primary display',("$($display.Width)x$($display.Height)"))
}catch{Write-Warning 'Could not detect primary monitor.'}
Write-Host 'See docs/TERMINAL.md for fixes to missing CLI tools or profiles.'
