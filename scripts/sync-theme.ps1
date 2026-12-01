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
    $lines=@(Get-Content -LiteralPath $Path -Encoding utf8)
    $pattern='^\s*'+[regex]::Escape($Field)+'\s*='
    $changed=$false
    for($i=0;$i -lt $lines.Count;$i++){
        if($lines[$i] -match $pattern){
            $lines[$i]=$Field+' = "'+$Hex+'"'
            $changed=$true
        }
    }
    if($changed){$lines | Set-Content -LiteralPath $Path -Encoding utf8}
}
Set-Field (Join-Path $root 'cava\config') 'foreground' $foreground
Set-Field (Join-Path $root 'cava\config') 'background' $background
Set-Field (Join-Path $root 'clock-rs\conf.toml') 'color' $foreground
Set-Field (Join-Path $root 'kotofetch\config.toml') 'quote_color' $foreground
Set-Field (Join-Path $root 'kotofetch\config.toml') 'translation_color' $subtext
Set-Field (Join-Path $root 'kotofetch\config.toml') 'border_color' $subtext
Set-Content (Join-Path $root 'okinami\last-theme.txt') -Value $Theme -Encoding utf8
