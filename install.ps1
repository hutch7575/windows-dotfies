# Bootstrap, Windows PowerShell 7. Review the source before executing remotely.
$ErrorActionPreference = 'Stop'
$work = Join-Path $env:TEMP ('okinami-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work -Force | Out-Null
try {
    $zip = Join-Path $work 'source.zip'
    Invoke-WebRequest 'https://github.com/hutch7575/windows-dotfies/archive/refs/heads/main.zip' -OutFile $zip
    Expand-Archive -LiteralPath $zip -DestinationPath $work -Force
    $source = Get-ChildItem $work -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'scripts\setup.ps1') } | Select-Object -First 1
    if (-not $source) { throw 'The repository archive does not contain scripts/setup.ps1.' }
    & (Join-Path $source.FullName 'scripts\setup.ps1') -SourceRoot $source.FullName
} finally { Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
