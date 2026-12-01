# Merge three project-owned profiles into Windows Terminal without replacing other profiles.
[CmdletBinding()]
param([switch]$Remove)
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE '.config'
$nativeCandidates=@(
    (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
    (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json'),
    (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json')
)
$settingsPath=$nativeCandidates | Where-Object {Test-Path $_} | Select-Object -First 1
if(-not $settingsPath){
    # Fresh packaged Windows Terminal: the settings folder may not exist until first launch.
    $base=Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'
    if(-not(Test-Path (Split-Path $base -Parent))){Write-Warning 'Windows Terminal settings not found. Launch Terminal once, then rerun this script.';return}
    New-Item $base -ItemType Directory -Force | Out-Null
    $settingsPath=Join-Path $base 'settings.json'
    Set-Content $settingsPath '{"profiles":{"list":[]}}' -Encoding utf8
}
try{$settings=Get-Content $settingsPath -Raw | ConvertFrom-Json -AsHashtable}
catch{Write-Warning "Cannot parse native Windows Terminal settings (JSONC/custom syntax). Not overwriting: $settingsPath";return}
if(-not $settings.ContainsKey('profiles') -or $settings['profiles'] -isnot [System.Collections.IDictionary]){
    $settings['profiles']=@{list=@()}
}
if(-not $settings['profiles'].Contains('list')){$settings['profiles']['list']=@()}
$templates=(Get-Content (Join-Path $root 'okinami\terminal\profiles.json') -Raw | ConvertFrom-Json -AsHashtable).profiles
$runner=Join-Path $root 'okinami\scripts\run-panel.ps1'
$names=@($templates | ForEach-Object {$_.name})
$kept=@($settings['profiles']['list'] | Where-Object { $_.name -notin $names })
if(-not $Remove){
    foreach($profile in $templates){
        $profile['commandline']=$profile['commandline'].Replace('__RUN_PANEL__',$runner)
    }
    $settings['profiles']['list']=$kept+@($templates)
} else {
    $settings['profiles']['list']=$kept
}
$backups=Join-Path $root 'okinami\backups'
New-Item $backups -ItemType Directory -Force | Out-Null
Copy-Item $settingsPath (Join-Path $backups ('terminal-profiles-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.json')) -Force
$temporary="$settingsPath.okinami.tmp"
$settings | ConvertTo-Json -Depth 100 | Set-Content $temporary -Encoding utf8
Move-Item $temporary $settingsPath -Force
Write-Host ("[Okinami] Windows Terminal profiles " + $(if($Remove){'removed'}else{'merged'}) + ". Native settings: $settingsPath")
