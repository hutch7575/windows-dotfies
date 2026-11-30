# Optional separate Windows Terminal panels from the Okinami demonstration.
# Install the original CLI programs separately. No extra apps are downloaded here.
if (-not (Get-Command wt.exe -ErrorAction SilentlyContinue)) {
    Write-Warning 'Windows Terminal (wt.exe) not found.'
    return
}
$panels = @(
    @{Title='Okinami Clock'; Command='clock-rs'},
    @{Title='Okinami Spectrum'; Command='cava'},
    @{Title='Okinami Text'; Command='momoisay-rs'}
)
foreach ($panel in $panels) {
    if (Get-Command $panel.Command -ErrorAction SilentlyContinue) {
        Start-Process wt.exe -ArgumentList @('-w','new','nt','--title',$panel.Title,'pwsh','-NoExit','-Command',$panel.Command)
    } else {
        Write-Warning ("Skipping " + $panel.Title + ": missing " + $panel.Command)
    }
}
# These are independently positioned terminal windows, not native YASB widgets.
