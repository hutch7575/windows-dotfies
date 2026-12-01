# Executed inside the dedicated Windows Terminal profile.
[CmdletBinding()]
param([ValidateSet('clock','cava','quote')][Parameter(Mandatory)][string]$Panel)
$root = Join-Path $env:USERPROFILE '.config'
$env:Path = (Join-Path $root 'okinami\bin') + ';' + (Join-Path $env:USERPROFILE '.cargo\bin') + ';' +
            [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
switch($Panel){
    'clock' {
        $env:CONF_PATH = Join-Path $root 'clock-rs\conf.toml'
        if(Get-Command clock-rs -ErrorAction SilentlyContinue){ & clock-rs }
        else {
            Write-Warning 'clock-rs missing. Fallback clock; see docs/TERMINAL.md.'
            while($true){ Clear-Host; Write-Host ((Get-Date).ToString('HH:mm:ss')); Write-Host ((Get-Date).ToString('dd-MM-yyyy')); Start-Sleep -Seconds 1 }
        }
    }
    'cava' {
        $cfg = Join-Path $root 'cava\config'
        if(Get-Command cava -ErrorAction SilentlyContinue){ & cava -p $cfg }
        else { Write-Warning 'Cava missing. Run the installer with CLI tools enabled.' }
    }
    'quote' {
        $exe = Join-Path $root 'okinami\bin\kotofetch.exe'
        if(Test-Path $exe) { & $exe }
        elseif(Get-Command kotofetch -ErrorAction SilentlyContinue){ & kotofetch }
        else { Write-Warning 'Kotofetch missing. Run the installer with CLI tools enabled.' }
    }
}
