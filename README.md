# Okinami Windows dotfiles

Windows 11 configuration based on **MrDLingters' Okinami YASB**, adapted for a **3440 x 1440 ultrawide** monitor. Intended install root: **C:\Users\Josh\.config** (the current user's profile, dynamically detected). Wallpapers stay in **C:\Users\Josh\Pictures\Wallpapers**.

## One-command installation

Open PowerShell 7 (pwsh) and run:

    irm https://raw.githubusercontent.com/hutch7575/windows-dotfies/main/install.ps1 | iex

Read [install.ps1](install.ps1) and [scripts/setup.ps1](scripts/setup.ps1) before executing remote code. The installer downloads this repo, backs up existing configuration files, installs official software using WinGet, adds a per-user startup shortcut and asks whether to restart Windows. It **never silently reboots**. Individual WinGet packages may request elevation.

**Important:** this package has been reviewed statically but has not yet been run on the target Windows build 26300 PC. Check the diagnostics before relying on it.

## Included

| Tool | Location after installation | Purpose |
| --- | --- | --- |
| YASB Okinami | .config\yasb\config.yaml, styles.css | Wave-styled top bar, media, clock, audio visualiser, wallpaper picker and system controls |
| Theme switcher | .config\yasb\theme_switcher.ps1 | 18 colour schemes; Windows Terminal and Tacky Borders integrations |
| Wallpaper rules | .config\okinami\wallpaper-themes.json | Wallpaper filename to theme mapping; defaults to Monochrome |
| General options | .config\okinami\settings.json | Directory, thumbnail width, startup and extras |
| Komorebi | .config\komorebi\komorebi.json | Four workspaces on one 3440 x 1440 screen |
| whkd | .config\whkdrc | Windows+Ctrl navigation; Win+Shift+B for Helium |
| Tacky Borders | .config\tacky-borders\config.yaml | Matching border colours |
| Windhawk | Installed, configuration not modified | Optional Windows cosmetics |

The Miku theme is **not** installed. Its Windhawk presets are deliberately not imported, to avoid replacing your existing Start and Notification Centre settings.

## Customising your setup

Edit **.config\okinami\wallpaper-themes.json** to associate a wallpaper filename or stem with a scheme such as **Kanagawa Wave**, **Catppuccin Mocha**, or **Everforest Dark Soft**. YASB triggers the mapping when you select a wallpaper through its gallery. Unmapped wallpaper files always fall back to **Monochrome**. Changes made by other wallpaper applications are not automatically detected.

You can also select any theme using the Home widget, or type:

    pwsh -File "$env:USERPROFILE\.config\yasb\theme_switcher.ps1" set "Kanagawa Wave"

Change the gallery thumbnail width from **auto** to a pixel value in settings.json, then rerun setup. The auto setting uses the actual primary monitor width; on 3440 px it selects approximately 430 px.

### Health check / startup controls

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\doctor.ps1"
    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\start.ps1"
    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\stop.ps1"
    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\uninstall-startup.ps1"

Existing config backups live under **.config\okinami\backups**. Nothing is deleted when disabling startup.

See [setup notes](docs/SETUP.md), [video features](docs/VIDEOS.md), and [full credits](docs/CREDITS.md).

## Limits

Native Windows shortcuts (especially Win+L) cannot all be overridden; the config uses Win+Ctrl+H/J/K/L to avoid collisions. PIP windows are excluded from tiling by window-title rules, and some apps may use other titles. Windows Terminal colour merging is best-effort and backs up before writing. Desktop terminal widgets seen in the first demonstration need their own CLI apps and custom Terminal arrangement; they are not part of YASB. An optional scripts/desktop-panels.ps1 launcher opens Clock-rs, Cava and Momoisay-rs if installed; set enableDesktopCliWidgets to true in .config\okinami\settings.json to run it at sign-in. Window positioning is not identical to the video. Permissions and reuse rights of the creator's upstream config should be checked before further public redistribution.
