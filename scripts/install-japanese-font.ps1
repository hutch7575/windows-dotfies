# Install Noto Sans JP for correct Japanese Kotofetch glyphs on Windows.
# File is downloaded directly from Google Fonts; no fonts are bundled in this repo.
$ErrorActionPreference='Stop'
$fonts=Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$destination=Join-Path $fonts 'NotoSansJP-variable.ttf'
if(Test-Path $destination){Write-Host '[OK] Noto Sans JP already available in user font directory.';return}
try{
    New-Item $fonts -ItemType Directory -Force | Out-Null
    $url='https://raw.githubusercontent.com/google/fonts/main/ofl/notosansjp/NotoSansJP%5Bwght%5D.ttf'
    $temporary=Join-Path $env:TEMP ('okinami-noto-'+[guid]::NewGuid().ToString('N')+'.ttf')
    Invoke-WebRequest $url -OutFile $temporary
    # Check that the download is a TTF/OTF SFNT file, not an HTML error response.
    $stream=[IO.File]::OpenRead($temporary)
    try {
        $header=New-Object byte[] 4
        [void]$stream.Read($header,0,4)
        $valid=([BitConverter]::ToString($header) -eq '00-01-00-00' -or [Text.Encoding]::ASCII.GetString($header) -eq 'OTTO')
    } finally {$stream.Dispose()}
    if(-not $valid){throw 'Google Fonts response did not contain a valid font.'}
    Copy-Item $temporary $destination -Force
    New-ItemProperty 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' -Name 'Noto Sans JP Variable (TrueType)' -Value $destination -PropertyType String -Force | Out-Null
    Remove-Item $temporary -Force -ErrorAction SilentlyContinue
    Write-Host '[OK] Noto Sans JP font installed for the current user.'
}catch{Write-Warning "Japanese font installation failed: $_"}
