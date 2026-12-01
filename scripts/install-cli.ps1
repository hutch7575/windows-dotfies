# Install the three actual CLI programs from the first video.
[CmdletBinding()]
param([switch]$SkipCava,[switch]$SkipClock,[switch]$SkipKotofetch)
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE '.config'
$bin=Join-Path $root 'okinami\bin'
New-Item $bin -ItemType Directory -Force | Out-Null
$env:Path=$bin+';'+(Join-Path $env:USERPROFILE '.cargo\bin')+';'+[Environment]::GetEnvironmentVariable('Path','Machine')+';'+[Environment]::GetEnvironmentVariable('Path','User')
function Install-Package([string]$Id,[string]$Exe){
    if(Get-Command $Exe -ErrorAction SilentlyContinue){Write-Host "[OK] Already available: $Exe";return}
    if(-not(Get-Command winget -ErrorAction SilentlyContinue)){Write-Warning "WinGet not found. Install $Id manually.";return}
    & winget install --id $Id --exact --silent --accept-source-agreements --accept-package-agreements --disable-interactivity
    if($LASTEXITCODE -ne 0){Write-Warning "WinGet failed ($LASTEXITCODE): $Id"}
}
if(-not $SkipCava){
    # Native Windows Cava uses automatic audio input; settings in .config\cava\config.
    Install-Package 'karlstav.cava' 'cava'
}
if(-not $SkipClock){
    if(-not (Get-Command clock-rs -ErrorAction SilentlyContinue)){
        # clock-rs has no official prebuilt Windows release asset; Cargo is supported upstream.
        if(-not (Get-Command cargo -ErrorAction SilentlyContinue)){
            Install-Package 'Rustlang.Rustup' 'cargo'
            $env:Path=(Join-Path $env:USERPROFILE '.cargo\bin')+';'+$env:Path
        }
        if(Get-Command cargo -ErrorAction SilentlyContinue){
            try {
                & cargo install --locked clock-rs
                if($LASTEXITCODE -ne 0){Write-Warning 'clock-rs build unsuccessful; MSVC C++ build tools may be required. A fallback clock is available.'}
            } catch {Write-Warning "clock-rs build failed: $_"}
        } else {Write-Warning 'Cargo unavailable; use the fallback clock or install Rust + MSVC manually.'}
    }
}
if(-not $SkipKotofetch){
    # Pinned original release and independently verified SHA-256 from GitHub asset metadata.
    $exePath=Join-Path $bin 'kotofetch.exe'
    $expected='fba370a24a5053dea56755da36e68242ccde579beef207368c3fd116215a7ef6'
    if((Test-Path $exePath) -and ((Get-FileHash $exePath -Algorithm SHA256).Hash.ToLowerInvariant() -eq $expected)){
        Write-Host '[OK] Kotofetch v0.2.23 already installed.'
    } else {
        try {
            $temp=Join-Path $env:TEMP ('okinami-kotofetch-'+[guid]::NewGuid().ToString('N')+'.exe')
            Invoke-WebRequest 'https://github.com/hxpe-dev/kotofetch/releases/download/v0.2.23/kotofetch.exe' -OutFile $temp
            $hash=(Get-FileHash $temp -Algorithm SHA256).Hash.ToLowerInvariant()
            if($hash -ne $expected){throw 'Downloaded Kotofetch does not match the upstream release SHA-256.'}
            Copy-Item $temp $exePath -Force
            Remove-Item $temp -Force -ErrorAction SilentlyContinue
            Write-Host '[OK] Installed Kotofetch to .config\okinami\bin'
        } catch {Write-Warning "Kotofetch install failed: $_"}
    }
}

# Japanese quote glyphs may otherwise render as blank squares.
& (Join-Path $PSScriptRoot 'install-japanese-font.ps1')
