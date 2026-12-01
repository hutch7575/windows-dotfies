# Screenshot-based panel coordinates

Source: first attached video "Okinami YASB color schemes integration (Windows 11)", near timestamp 00:55, original video size 1920x1080.

Measured visually as proportional regions:
- Clock: top-right, starts approximately 67% across and 6% down.
- Cava: lower-left, starts approximately 20% across and 73% down.
- Kotofetch: lower-right, starts approximately 64% across and 71% down.

For a 3440x1440 monitor, those start points are approximately:
- Clock: X=2305, Y=86.
- Cava: X=688, Y=1051.
- Kotofetch: X=2202, Y=1022.

Window dimensions are expressed in Terminal text columns/rows in config/okinami/terminal/panels.json, not fixed pixels. Font rendering, DPI scaling and OS decorations can affect precise outer dimensions. Focus mode removes tab/title chrome for the video-like appearance.

The programmatic position calculation is in scripts/desktop-panels.ps1. Adjust panels.json for your preferred spacing.
