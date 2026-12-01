# Interactive Okinami installer menu; configuration remains in %USERPROFILE%\.config.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$SourceRoot,[switch]$NonInteractive,[ValidateSet('full','minimal','config')][string]$Preset='full')
$ErrorActionPreference='Stop'
if ($PSVersionTable.PSVersion.Major -lt 7 -or -not $IsWindows) { throw 'Run with PowerShell 7 on Windows 11.' }
$choice=[ordered]@{ WindowManager=$true; Borders=$true; Windhawk=$true; ZenBrowser=$false; CliTools=$true; PanelsOnStartup=$true; AutoStartup=$true; ReplaceConfigs=$true; SkipApps=$false; SkipRestart=$false }
function Use-Preset([string]$Name) {
    # Reset the preset every time, even if another preset was used previously.
    $choice.WindowManager=$true
    $choice.Borders=$true
    $choice.Windhawk=$true
    $choice.ZenBrowser=$false
    $choice.CliTools=$true
    $choice.PanelsOnStartup=$true
    $choice.AutoStartup=$true
    $choice.ReplaceConfigs=$true
    $choice.SkipApps=$false
    $choice.SkipRestart=$false
    switch ($Name) {
        'minimal' { $choice.WindowManager=$false; $choice.Borders=$false; $choice.Windhawk=$false; $choice.ZenBrowser=$false; $choice.CliTools=$false; $choice.PanelsOnStartup=$false }
        'config' { $choice.SkipApps=$true; $choice.PanelsOnStartup=$false }
        'full' { }
    }
}
Use-Preset $Preset
function Toggle([string]$Key) { $choice[$Key] = -not [bool]$choice[$Key] }
function Show-Menu {
    Clear-Host
    Write-Host '  OKINAMI - WINDOWS DESKTOP SETUP' -ForegroundColor Cyan
    Write-Host '  Source: hutch7575/windows-dotfies | Target: %USERPROFILE%\.config'
    Write-Host ''
    $items=@(
        @('1','Komorebi + whkd + masir','WindowManager'),
        @('2','Tacky Borders','Borders'),
        @('3','Windhawk application (no mods applied)','Windhawk'),
        @('4','Cava, clock-rs, kotofetch CLI programs','CliTools'),
        @('5','Open three video-style terminal panels at login','PanelsOnStartup'),
        @('6','Start selected components with Windows','AutoStartup'),
        @('7','Replace existing managed config files (with backups)','ReplaceConfigs'),
        @('8','Install/repair applications','SkipApps'),
        @('9','Offer Windows restart at end','SkipRestart'),
        @('0','Zen Browser (visible in demo; does not replace Helium)','ZenBrowser')
    )
    foreach($item in $items){
        $on=[bool]$choice[$item[2]]
        if($item[2] -in @('SkipApps','SkipRestart')) { $on = -not $on }
        $state= if($on){'ON '}else{'OFF'}
        Write-Host ('  [{0}] [{1}] {2}' -f $item[0],$state,$item[1])
    }
    Write-Host ''
    Write-Host '  F = Full demo  M = Minimal YASB  C = Config-only  D = Diagnostics'
    Write-Host '  I = Install with current choices          Q = Quit'
    Write-Host ''
}
if(-not $NonInteractive){
    while($true){
        Show-Menu
        $key=(Read-Host 'Choose an option').Trim().ToUpperInvariant()
        switch($key){
            '1' { Toggle 'WindowManager' }
            '2' { Toggle 'Borders' }
            '3' { Toggle 'Windhawk' }
            '4' { Toggle 'CliTools'; if(-not $choice.CliTools){$choice.PanelsOnStartup=$false} }
            '5' { Toggle 'PanelsOnStartup'; if($choice.PanelsOnStartup){$choice.CliTools=$true} }
            '6' { Toggle 'AutoStartup' }
            '7' { Toggle 'ReplaceConfigs' }
            '8' { Toggle 'SkipApps' }
            '9' { Toggle 'SkipRestart' }
            '0' { Toggle 'ZenBrowser' }
            'F' { Use-Preset 'full' }
            'M' { Use-Preset 'minimal' }
            'C' { Use-Preset 'config' }
            'D' {
                $doctor=Join-Path $env:USERPROFILE '.config\okinami\scripts\doctor.ps1'
                if(Test-Path $doctor){& $doctor}else{Write-Warning 'No installed configuration yet.'}
                Read-Host 'Press Enter to return' | Out-Null
            }
            'Q' { Write-Host 'No changes made.'; return }
            'I' { break }
            default { continue }
        }
        if($key -eq 'I'){break}
    }
}
if($choice.PanelsOnStartup -and -not $choice.CliTools){throw 'Terminal panels require CLI tools.'}
Write-Host ''
Write-Host 'Chosen components:' -ForegroundColor Cyan
$choice.GetEnumerator() | ForEach-Object { Write-Host ("  {0}: {1}" -f $_.Key,$_.Value) }
if(-not $NonInteractive){
    $answer=Read-Host 'Apply these settings? [y/N]'
    if($answer -notmatch '^(y|yes)$'){Write-Host 'Cancelled; no changes made.';return}
}
$parameters=@{
    SourceRoot=$SourceRoot
    WindowManager=[bool]$choice.WindowManager
    Borders=[bool]$choice.Borders
    Windhawk=[bool]$choice.Windhawk
    ZenBrowser=[bool]$choice.ZenBrowser
    CliTools=[bool]$choice.CliTools
    PanelsOnStartup=[bool]$choice.PanelsOnStartup
    AutoStartup=[bool]$choice.AutoStartup
    ReplaceConfigs=[bool]$choice.ReplaceConfigs
    SkipApps=[bool]$choice.SkipApps
    SkipRestart=[bool]$choice.SkipRestart
}
& (Join-Path $SourceRoot 'scripts\setup.ps1') @parameters
