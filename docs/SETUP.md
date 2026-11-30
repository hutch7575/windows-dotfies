# Installation and maintenance

## Target environment
Windows 11 Pro, build 26300, PowerShell 7.7, Nvidia RTX 3050, one 3440 x 1440 display. These are the user-supplied specifications; scripts have not been executed on that physical machine.

## Installer procedure
1. Download this repository as a ZIP.
2. Save previous YASB, Komorebi, whkd, Tacky Borders, Terminal and integration scripts to timestamped backups.
3. Place configs under the current user's .config folder; keep any existing personal wallpaper map and settings.json on reinstall.
4. Patch the YASB wallpaper directory to the user's Pictures\Wallpapers folder; derive image thumbnail width from the actual primary monitor.
5. Set user-scoped KOMOREBI_CONFIG_HOME and WHKD_CONFIG_HOME variables.
6. Install YASB, Komorebi, whkd, masir (focus follows mouse), and optionally Windhawk through WinGet.
7. Fetch JetBrains Mono Nerd Font Propo from Nerd Fonts and register it for the current user.
8. Fetch Tacky Borders v1.6.0 from its official release page and verify its ZIP with the upstream SHA256 file.
9. Merge missing Windows Terminal schemes where the existing settings can be parsed.
10. Set default YASB scheme to Monochrome, create a login startup shortcut, and offer an optional restart.

For a config-only installation from a downloaded repository, use:

    pwsh -File .\scripts\setup.ps1 -SourceRoot . -SkipApps -SkipRestart

## What to edit

- **.config\okinami\settings.json:** wallpaperDirectory, defaultTheme, wallpaperThumbnailWidth (auto or an integer), enableTackyBorders, enableWindhawkInstallation, startWithWindows, restartPrompt.
- **.config\okinami\wallpaper-themes.json:** wallpaper names mapped to exact theme names. The default is Monochrome.
- **.config\yasb\config.yaml:** YASB widgets, wallpaper gallery and shortcuts.
- **.config\yasb\styles.css:** Okinami layout, geometry, fonts and colour scheme definitions.
- **.config\komorebi\komorebi.json:** layouts and workspace rules.
- **.config\whkdrc:** Win+Ctrl movement shortcuts.
- **.config\tacky-borders\config.yaml:** border rendering and colour options.

**Caution:** reinstalling from the repository copies fresh YASB and Komorebi configs, after backing up the existing ones. Your settings.json and wallpaper mappings are preserved.

## Troubleshooting
Run the doctor.ps1 script. Sign out and back in if freshly installed WinGet commands cannot be found. If the YASB gallery is empty, place supported image files in Pictures\Wallpapers.

Windows Terminal may contain comments or advanced JSONC fields; if parsing fails, its existing settings are left alone. In that case merge schemes manually from .config\okinami\terminal-schemes.json.

Win+L always locks Windows; Win+Ctrl movement shortcuts are chosen for reduced conflict. The installer does not disable Windows key combinations in the registry. The masir tool is started through Komorebi for focus-follows-mouse.

For recovery, run stop.ps1, remove the shortcut with uninstall-startup.ps1, then copy individual originals from backups. Installing this repo never removes third-party applications.
