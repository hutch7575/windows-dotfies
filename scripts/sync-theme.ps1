# Optional sync of named Okinami palette to all CLI panel configs.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Theme)
$root=Join-Path $env:USERPROFILE '.config'
$palette=Join-Path $root 'okinami\terminal-schemes.json'
if(-not(Test-Path $palette)){return}
$scheme=(Get-Content $palette -Raw | ConvertFrom-Json).schemes | Where-Object { $_.name -eq $Theme } | Select-Object -First 1
if(-not $scheme){return}
$foreground=[string]$scheme.foreground
$background=[string]$scheme.background
$subtext=[string]$scheme.brightBlack
if(-not $foreground -or -not $background){return}
function Set-Field([string]$Path,[string]$Field,[string]$Hex){
    if(-not(Test-Path $Path) -or $Hex -notmatch '^#[0-9a-fA-F]{6}$'){return}
    $content=Get-Content $Path -Raw
    $pattern='(?m)^('+[regex]::Escape($Field)+'\s*=\s*)["'+"'"+'][^"'+"'"+']+["'+"'"+']'
    $updated=[regex]::Replace($content,$pattern,{param($m) $m.Groups[1].Value + "'" + $Hex + "'"})
    if($updated -ne $content){Set-Content -LiteralPath $Path -Value $updated -Encoding utf8}
}
Set-Field (Join-Path $root 'cava\config') 'foreground' $foreground
Set-Field (Join-Path $root 'cava\config') 'background' $background
Set-Field (Join-Path $root 'clock-rs\conf.toml') 'color' $foreground
Set-Field (Join-Path $root 'kotofetch\config.toml') 'quote_color' $foreground
Set-Field (Join-Path $root 'kotofetch\config.toml') 'translation_color' $subtext
Set-Field (Join-Path $root 'kotofetch\config.toml') 'border_color' $subtext
Set-Content (Join-Path $root 'okinami\last-theme.txt') -Value $Theme -Encoding utf8
