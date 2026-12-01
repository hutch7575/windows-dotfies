# Windows 11 Okinami setup, repair and recovery

Target: Windows 11 Pro 26300, PowerShell 7.7, Nvidia RTX 3050, a single 3440x1440 primary screen. The installer uses the current user's home directory, not a hard-coded username.

## Installation

Open PowerShell 7 and run:

    irm https://raw.githubusercontent.com/hutch7575/windows-dotfies/main/install.ps1 | iex

The one-liner downloads the GitHub repository archive, then launches **scripts/menu.ps1**. The menu supports Full, Minimal and Config-only presets; switches for the window manager, borders, Windhawk, Cava/Clock-rs/Kotofetch, three login panels, auto-start, preservation/replacement, Zen Browser and restart prompts; and a diagnostic shortcut. It shows the chosen values and asks for confirmation.

If you downloaded the repo, run the menu directly:

    pwsh -File .\scripts\menu.ps1 -SourceRoot .

Or use the config-only setup directly:

    pwsh -File .\scripts\setup.ps1 -SourceRoot . -SkipApps -SkipRestart

## What installation changes

1. Back up existing managed .config files in .config\okinami\backups\YYYYMMDD-HHMMSS.
2. Copy the Okinami YASB configs, original theme switcher and your selected components to .config, preserving settings.json and wallpaper-themes.json if already present.
3. Replace YASB wallpaper placeholders with your Pictures\Wallpapers location; calculate gallery thumbnail width from the actual monitor size.
4. Set user-scoped KOMOREBI_CONFIG_HOME and WHKD_CONFIG_HOME for a neat .config directory.
5. Install official WinGet packages according to your menu selections: YASB, Komorebi, whkd, masir, Windhawk, Zen Browser and Windows Terminal.
6. Download JetBrainsMono Nerd Font Propo from Nerd Fonts for the current user.
7. If borders are enabled, download and SHA256-verify an official pinned Tacky Borders release.
8. If CLI tools are enabled, install Cava (WinGet), Clock-rs (Cargo/Rust) and Kotofetch (verified pinned portable binary). Put their configs under .config.
9. If CLI tools are enabled, create a Windows junction from Kotofetch's native config folder to your .config\kotofetch, and merge three profiles into Windows Terminal's native settings JSON. Other Terminal profiles are preserved; backups are created.
10. Set initial Monochrome colours across YASB, Terminal, border and CLI configs.
11. Create one Startup shortcut if requested, otherwise remove any previous Okinami shortcut.
12. Ask whether to restart; declining leaves files installed and lets you launch the environment manually.

No tool removes your existing apps or wallpapers. Windows Terminal native settings and package binary locations are Windows-controlled exceptions to keeping everything under .config. WinGet may request administrator approval for individual apps.

## Panel locations and adjustments

The first video shows Clock-rs top-right, Cava lower-left and Kotofetch lower-right. The screenshot coordinates are sampled in VIDEO-POSITIONS.md. Windows Terminal's supported -f, --pos and --size arguments are used for video-style focus-mode windows; see TERMINAL.md for commands.

Edit .config\okinami\terminal\panels.json to alter the relative X/Y starting coordinates and text dimensions. Edit .config\okinami\terminal\profiles.json to alter fonts and padding, then reapply with scripts/terminal-profiles.ps1.

## Config files

- .config\okinami\settings.json: wallpaper folder, default scheme, thumbnail size, install components, app startup and restart prompt.
- .config\okinami\wallpaper-themes.json: map wallpaper filenames to schemes; unlisted wallpapers use Monochrome.
- .config\yasb\config.yaml and styles.css: Okinami widget arrangement and all author-derived colour blocks.
- .config\cava\config: audio bars, smoothing, colours.
- .config\clock-rs\conf.toml: large digital clock options and date format.
- .config\kotofetch\config.toml: quote frame, translations and text.
- .config\komorebi\komorebi.json: desktop workspaces, spacing, floating-window rules.
- .config\whkdrc: Win+Ctrl navigation and Win+Shift+B Helium launcher.
- .config\tacky-borders\config.yaml: theme matching outlines.

## Diagnostics / rollback

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\doctor.ps1"
    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\stop.ps1"
    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\uninstall-startup.ps1"

Restore any backed-up files manually if your old theme needs to be restored. To remove only Okinami Windows Terminal profiles (without touching your other profiles), use scripts/terminal-profiles.ps1 -Remove. Kotofetch's native folder junction and applications are not automatically uninstalled by the stop script.

## Compatibility and limitations

The scripts have been statically reviewed and committed to GitHub, **not run on the target Windows computer**. Treat the first actual installation as a local compatibility test. Windows 11 build 26300 may behave differently with Windhawk or Komorebi. Clock-rs builds through Rust and may require the MSVC C++ build tools. Windows Terminal with unusual JSONC may require manual profile merge. The panel positions are proportional; exact outer pixel sizes depend on font rendering/DPI.

We intentionally do not force the unrelated Miku Windhawk presets into the Okinami theme. Windows-reserved shortcuts like Win+L are not disabled; the project uses Win+Ctrl shortcuts instead. The default browser is not changed.
