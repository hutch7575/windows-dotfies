# The three floating terminal panels in the first Okinami video

The **55-second frame of the first 1:37 video** shows three **Windows Terminal** windows, not three YASB widgets:

| Location in original | Software | Command | Primary editable file |
| --- | --- | --- | --- |
| Top-right, large digital clock | [clock-rs](https://github.com/Oughie/clock-rs) | clock-rs | .config\clock-rs\conf.toml |
| Bottom-left, audio spectrum | [Cava](https://github.com/karlstav/cava) | cava -p .config\cava\config | .config\cava\config |
| Bottom-right, framed Japanese quote | [Kotofetch](https://github.com/hxpe-dev/kotofetch) | kotofetch | .config\kotofetch\config.toml |

**The bottom-right command is Kotofetch, not Momoisay-rs.** This identification is visible in the terminal header in the video.

## Install them

Select **Full demo** in the one-line installer. It installs Cava through WinGet, clock-rs using Cargo, and a pinned official Windows Kotofetch binary into .config\okinami\bin with a verified SHA256 digest. The Clock-rs build can require Visual Studio C++ Build Tools on Windows; the installer warns rather than pretending that a build failure succeeded.

Install only CLI tools or repair a missing executable:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\install-cli.ps1"

Japanese text is supported with **Noto Sans JP** (installed from Google Fonts by scripts/install-japanese-font.ps1). The project does not redistribute any fonts.

Install all three Terminal profiles or repair their integration:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\terminal-profiles.ps1"

Manually launch all three windows:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\desktop-panels.ps1"

Launch just one, for example the visualiser:

    pwsh -File "$env:USERPROFILE\.config\okinami\scripts\desktop-panels.ps1" -Only cava

Native Windows Terminal profile settings **must** live in the Terminal package's settings.json, but the editable profile definitions are centralised in .config\okinami\terminal\profiles.json. Reapply them by running terminal-profiles.ps1 after making changes. The script merges only the three Okinami profiles, backs up the native settings and leaves your existing unrelated Terminal profiles alone. To remove only Okinami profiles, pass -Remove.

## Layout and colour options

Edit .config\okinami\terminal\panels.json. Positions are proportions of your **primary monitor**, so the first video's 1920x1080 arrangement scales to your 3440x1440 display. The file also contains Windows Terminal columns/rows and a focus-mode toggle. Focus mode hides the tabs/title bar. Exact outer pixel dimensions depend on Windows scaling, font metrics and Terminal version.

Edit .config\clock-rs\conf.toml for the large digital clock, .config\cava\config for the spectrum, and .config\kotofetch\config.toml for the quote card. Selecting a YASB colour scheme updates foreground/background colours in these files as well as the native Windows Terminal colours. Restart Cava/quote panels to reload any changes not watched live.

Clock-rs uses the **CONF_PATH** environment variable to read .config\clock-rs\conf.toml instead of its Windows default AppData location. Cava uses **-p** to read .config\cava\config. Kotofetch normally loads %APPDATA%\kotofetch\config.toml, so scripts/link-kotofetch.ps1 makes a **directory junction** to .config\kotofetch after backing up its native directory (if you allow replacements). This makes .config the actual configuration source for all three.

Note that the Kotofetch release includes some built-in quotes, but the upstream repository warns that not every quote is bundled in each release. Add your own quote TOML files to .config\kotofetch\quotes.

The panel launcher uses Microsoft's supported wt.exe --focus, --pos and --size options. It does not change your global Terminal launch mode.

## Installation commands and sources

    winget install --id karlstav.cava --exact
    cargo install --locked clock-rs

Kotofetch is installed from the official release [v0.2.23](https://github.com/hxpe-dev/kotofetch/releases/tag/v0.2.23), with a SHA256 digest pinned in scripts/install-cli.ps1. Do not download unverified third-party binaries.

## Known limitations

If clock-rs does not compile (most often missing Rust/MSVC build tools), the window displays a simple PowerShell clock fallback. Kotofetch produces a single quote and leaves the Terminal window open; rerun the command for another. Some Windows builds temporarily rearrange Terminal windows after startup. You can edit position/size settings and relaunch panels without reinstalling.
