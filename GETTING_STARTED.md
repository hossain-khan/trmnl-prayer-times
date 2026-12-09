# Getting Started with Islamic Prayer Times Plugin

This guide explains how to set up and configure the Islamic Prayer Times plugin for your TRMNL device.

## Step 1: Install the Plugin

1. Open the [TRMNL App](https://app.trmnl.com)
2. Search for **"Islamic Prayer Times"**
3. Click **"Add Plugin"**

## Step 2: Configure Your Location

Once installed, open the plugin settings:

1. **Location** *(required)*: Enter your city, address, or neighborhood
   - Examples: `"Toronto, Ontario, CA"`, `"London, UK"`, `"Paris, France"`
   - Include city and country for best results
2. **Calculation Method** *(required)*: Choose the method used by your local mosque
   - Default: **Muslim World League (MWL)** – widely used globally
3. **Juristic School (Asr)** *(optional)*: Choose `Standard (Shafi, Maliki, Hanbali)` (default) or `Hanafi`
4. **Hijri Date Adjustment** *(optional)*: Offset the Islamic calendar date (`-2` to `+2` days) for local moon sighting
5. **Time Format**: Choose `24-hour` (default) or `12-hour` format
6. **Highlight Prayer** *(optional)*: Choose `Current Prayer (Active Waqt)` (default), `Next Upcoming Prayer`, or `Disabled`
7. **Show Islamic Calendar Date** *(optional)*: Display the Hijri date alongside prayer times
8. **Custom Plugin Title** *(optional)*: Override the default "Prayer Times" title

## Step 3: Pick a Layout

| Layout | Description |
|---|---|
| **Full** | Split next-prayer hero (with progress bar, praying arch & Imsak/Sunrise/Midnight) + full 6-row Arabic/English timetable |
| **Half Horizontal** | Next-prayer hero + compact 2-column timetable |
| **Half Vertical** | Stacked hero + 6-row timetable (adds praying arch, `% elapsed`, and Imsak/Midnight in portrait) |
| **Quadrant** | Compact next-prayer hero + 3×2 mini-grid |

## Step 4: Done!

Prayer times update daily (every 24 hours) automatically from [Aladhan API](https://aladhan.com).

---

## For Developers

### Repository Structure

```
trmnl-prayer-times/
├── .trmnlp.yml                   ← Local preview & mock variables
├── bin/trmnlp                    ← Official TRMNL CLI wrapper
├── src/
│   ├── settings.yml              ← Plugin config, polling URL & custom_fields
│   ├── full.liquid               ← Full-screen layout with date and prayers
│   ├── half_horizontal.liquid    ← Half-size horizontal layout
│   ├── half_vertical.liquid      ← Half-size vertical layout
│   ├── quadrant.liquid           ← Compact corner layout
│   └── shared.liquid             ← Reusable components & inline SVG icons
├── tests/
│   ├── plugin_spec.rb            ← RSpec headless browser tests
│   └── LAYOUT_TESTS.md           ← Generated visual test gallery
├── assets/
│   ├── demo/                     ← Preview screenshots
│   └── sample-response/          ← Sample Aladhan API response JSON
└── README.md                     ← Full documentation
```

### Testing Templates

1. Run static lint checks: `npm run lint` (`./bin/trmnlp lint`)
2. Run headless browser tests: `npm run test` (`./bin/trmnlp test --report report`)
3. Start live preview server: `npm run serve` (`./bin/trmnlp serve`)
4. Generate PNG previews: `npm run build` (`./bin/trmnlp build --png`)

### Sample API Response

The plugin polls the [Aladhan API](https://aladhan.com/prayer-times-api):

```
GET https://api.aladhan.com/v1/timingsByAddress/now?address={address}&method={method}&school={school}&adjustment={hijri_adjustment}
```

See `assets/sample-response/toronto.json` for the full response structure.

Key fields used in templates:

```
data.timings.Fajr       ← Fajr prayer time (HH:mm)
data.timings.Sunrise    ← Sunrise time (HH:mm)
data.timings.Dhuhr      ← Dhuhr (or Friday Jumu'ah) prayer time (HH:mm)
data.timings.Asr        ← Asr prayer time (HH:mm)
data.timings.Maghrib    ← Maghrib prayer time (HH:mm)
data.timings.Isha       ← Isha prayer time (HH:mm)
data.timings.Imsak      ← Imsak time (HH:mm)
data.timings.Midnight   ← Islamic midnight (HH:mm)
data.date.gregorian     ← Gregorian date (day, month, weekday, year)
data.date.hijri         ← Hijri/Islamic date (day, month, year)
```

### Troubleshooting

**Prayer times not showing?**
- Verify the location field is filled in and recognizable by Aladhan (include city + country)
- Check that the plugin has refreshed since configuration

**Wrong prayer times?**
- Try a different calculation method in settings that matches your mosque
- Verify your location is spelled correctly

**12-hour format not working?**
- Ensure the "Time Format" setting is set to "12-hour"

---

For more information, see:
- [TRMNL Framework 3.4 Documentation](https://trmnl.com/framework/docs/3.4)
- [README.md](README.md)
- [DATA_SOURCE.md](DATA_SOURCE.md)

