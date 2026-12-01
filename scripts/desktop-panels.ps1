# Match first Okinami video with three separate, borderless-focus Windows Terminal windows.
[CmdletBinding()]
param([ValidateSet('all','clock','cava','quote')][string]$Only='all')
$root = Join-Path $env:USERPROFILE '.config'
$settingsFile = Join-Path $root 'okinami\terminal\panels.json'
if(-not (Test-Path $settingsFile)){ throw "Missing panel layout: $settingsFile" }
if(-not (Get-Command wt.exe -ErrorAction SilentlyContinue)){ Write-Warning 'Windows Terminal missing; install Microsoft.WindowsTerminal.'; return }
$layout = Get-Content $settingsFile -Raw | ConvertFrom-Json
$screenW=3440; $screenH=1440
try {
    Add-Type -AssemblyName System.Windows.Forms
    $bounds=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $screenW=$bounds.Width; $screenH=$bounds.Height
} catch { Write-Warning 'Display detection failed; using 3440x1440.' }
foreach($p in $layout.panels){
    if($Only -ne 'all' -and $Only -ne $p.id){continue}
    $x=[int]($p.x * $screenW); $y=[int]($p.y * $screenH)
    $size=([string]$p.columns)+','+([string]$p.rows)
    $position=([string]$x)+','+([string]$y)
    Write-Host "Starting $($p.profile) at $position ($size chars)"
    # -w new forces three independent windows. -f hides window tab/title chrome.
    # No global Windows Terminal defaults are changed by this command.
    if($layout.focusMode){
        & wt.exe -w new -f --pos $position --size $size new-tab --profile ([string]$p.profile)
    } else {
        & wt.exe -w new --pos $position --size $size new-tab --profile ([string]$p.profile)
    }
    Start-Sleep -Milliseconds 450
}
