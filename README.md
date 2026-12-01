# Okinami Windows dotfiles — complete video setup

A unified Windows 11 adaptation of [MrDLingters' Okinami YASB](https://github.com/MrDLingters/Okinami_YASB). Built for **one 3440 × 1440 ultrawide screen**, Windows 11 Pro build 26300, and PowerShell 7.7.

The first video is the reference; **the Katsushika Hokusai × Miku theme is a different configuration and is not installed.** All *editable project configuration* lives in **%USERPROFILE%\.config** (C:\Users\Josh\.config on the target PC), except the native settings bridge required by Windows Terminal. Installed application executables remain in their normal Windows package locations.

## One-command interactive installation

Open **PowerShell 7** and run:

    irm https://raw.githubusercontent.com/hutch7575/windows-dotfies/main/install.ps1 | iex

This opens the **Okinami installer menu**. Choose **F** for the video setup, **M** for YASB only, **C** for configuration-only, or toggle components individually before pressing **I** to install.

### Selectable installer options

| Choice | Component |
| --- | --- |
| 1 | Komorebi + whkd + masir (focus follows mouse) |
| 2 | Tacky Borders with theme-aware colours |
| 3 | Windhawk app installation (does not force potentially incompatible mod presets) |
| 4 | The three actual terminal CLI programs: **Cava**, **clock-rs**, **Kotofetch** |
| 5 | Open all three terminal panels automatically at login |
| 6 | Create/disable the single Okinami Startup shortcut |
| 7 | Replace managed configs, with timestamped backups; or preserve existing ones |
| 8 | Install/repair required applications or only write configuration |
| 9 | Offer a Windows restart at the end |
| 0 | Install Zen Browser (present in video; does **not** replace Helium) |

The installer displays a summary and asks for confirmation before making changes. It never restarts without a second explicit yes.

### How the desktop is organised

    C:\Users\Josh\.config\
    ├── yasb\
    │   ├── config.yaml
    │   ├── styles.css
    │   └── theme_switcher.ps1
    ├── komorebi\
    │   └── komorebi.json
    ├── whkdrc
    ├── tacky-borders\
    │   ├── config.yaml
    │   └── bin\tacky-borders.exe
    ├── cava\config
    ├── clock-rs\conf.toml
    ├── kotofetch\config.toml
    └── okinami\
        ├── settings.json
        ├── wallpaper-themes.json
        ├── terminal-schemes.json
        ├── terminal\
        │   ├── panels.json
        │   └── profiles.json
        ├── bin\kotofetch.exe
        ├── scripts\
        │   ├── start.ps1
        │   ├── desktop-panels.ps1
        │   ├── run-panel.ps1
        │   ├── sync-theme.ps1
        │   └── (installer/diagnostic scripts)
        └── backups\YYYYMMDD-HHMMSS\

Wallpapers remain in **%USERPROFILE%\Pictures\Wallpapers**. The installer scales the YASB wallpaper gallery to your current monitor width. Each wallpaper can be mapped to a named Okinami colour scheme in wallpaper-themes.json. Unmapped images use Monochrome.

The Windows Terminal profiles originate in .config\okinami\terminal\profiles.json and are merged into Windows Terminal's own settings.json. Kotofetch's Windows AppData configuration directory is junction-linked to .config\kotofetch. Clock-rs loads from .config via CONF_PATH; Cava uses -p.

## Exact video components

In the first video, the three desktop consoles are:

- **Clock-rs**, top-right: large digital clock and date.
- **Cava**, bottom-left: reactive spectrum from system audio.
- **Kotofetch**, bottom-right: framed Japanese quote with translation.

Three separate Windows Terminal **focus-mode** windows recreate the arrangement. Starting coordinates scale to your actual 3440×1440 resolution; edit .config\okinami\terminal\panels.json for further adjustment. Your Terminal fonts, DPI scaling and Windows build can affect exact outer sizes.

Other parts: Okinami top bar, workspace display, wallpaper carousel, Terminal scheme switching, matching borders, music controls and settings widgets.

## Daily commands

Run a health check:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\doctor.ps1"

Start the desktop without rebooting:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\start.ps1"

Open or reposition the three terminals:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\desktop-panels.ps1"

Set a theme:

    pwsh -File "$env:USERPROFILE\.config\yasb\theme_switcher.ps1" set "Kanagawa Wave"

Stop the environment:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\stop.ps1"

Remove its startup entry:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\uninstall-startup.ps1"

## Documentation

- [Full setup and recovery](docs/SETUP.md)
- [Terminal tools, commands and exact configs](docs/TERMINAL.md)
- [Video panel positions](docs/VIDEO-POSITIONS.md)
- [What each video shows](docs/VIDEOS.md)
- [Attribution and redistribution notes](docs/CREDITS.md)

## Testing and safety

**The code is published and reviewed, but hasn't been executed on the target Windows machine.** An installation may need a local compatibility adjustment, especially on Windows build 26300. Clock-rs is built through Cargo and may require MSVC C++ Build Tools. Cava uses the official WinGet package. Noto Sans JP is fetched from the original Google Fonts repository for Kotofetch's Japanese characters. Kotofetch is downloaded from an official pinned release with a SHA-256 digest check.

The installer creates backups of managed files before replacing them; don't skip reviewing them if you already have a working .config. Some third-party application files and Windows Terminal's native settings are outside .config by design. Windows-reserved shortcuts such as Win+L cannot be overridden by whkd; the configured movement shortcuts use Win+Ctrl instead. No full set of Windhawk mods is force-installed, so your existing Start Menu and Notification Centre designs are left intact.

**Copyright:** Okinami and theme switcher configs are adapted from MrDLingters and retain their original provenance. Public GitHub availability does not guarantee redistribution rights; check upstream licences and permissions before relicensing or further distribution. No third-party font binaries are distributed in this repository.
