# Win+Shift+B launcher.
$paths = @(
    (Get-Command 'helium.exe' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
    (Join-Path $env:LOCALAPPDATA 'Programs\Helium\Helium.exe'),
    'C:\Program Files\Helium\Helium.exe'
)
$exe = $paths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($exe) { Start-Process -FilePath $exe }
else { Write-Warning 'Helium not found; update this script with your installation path.' }
