[![TRMNL](https://github.com/hossain-khan/trmnl-prayer-times/actions/workflows/trmnl.yml/badge.svg)](https://github.com/hossain-khan/trmnl-prayer-times/actions/workflows/trmnl.yml) [![Installs](https://trmnl-badges.gohk.xyz/badge/installs?recipe=246906)](https://trmnl.com/recipes/246906) [![Forks](https://trmnl-badges.gohk.xyz/badge/forks?recipe=246906)](https://trmnl.com/recipes/246906)

# 🕌 Islamic Prayer Times for TRMNL

Display accurate Islamic prayer times on your TRMNL e-ink device or BYOD display. Shows all 5 daily prayers (Fajr, Dhuhr, Asr, Maghrib, Isha) with optional Islamic calendar dates in beautiful, responsive layouts.

![banner](assets/banner/prayer-times-og-banner.jpg)

## ✨ What You Get

- **Accurate Prayer Times**: Updated daily from [Aladhan API](https://aladhan.com/)
- **4 Beautiful Layouts**: Full-screen, half horizontal/vertical, and compact corner display
- **Works Everywhere**: All TRMNL devices and BYOD displays
- **Easy Setup**: Enter location, choose calculation method, done
- **Customizable**: 
  - Prayer highlight (highlight current active prayer window, next upcoming prayer, or disable)
  - Asr juristic school (`Standard` or `Hanafi`) & Hijri date adjustment (`-2` to `+2` days)
  - Automatic Friday *Jumu'ah* cue, countdown timer & window progress bar
  - Time format (24-hour or 12-hour)
  - Optional Islamic calendar date (Hijri)
  - Custom plugin title
- **Free**: No API key or registration needed

## 🚀 Install & Setup

### Step 1: Add Plugin
1. Visit [TRMNL Recipes](https://trmnl.com/recipes)
2. Search for "**Islamic Prayer Times**"
3. Click **Install**
4. Add to your [Playlist](https://trmnl.com/playlists)

### Step 2: Configure
1. **Location**: Enter your city or address (e.g., "London, UK", "Paris, France", "New York, USA")
2. **Calculation Method**: Choose Muslim World League (recommended) or another method that matches your mosque
3. **Time Format**: Select 24-hour or 12-hour format
4. **Optional**: Asr juristic school (`Standard` / `Hanafi`), Hijri date toggle & moon-sighting adjustment, prayer highlight mode, custom title

### Step 3: Pick Layout
- **Full**: All 5 prayers with dates (best for dedicated space)
- **Half Horizontal**: Side-by-side layout
- **Half Vertical**: Vertical list format
- **Quadrant**: Compact corner display

Done! Prayer times update daily automatically.

## 📸 See It In Action

| Full | Half Horizontal |
|---|---|
| ![Full Layout](assets/demo/preview-full.png) | ![Half Horizontal](assets/demo/preview-half-horizontal.png) |

| Half Vertical | Quadrant |
|---|---|
| ![Half Vertical](assets/demo/preview-half-vertical.png) | ![Quadrant](assets/demo/preview-quadrant.png) |

## 🛠️ Local Development & Testing

```bash
npm run serve          # Live preview server (./bin/trmnlp serve)
npm run lint           # Static TRMNL lint checks (./bin/trmnlp lint)
npm run test           # Headless browser RSpec suite (./bin/trmnlp test --report report)
npm run build          # Render PNG previews to _build/ (./bin/trmnlp build --png)
npm run layout:report  # Regenerate tests/LAYOUT_TESTS.md visual gallery
npm run layout:sheets  # Tile 4 views per device/orientation into _build/contact-sheets/
npm run layout:audit   # Validate docs/layout-audit JSON & regenerate HTML audit report
```

> **Visual Layout Audit:** This repo includes the `trmnl-layout-audit` agent skill (`.claude/skills/trmnl-layout-audit/SKILL.md`) and persistent audit system under [`docs/layout-audit/`](docs/layout-audit/). Invoke `/trmnl-layout-audit` (or say *"run the layout audit"*) in your AI coding agent to regenerate screenshots, visually inspect every rendering, and update the report. See [`docs/layout-audit/README.md`](docs/layout-audit/README.md).

See [Layout Test Gallery](tests/LAYOUT_TESTS.md) for rendered screenshots across devices, orientations, and data variations.

## 📚 Documentation
- [TRMNL Framework 3.4 Documentation](https://trmnl.com/framework/docs/3.4)
- [Getting Started Guide](GETTING_STARTED.md)
- [Data Source & API Information](DATA_SOURCE.md)
- [Contributing Guidelines](CONTRIBUTING.md)

## 📄 License

MIT License - see [LICENSE](LICENSE)

---

Made with 🙏 for the Muslim community
