<div align="center">

<img src="assets/icons/app_icon.png" width="88" alt="World Time App Icon" style="border-radius: 20px;" />

# World Time

**A clean, minimal monochrome world clock app that blends precision with style.**  
**یک اپلیکیشن ساعت جهانی مینیمال، مونوکروم و دقیق — ساخته شده با Flutter**

<br/>

[![Download Signed APK](https://img.shields.io/badge/Download-Signed%20APK-000000?style=for-the-badge&logo=android&logoColor=white)](https://github.com/poryarastegar813-boop/world-time/releases/latest)
[![GitHub Actions CI](https://github.com/poryarastegar813-boop/world-time/actions/workflows/ci.yml/badge.svg)](https://github.com/poryarastegar813-boop/world-time/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web-111111?style=flat-square)](https://github.com/poryarastegar813-boop/world-time)
[![License: MIT](https://img.shields.io/badge/License-MIT-555555?style=flat-square)](LICENSE)

<br/>

<img src="docs/screenshots/showcase.png" alt="World Time App Showcase — List, Focus Clock, Interactive Map" width="100%" />

</div>

---

## Language / زبان

- [English Overview](#english)
- [معرفی فارسی](#-فارسی)
- [Screenshots Gallery / گالری تصاویر](#screenshots-gallery--گالری-تصاویر)
- [Download Signed APK / دانلود نسخه امضاشده](#-download--دانلود)

---

## English

**World Time** is an open-source, 100% offline **World Clock** application built with **Flutter** for Android, iOS, and Web. Crafted for frequent travelers, remote teams, and global business users — pairing bold Swiss-inspired monochrome typography with an interactive vector world map and astronomical solar calculations.

### Key Features

- **Focus Clock & Daylight Detail**
  - Giant stacked tabular numerals (`HH` / `MM`) powered by bundled offline **Inter** fonts
  - Smooth animated vertical **rolling seconds wheel** (`36` / **37** / `38`)
  - Instant **`12h` / `24h`** segmented pill switch
  - Offline **NOAA solar engine**: exact daylight duration (`Sun : 9h 53m`) and sunrise / sunset window
  - Tap the top-left radial clock emblem to toggle **Light Monochrome** ↔ **OLED Dark Mode**
- **World Time City List**
  - Editorial rounded-square landmark thumbnails strip + quick `+` add button
  - Crisp monochrome cards displaying `UTC±X`, city name, live `HH:MM`, and warm sun / crescent moon icons
  - Selected card smoothly inverts to pure black (light mode) or pure white (dark mode)
  - Swipe left to remove cities; tap to select; tap again (or double-tap) to jump straight to Focus Clock
  - Compact `List / Map` toggle pill right beside the header
- **Interactive Vector World Map**
  - **100% offline** **Natural Earth 110m** vector map (176 countries, ~129 KB bundled JSON)
  - Selected city's country highlighted in solid black with a coral-red vertical meridian line, top/bottom markers, and target pin ring
  - Dynamic diagonal line-hatching over night-side regions calculated from live solar position
  - Active city landmark thumbnail glows in warm full color while inactive thumbnails stay monochrome
  - Pinch-to-zoom, seamless pan across the dateline, tap any country/city pin, or scrub the horizontal **UTC ruler** (`UTC-12` … `UTC+14`)
- **Explore & Search**
  - Curated catalog of **56+ global cities** across all continents (including Los Angeles, New York, London, Tokyo, Sydney, Algiers, **Tehran**, Dubai, Paris, Berlin, Cairo, Mumbai, Singapore, Seoul, and more)
  - Filter by city name, country, region, UTC offset (e.g. `UTC+3:30`), or continent chip
  - Relative day preview (`Today` / `Tomorrow` / `Yesterday`)
- **100% Offline, Private & Lightweight**
  - Zero network requests, zero ads, zero trackers. All preferences persist locally with `shared_preferences`.

---

<div dir="rtl">

## 🇮🇷 فارسی

**World Time** یک اپلیکیشن متن‌باز و کاملاً آفلاین **ساعت جهانی** است که با **Flutter** برای **اندروید**، **iOS** و **وب** طراحی و پیاده‌سازی شده است. این اپ برای مسافران، تیم‌های دورکار و کاربران بین‌المللی ساخته شده و تایپوگرافی مینیمال مونوکروم را با نقشه برداری پویا و محاسبات دقیق خورشیدی ترکیب می‌کند.

### ویژگی‌های کلیدی

- **صفحه ساعت اصلی (Focus Clock)**
  - نمایش بزرگ و خوانای ساعت و دقیقه به‌صورت روی‌هم‌چیده (`HH` / `MM`) با فونت آفلاین **Inter** و ارقام هم‌عرض
  - ثانیه‌شمار عمودی متحرک و نرم (`36` / **37** / `38`)
  - تغییر فوری فرمت **`12h` / `24h`**
  - محاسبه آفلاین طول روز (`Sun : 9h 53m`) و بازه دقیق طلوع و غروب خورشید بر اساس مختصات جغرافیایی شهر
  - با لمس آیکون دایره‌ای بالا سمت چپ می‌توانید بین تم **روشن مونوکروم** و **تاریک OLED** جابه‌جا شوید.
- **لیست شهرها (World Time List)**
  - نوار تامبنیل عکس‌های اختصاصی و مینیمال شهرها همراه با دکمه `+` افزودن شهر جدید
  - نمایش هم‌زمان آفست زمانی (`UTC+9`، `UTC-8`، `UTC+0`، `UTC+3:30`)، ساعت زنده و نشانگر روز/شب
  - برجسته‌شدن شهر انتخاب‌شده با کارت مشکی خالص؛ امکان حذف شهر با کشیدن به چپ (Swipe)
  - دکمه جابه‌جایی سریع بین **نمایش لیست** و **نقشه پویا**
- **نقشه تعاملی برداری (Interactive Vector World Map)**
  - نقشه کاملاً آفلاین **Natural Earth 110m** شامل مرز دقیق **۱۷۶ کشور جهان** (حجم فقط ~129 KB)
  - هایلایت کشور انتخاب‌شده به رنگ مشکی، خط نصف‌النهار قرمز مرجانی و پین روی مختصات واقعی شهر
  - هاشور مورب پویا روی کشورهایی که در حال حاضر در تاریکی شب هستند
  - قابلیت بزرگ‌نمایی و جابه‌جایی (Pan & Pinch-to-Zoom)، لمس مستقیم شهرها و اسکرول‌خط‌کش افقی **UTC** (`UTC-12` تا `UTC+14`)
- **جستجو و مدیریت شهرها (Explore Cities)**
  - بیش از **۵۶ شهر مهم جهان** از جمله **تهران**، لس‌آنجلس، نیویورک، لندن، توکیو، سیدنی، الجزیره، دبی، پاریس، برلین، قاهره و...
  - جستجو بر اساس نام شهر، کشور یا منطقه زمانی (`UTC+3:30`) و فیلتر قاره‌ها
- **کاملاً آفلاین و بدون تبلیغات**
  - بدون هیچ ردیاب، بدون نیاز به اینترنت و بدون جمع‌آوری اطلاعات کاربر؛ تمامی تنظیمات فقط روی گوشی شما ذخیره می‌شوند.

</div>

---

## Screenshots Gallery / گالری تصاویر

<div align="center">
  <img src="docs/screenshots/showcase_dark_search.png" alt="OLED Dark Mode & Explore Cities" width="96%" />
</div>

<br/>

| Focus Clock (Light) | Focus Clock (OLED Dark) | World Time List | Interactive Map | Explore Cities |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_focus_clock_light.png" width="160"/> | <img src="docs/screenshots/02_focus_clock_dark.png" width="160"/> | <img src="docs/screenshots/03_world_list.png" width="160"/> | <img src="docs/screenshots/04_world_map.png" width="160"/> | <img src="docs/screenshots/05_explore_search.png" width="160"/> |

---

## 📦 Download / دانلود

The latest **signed Android APK** and **Google Play App Bundle (`.aab`)** are built, verified with `apksigner`, and published automatically to **GitHub Releases**:

👉 **[Download World Time Signed APK (Latest Release)](https://github.com/poryarastegar813-boop/world-time/releases/latest)**

<div dir="rtl">

برای دانلود مستقیم و نصب روی گوشی اندروید، وارد صفحه **[Releases](https://github.com/poryarastegar813-boop/world-time/releases/latest)** شوید و فایل **`world-time-v1.0.0-signed.apk`** را دانلود و نصب کنید. فایل **`world-time-v1.0.0-signed.aab`** نیز برای بارگذاری در **Google Play Console** آماده است.

</div>

---

## Build & Run Locally

```bash
git clone https://github.com/poryarastegar813-boop/world-time.git
cd world-time

flutter pub get
flutter analyze
flutter test

# Run on device / emulator
flutter run

# Build Android Release APK & AAB
flutter build apk --release
flutter build appbundle --release

# Build Web
flutter build web --release

# Build iOS (macOS + Xcode)
flutter build ipa --release
```

---

## Signing for Google Play & App Store

1. **Custom Play Store Keystore (GitHub Secrets):**  
   By default, GitHub Actions generates a valid release certificate and signs the downloadable APK/AAB automatically. Before submitting to **Google Play**, create your own permanent upload keystore and add these 4 secrets under **Settings → Secrets and variables → Actions**:
   - `KEYSTORE_BASE64` — Base64-encoded `.jks` keystore file
   - `KEYSTORE_PASSWORD` — Keystore password
   - `KEY_ALIAS` — Key alias
   - `KEY_PASSWORD` — Key password
2. **Application ID & Privacy Policy:**
   - Update `applicationId` in `android/app/build.gradle.kts` (`app.worldtime.world_time`).
   - Host or link [`PRIVACY.md`](PRIVACY.md) as your Privacy Policy URL.
3. **iOS App Store:**
   - Open `ios/Runner.xcworkspace` in Xcode on macOS, configure your Bundle Identifier & Signing Team, and run `flutter build ipa --release`.

---

## Credits & License

- Map polygons: [Natural Earth](https://www.naturalearthdata.com/) 110m Admin 0 Countries (Public Domain)
- Typography: [Inter](https://rsms.me/inter/) (SIL Open Font License)
- Timezone rules: IANA Time Zone Database via Dart [`timezone`](https://pub.dev/packages/timezone)
- Licensed under the **MIT License** — see [`LICENSE`](LICENSE).
