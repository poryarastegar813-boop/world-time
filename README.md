# World Time

A minimal monochrome **World Clock** mobile app built with **Flutter** for Android, iOS, and Web.

Designed for frequent travelers, remote teams, and global builders — blending precision IANA timezone tracking, offline solar daylight calculations, and an interactive vector world map with calm, editorial typography.

---

## Features

- **Focus Clock Screen**
  - Giant stacked tabular numerals (`HH` / `MM`) using offline bundled **Inter** fonts
  - Animated vertical **rolling seconds wheel** (`14` / **15** / `16`)
  - Instant **12h / 24h** segmented pill toggle
  - Offline **NOAA solar daylight calculator**: daylight duration (`Sun: 10h 06m`) and exact sunrise/sunset window
  - Tap the top-left radial clock emblem to toggle **Light Monochrome** ↔ **OLED Dark Mode**
- **World Time City List**
  - Editorial rounded-square city thumbnail strip + quick `+` add button
  - Monochrome cards with `UTC±X`, city name, live `HH:MM`, and golden sun/moon indicator
  - Selected city smoothly inverts to solid black (light mode) / white (dark mode)
  - Swipe left to remove cities; tap to select; tap again (or double-tap) to jump to Focus Clock
- **Interactive Vector World Map**
  - 100% offline **Natural Earth 110m** country polygons (176 countries, ~129 KB bundled JSON)
  - Selected country highlighted in solid black with coral-red vertical meridian line, top/bottom triangle markers, and city pin ring
  - Dynamic diagonal line-hatching over night-side countries based on live solar position
  - Active city thumbnail glows in warm full color while inactive thumbnails stay monochrome
  - Pinch-to-zoom, pan across the dateline, tap any country/city dot, or drag the bottom **UTC ruler scrubber** (`UTC -12` … `UTC +14`)
- **Explore & Search**
  - 56+ curated global cities across all continents (including Los Angeles, New York, London, Tokyo, Sydney, Algiers, Tehran, Dubai, Paris, Berlin, Cairo, Mumbai, Singapore, Seoul, and more)
  - Instant search by city name, region, country, or UTC offset
  - Continent filter chips with live relative day preview (`Today` / `Tomorrow` / `Yesterday`)
- **100% Offline & Private**
  - Zero trackers, zero ads, zero network requests. Preferences persist locally via `shared_preferences`.

---

## Getting Started

```bash
flutter pub get
flutter run
```

### Run Tests & Analysis

```bash
flutter analyze
flutter test
```

### Build for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Google Play)
flutter build appbundle --release

# iOS Archive (macOS + Xcode)
flutter build ipa --release

# Web
flutter build web --release
```

---

## Publishing to Google Play & App Store

1. **Android (`google_play`):**
   - Update `applicationId` in `android/app/build.gradle.kts` (currently `app.worldtime.world_time`).
   - Create an upload keystore and configure `android/key.properties`.
   - Build with `flutter build appbundle --release` and upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.
   - Link `PRIVACY.md` as your Privacy Policy URL.
2. **iOS (`app_store`):**
   - Open `ios/Runner.xcworkspace` in Xcode on macOS.
   - Set your unique **Bundle Identifier** and Apple Developer **Signing Team**.
   - Run `flutter build ipa --release` and upload via Xcode Organizer or Transporter.
3. **GitHub Actions CI:**
   - `.github/workflows/ci.yml` automatically runs `flutter analyze`, `flutter test`, and builds Android APK/AAB, Web, and unsigned iOS artifacts on every push to `main`.

---

## Data & Credits

- Map boundaries: [Natural Earth](https://www.naturalearthdata.com/) 110m Admin 0 Countries (Public Domain)
- Typography: [Inter](https://rsms.me/inter/) (SIL Open Font License)
- Timezone database: IANA Time Zone Database via Dart `timezone` package
- Visual inspiration: Minimal monochrome world clock concept

## License

MIT License — see [LICENSE](LICENSE).
