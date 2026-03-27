<p align="center">
  <h1 align="center">ClaudeLight</h1>
  <p align="center"><strong>Green means go. Red means wait.</strong></p>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Swift-5.9-orange" alt="Swift">
  <img src="https://img.shields.io/badge/macOS-13%2B-blue" alt="macOS">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License">
</p>

macOS menubar indicator that tells you when Claude is in peak hours (reduced limits) or off-peak (full capacity). Stop guessing, glance at the dot.

[Screenshot coming soon]

## Features

- **Green/red dot** in the macOS menu bar — green = full capacity, red = reduced limits
- **Countdown timer** to the next status change
- **Current Pacific Time** display
- **Optional notification** when off-peak starts
- **Launch at Login** support
- Zero dependencies, pure Swift, ultra-lightweight

## Install

### Download

Grab the latest `.app` from [GitHub Releases](https://github.com/ailab-dev-tools/ClaudeLight/releases).

### Build from source

```bash
git clone https://github.com/ailab-dev-tools/ClaudeLight.git
cd ClaudeLight
./scripts/build.sh
open build/ClaudeLight.app
```

## How it works

Anthropic applies reduced rate limits during peak hours: **weekdays 5:00 AM - 11:00 AM PT**.

ClaudeLight checks the current time every 30 seconds and updates the menubar indicator:

| Color | Meaning |
|-------|---------|
| :green_circle: Green | Off-peak — full rate limits |
| :red_circle: Red | Peak hours — reduced limits |

Weekends and holidays are always green.

## Requirements

- macOS 13 (Ventura) or later

## Contributing

Issues and PRs welcome. Keep it simple.

## License

[MIT](LICENSE)
