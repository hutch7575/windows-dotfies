# Install Okinami into the current user's .config folder. Requires Windows + PowerShell 7.
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$SourceRoot,
  [bool]$WindowManager=$true,
  [bool]$Borders=$true,
  [bool]$Windhawk=$true,
  [bool]$ZenBrowser=$false,
  [bool]$CliTools=$true,
  [bool]$PanelsOnStartup=$true,
  [bool]$AutoStartup=$true,
  [bool]$ReplaceConfigs=$true,
  [switch]$SkipApps,
  [switch]$SkipRestart
)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows -or $PSVersionTable.PSVersion.Major -lt 7) { throw 'Requires Windows and PowerShell 7 (pwsh).' }
$root = Join-Path $env:USERPROFILE '.config'
$ok = Join-Path $root 'okinami'
$backup = Join-Path $ok ('backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item $backup -ItemType Directory -Force | Out-Null
function Backup([string]$path,[string]$relative) {
    if (-not (Test-Path -LiteralPath $path)) { return }
    $dest = Join-Path $backup $relative
    New-Item (Split-Path $dest -Parent) -ItemType Directory -Force | Out-Null
    Copy-Item -LiteralPath $path -Destination $dest -Force
}
function Copy-Config([string]$source,[string]$relative,[bool]$keepExisting=$false) {
    $src = Join-Path $SourceRoot $source
    $dst = Join-Path $root $relative
    if (($keepExisting -or -not $ReplaceConfigs) -and (Test-Path $dst)) { return }
    if (-not (Test-Path $src)) { throw "Missing source file: $source" }
    Backup $dst $relative
    New-Item (Split-Path $dst -Parent) -ItemType Directory -Force | Out-Null
    Copy-Item $src $dst -Force
}
Write-Host "[Okinami] Setting up $root" -ForegroundColor Cyan
@(
 @('config\yasb\config.yaml','yasb\config.yaml'),
 @('config\yasb\styles.css','yasb\styles.css'),
 @('config\yasb\theme_switcher.ps1','yasb\theme_switcher.ps1'),
 @('config\komorebi\komorebi.json','komorebi\komorebi.json'),
 @('config\whkdrc','whkdrc'),
 @('config\tacky-borders\config.yaml','tacky-borders\config.yaml'),
 @('config\okinami\terminal-schemes.json','okinami\terminal-schemes.json')
) | ForEach-Object { Copy-Config $_[0] $_[1] }
if($CliTools) {
    Copy-Config 'config\cava\config' 'cava\config'
    Copy-Config 'config\clock-rs\conf.toml' 'clock-rs\conf.toml'
    Copy-Config 'config\kotofetch\config.toml' 'kotofetch\config.toml'
    Copy-Config 'config\okinami\terminal\panels.json' 'okinami\terminal\panels.json'
    Copy-Config 'config\okinami\terminal\profiles.json' 'okinami\terminal\profiles.json'
}
Copy-Config 'config\okinami\settings.json' 'okinami\settings.json' $true
Copy-Config 'config\okinami\wallpaper-themes.json' 'okinami\wallpaper-themes.json' $true
$scripts = Join-Path $ok 'scripts'
New-Item $scripts -ItemType Directory -Force | Out-Null
Get-ChildItem (Join-Path $SourceRoot 'scripts') -Filter '*.ps1' -File | ForEach-Object {
    $dest = Join-Path $scripts $_.Name
    Backup $dest ('okinami\scripts\' + $_.Name)
    Copy-Item $_.FullName $dest -Force
}
$settings = Get-Content (Join-Path $ok 'settings.json') -Raw | ConvertFrom-Json
$settings.enableTackyBorders=[bool]$Borders
$settings.enableWindhawkInstallation=[bool]$Windhawk
$settings | Add-Member -NotePropertyName 'installZenBrowser' -NotePropertyValue ([bool]$ZenBrowser) -Force
$settings.enableDesktopCliWidgets=[bool]($CliTools -and $PanelsOnStartup)
$settings.startWithWindows=[bool]$AutoStartup
$settings | Add-Member -NotePropertyName 'enableWindowManager' -NotePropertyValue ([bool]$WindowManager) -Force
$settings | Add-Member -NotePropertyName 'installCLITools' -NotePropertyValue ([bool]$CliTools) -Force
$settings | ConvertTo-Json -Depth 32 | Set-Content (Join-Path $ok 'settings.json') -Encoding utf8
$wallpapers = [Environment]::ExpandEnvironmentVariables([string]$settings.wallpaperDirectory)
if (-not $wallpapers) { $wallpapers = Join-Path $env:USERPROFILE 'Pictures\Wallpapers' }
New-Item $wallpapers -ItemType Directory -Force | Out-Null
$width = 3440
try {
    Add-Type -AssemblyName System.Windows.Forms
    $width = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Width
} catch { Write-Warning 'Display query failed; assuming 3440 pixels.' }
$thumb = [int][Math]::Min(520,[Math]::Max(220,[Math]::Round($width / 8)))
if ("$($settings.wallpaperThumbnailWidth)" -match '^\d+$') { $thumb = [int]$settings.wallpaperThumbnailWidth }
$yasbPath = Join-Path $root 'yasb\config.yaml'
$yaml = Get-Content $yasbPath -Raw
$yaml = $yaml.Replace('__WALLPAPER_DIR__',$wallpapers.Replace("'","''"))
$yaml = $yaml.Replace('__WALLPAPER_THUMB_WIDTH__',[string]$thumb)
$yaml = $yaml.Replace('__WALLPAPER_HOOK__',(Join-Path $scripts 'on-wallpaper.ps1'))
Set-Content $yasbPath $yaml -Encoding utf8
$whkdPath = Join-Path $root 'whkdrc'
$hotkeys = (Get-Content $whkdPath -Raw).Replace('__LAUNCH_HELIUM__',(Join-Path $scripts 'launch-helium.ps1'))
Set-Content $whkdPath $hotkeys -Encoding utf8
$env:KOMOREBI_CONFIG_HOME = Join-Path $root 'komorebi'
$env:WHKD_CONFIG_HOME = $root
[Environment]::SetEnvironmentVariable('KOMOREBI_CONFIG_HOME',$env:KOMOREBI_CONFIG_HOME,'User')
[Environment]::SetEnvironmentVariable('WHKD_CONFIG_HOME',$env:WHKD_CONFIG_HOME,'User')
function Install-Package([string]$id,[string]$cmd) {
    if ($cmd -and (Get-Command $cmd -ErrorAction SilentlyContinue)) { Write-Host "[Okinami] Found $cmd"; return }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Warning "No WinGet; install $id manually."; return }
    Write-Host "[Okinami] Installing $id ..."
    try {
        & winget install --id $id --exact --silent --accept-source-agreements --accept-package-agreements --disable-interactivity
        if ($LASTEXITCODE -ne 0) { Write-Warning "WinGet returned $LASTEXITCODE for $id" }
    } catch { Write-Warning "Could not install $($id): $_" }
}
if (-not $SkipApps) {
    Install-Package 'AmN.yasb' 'yasb'
    if($WindowManager) {
        Install-Package 'LGUG2Z.komorebi' 'komorebic'
        Install-Package 'LGUG2Z.whkd' 'whkd'
        Install-Package 'LGUG2Z.masir' 'masir'
    }
    if($Windhawk) { Install-Package 'RamenSoftware.Windhawk' 'windhawk' }
    if($ZenBrowser) { Install-Package 'Zen-Team.Zen-Browser' 'zen' }
    if($CliTools) {
        Install-Package 'Microsoft.WindowsTerminal' 'wt.exe'
        & (Join-Path $scripts 'install-cli.ps1')
    }
}
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')

# Download JetBrains Mono Nerd Font Propo from its original publisher; do not redistribute fonts.
if (-not $SkipApps) {
    try {
        $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
        if (-not @(Get-ChildItem $fontDir -Filter '*NerdFontPropo-Regular.ttf' -ErrorAction SilentlyContinue).Count) {
            $work = Join-Path $env:TEMP ('okinami-font-' + [guid]::NewGuid().ToString('N'))
            $zip = "$work.zip"
            Invoke-WebRequest 'https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip' -OutFile $zip
            Expand-Archive $zip $work -Force
            New-Item $fontDir -ItemType Directory -Force | Out-Null
            $fonts = @(Get-ChildItem $work -Filter '*NerdFontPropo-Regular.ttf' -Recurse)
            foreach ($font in $fonts) {
                $dest = Join-Path $fontDir $font.Name
                Copy-Item $font.FullName $dest -Force
                New-ItemProperty 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' -Name ($font.BaseName + ' (TrueType)') -Value $dest -PropertyType String -Force | Out-Null
            }
            if (-not $fonts.Count) { Write-Warning 'Nerd Font name changed; install JetBrainsMono Nerd Font Propo manually.' }
            Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item $zip -Force -ErrorAction SilentlyContinue
        }
    } catch { Write-Warning "Font installation failed: $_" }
}

# Optional borders: pinned official release, verified against the author's SHA256 file.
if (-not $SkipApps -and $Borders) {
    try {
        $version = 'v1.6.0'
        $asset = "tacky-borders-$version.zip"
        $base = "https://github.com/luke-you/tacky-borders/releases/download/$version"
        $work = Join-Path $env:TEMP ('okinami-border-' + [guid]::NewGuid().ToString('N'))
        $zip = "$work.zip"
        $sums = "$work.txt"
        Invoke-WebRequest "$base/$asset" -OutFile $zip
        Invoke-WebRequest "$base/sha256sums.txt" -OutFile $sums
        $sumLine = Get-Content $sums | Where-Object { $_ -like "*$asset" } | Select-Object -First 1
        $hash = [regex]::Match([string]$sumLine,'[a-fA-F0-9]{64}')
        if (-not $hash.Success -or (Get-FileHash $zip -Algorithm SHA256).Hash -ne $hash.Value) { throw 'Release checksum mismatch.' }
        Expand-Archive $zip $work -Force
        $exe = Get-ChildItem $work -Recurse -Filter 'tacky-borders.exe' -File | Select-Object -First 1
        if (-not $exe) { throw 'tacky-borders.exe missing from verified ZIP.' }
        $bin = Join-Path $root 'tacky-borders\bin'
        New-Item $bin -ItemType Directory -Force | Out-Null
        Copy-Item $exe.FullName (Join-Path $bin $exe.Name) -Force
        Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item $zip,$sums -Force -ErrorAction SilentlyContinue
    } catch { Write-Warning "Borders not installed: $_" }
}

# Terminal colour integration: append schemes to existing settings after backup.
try {
    $candidates = @(
      (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
      (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json')
    )
    $terminalPath = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($terminalPath) {
        $terminal = Get-Content $terminalPath -Raw | ConvertFrom-Json -AsHashtable
        $palettes = (Get-Content (Join-Path $ok 'terminal-schemes.json') -Raw | ConvertFrom-Json).schemes
        if (-not $terminal.ContainsKey('schemes')) { $terminal['schemes'] = @() }
        $names = @($terminal['schemes'] | ForEach-Object { $_.name })
        $new = @($palettes | Where-Object { $_.name -notin $names })
        if ($new.Count) {
            Backup $terminalPath 'windows-terminal\settings.json'
            $terminal['schemes'] = @($terminal['schemes']) + $new
            $terminal | ConvertTo-Json -Depth 100 | Set-Content $terminalPath -Encoding utf8
        }
    }
} catch { Write-Warning "Windows Terminal was not updated; existing settings were kept: $_" }
if($CliTools){
    try {
        & (Join-Path $scripts 'link-kotofetch.ps1') -ReplaceExisting:$ReplaceConfigs
        & (Join-Path $scripts 'terminal-profiles.ps1')
    } catch { Write-Warning "One or more CLI terminal integrations could not be applied: $_" }
}
try { & (Join-Path $root 'yasb\theme_switcher.ps1') set ([string]$settings.defaultTheme) }
catch { Write-Warning "Initial theme switch failed: $_" }

# Use one per-user startup shortcut, without scheduling an admin task.
if ($AutoStartup) {
    try {
        $startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'Okinami Desktop.lnk'
        $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($startup)
        $shortcut.TargetPath = (Get-Command pwsh -ErrorAction Stop).Source
        $shortcut.Arguments = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + (Join-Path $scripts 'start.ps1') + '"'
        $shortcut.WorkingDirectory = $ok
        $shortcut.Save()
    } catch { Write-Warning "Startup shortcut creation failed: $_" }
}
if(-not $AutoStartup){
    $link=Join-Path ([Environment]::GetFolderPath('Startup')) 'Okinami Desktop.lnk'
    if(Test-Path $link){ Remove-Item $link -Force }
}
Write-Host "[Okinami] Installed. Backups: $backup" -ForegroundColor Green
Write-Host "[Okinami] Wallpaper folder: $wallpapers; monitor: $width px; gallery images: $thumb px"
if (-not $SkipRestart -and $settings.restartPrompt) {
    $answer = Read-Host 'Restart now to activate all components? [y/N]'
    if ($answer -match '^(y|yes)$') { Restart-Computer; return }
}
Write-Host ('Start without rebooting: pwsh -File "' + (Join-Path $scripts 'start.ps1') + '"')
