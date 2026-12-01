# Kotofetch requires %APPDATA%\kotofetch on Windows.
# A directory junction makes .config\kotofetch the single source of truth.
[CmdletBinding()]
param([switch]$ReplaceExisting)
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE '.config'
$source=Join-Path $root 'kotofetch'
$target=Join-Path $env:APPDATA 'kotofetch'
if(-not(Test-Path $source)){throw "Missing Kotofetch config: $source"}
if(Test-Path $target){
    $item=Get-Item $target -Force
    if($item.Attributes -band [IO.FileAttributes]::ReparsePoint){
        if($item.Target -and ([string]$item.Target -match [regex]::Escape($source))){Write-Host 'Kotofetch configuration already linked.';return}
    }
    if(-not $ReplaceExisting){Write-Warning "Native Kotofetch directory exists: $target. Leaving it intact. To centralise it, rerun with -ReplaceExisting.";return}
    $backupRoot=Join-Path $root 'okinami\backups'
    New-Item $backupRoot -ItemType Directory -Force | Out-Null
    $backup=Join-Path $backupRoot ('kotofetch-native-'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
    Copy-Item $target $backup -Recurse -Force
    Remove-Item $target -Recurse -Force
}
New-Item -ItemType Junction -Path $target -Target $source -Force | Out-Null
Write-Host "[Okinami] Kotofetch now reads $source via an AppData junction."
