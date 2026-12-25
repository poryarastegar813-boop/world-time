<div align="center">

<img src="assets/icons/app_icon.png" width="88" alt="World Time App Icon" style="border-radius: 20px;" />

# World Time · ساعت جهانی

**A modern monochrome time management suite — World Clock, 176-Country Live Map, Alarm, Stopwatch, Count-Up & Countdown Timer.**  
**اپلیکیشن مدرن و مینیمال مدیریت زمان — ساعت جهانی، نقشه زنده ۱۷۶ کشور، آلارم، کرنومتر، تایم‌شمار و تایمر معکوس**

<br/>

[![Download v2.0.0 Signed APK](https://img.shields.io/badge/Download%20v2.0.0-Signed%20APK-000000?style=for-the-badge&logo=android&logoColor=white)](https://github.com/poryarastegar813-boop/world-time/releases/latest)
[![GitHub Actions CI](https://github.com/poryarastegar813-boop/world-time/actions/workflows/ci.yml/badge.svg)](https://github.com/poryarastegar813-boop/world-time/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Languages](https://img.shields.io/badge/Languages-فارسی%20RTL%20%7C%20English%20LTR-111111?style=flat-square)](https://github.com/poryarastegar813-boop/world-time)
[![License: MIT](https://img.shields.io/badge/License-MIT-555555?style=flat-square)](LICENSE)

<br/>

<img src="docs/store_assets_fa/fa_hero_1600x1200.png" alt="ساعت جهانی v2.0.0 — کرنومتر، آلارم، نقشه زنده و ساعت اصلی" width="100%" />

</div>

---

## فهرست / Contents

- [دانلود نسخه امضاشده v2.0.0 / Download](#-دانلود-نسخه-امضاشده--download)
- [معرفی کامل فارسی](#-معرفی-کامل-اپلیکیشن)
- [شات‌های تبلیغاتی فارسی](#-گالری-شات‌های-فارسی)
- [English Overview](#english-overview)
- [Store & Press Kit Assets](#store--press-kit-assets)

---

## 📦 دانلود نسخه امضاشده / Download

👉 **[دانلود مستقیم World Time v2.0.0 Signed APK از GitHub Releases](https://github.com/poryarastegar813-boop/world-time/releases/latest)**

- **`world-time-v2.0.0-signed.apk`** — نصب مستقیم روی گوشی اندروید (امضاشده و تاییدشده با `apksigner`)
- **`world-time-v2.0.0-signed.aab`** — باندل رسمی آماده بارگذاری در **Google Play Console**

---

<div dir="rtl">

## 🇮🇷 معرفی کامل اپلیکیشن

**ساعت جهانی (World Time v2.0.0)** یک اپلیکیشن متن‌باز، کاملاً آفلاین و با طراحی مینیمال مونوکروم برای مدیریت دقیق زمان است که با **Flutter** برای **اندروید**، **iOS** و **وب** ساخته شده است.

### امکانات جدید و کامل نسخه ۲.۰

1. **دوزبانه کامل با انتخاب زبان در ورود (Onboarding)**
   - هنگام اولین ورود، کاربر می‌تواند بین **فارسی (راست‌به‌چپ با فونت آفلاین وزیرمتن / Vazirmatn)** و **انگلیسی (چپ‌به‌راست با فونت Inter)** انتخاب کند.
   - تغییر زبان در هر لحظه از داخل صفحه **کاوش شهرها (`FA / EN`)** امکان‌پذیر است.
2. **ساعت جهانی و صفحه Focus Clock**
   - نمایش بسیار بزرگ ساعت و دقیقه (`HH` / `MM`)، تاریخ بومی و ثانیه‌شمار عمودی متحرک
   - سوییچ سریع **`12h` / `24h`** و سوییچ **`Focus | List | Map`** در نوار بالا
   - محاسبه آفلاین مدت روشنایی روز (`روشنایی : 9h 53m`) و ساعت دقیق طلوع و غروب خورشید
   - تغییر فوری تم **روشن مونوکروم ↔ تاریک OLED** با لمس لوگوی دایره‌ای مشکی بالا
3. **نقشه تعاملی برداری تمام ۱۷۶ کشور جهان**
   - مرز واقعی و کاملاً آفلاین **۱۷۶ کشور** بر اساس دیتاست **Natural Earth 110m**
   - نمایش **برچسب ساعت زنده روی کشورها** با جلوگیری هوشمند از هم‌پوشانی + امکان لمس مستقیم **هر کشوری** (ایران، فرانسه، برزیل، ژاپن، آمریکا و...) برای دیدن ساعت، اختلاف UTC و نام پایتخت به فارسی/انگلیسی
   - هاشور مورب پویا روی مناطق در حال شب بر اساس موقعیت لحظه‌ای خورشید
   - خط نصف‌النهار قرمز مرجانی، بزرگ‌نمایی (Zoom / Pan) و خط‌کش افقی **`UTC-12` تا `UTC+14`**
4. **مدیریت آلارم (`Alarms`)**
   - ساخت، ویرایش، فعال/غیرفعال و حذف (Swipe) آلارم‌ها با چرخ انتخاب ساعت/دقیقه
   - برچسب دلخواه، تکرار هفتگی روزها (`ش ی د س چ پ ج`)، لرزش، و نمایش زنده **«آلارم بعدی تا X ساعت و Y دقیقه دیگر»**
   - صفحه هشدار تمام‌صفحه هنگام رسیدن زمان آلارم با دکمه‌های **چرت ۵ دقیقه (Snooze)** و **خاموش کردن (Dismiss)**
   - *(نکته فنی: هشدار داخل اپلیکیشن بدون نیاز به پلاگین اضافه روی اندروید، iOS و وب فعال است و برای زنگ زدن در پس‌زمینه/صفحه قفل در نسخه بعدی می‌توان سرویس exact-alarm بومی اندروید را اضافه کرد.)*
5. **کرنومتر (`Stopwatch`)**
   - دقت صدم ثانیه (`00:00.00`) با حلقه درجه‌بندی مینیمال و نشانگر قرمز مرجانی
   - ثبت نامحدود دورها (**Lap**) با علامت‌گذاری **سریع‌ترین** و **کندترین** دور
6. **تایم‌شمار (`Count-Up Session Timer`)**
   - شمارنده رو به بالا با عنوان جلسه دلخواه (مثلاً مطالعه، ورزش، تمرکز)
   - هدف زمانی اختیاری (`15m`, `30m`, `45m`, `60m`, `90m` یا بدون هدف) و ثبت **نشان‌های میانی (Checkpoints)**
7. **تایم‌شمار معکوس (`Countdown Timer`)**
   - چرخ تنظیم ساعت/دقیقه/ثانیه و دکمه‌های زمان آماده (`1m`, `5m`, `10m`, `15m`, `25m`, `45m`, `1h`)
   - حلقه پیشرفت شعاعی، نمایش ساعت دقیق پایان (`پایان: 14:35`)، دکمه **`+۱ دقیقه`** و هشدار پایان با امکان شروع مجدد
8. **کاوش ۵۶+ شهر جهان**
   - جستجو هم با حروف **فارسی** (`تهران`، `ایران`، `لندن`) و هم **انگلیسی** یا آفست **`UTC+3:30`**
   - فیلتر قاره‌ها و نمایش روز نسبی (`امروز` / `فردا` / `دیروز`)
9. **۱۰۰٪ آفلاین، سبک و بدون تبلیغات**
   - بدون جمع‌آوری داده، بدون تبلیغات و بدون ردیاب؛ تمامی تنظیمات و آلارم‌ها فقط روی دستگاه کاربر ذخیره می‌شوند.

</div>

---

## 🖼 گالری شات‌های فارسی

<div align="center">
  <img src="docs/store_assets_fa/fa_feature_graphic_1024x500.png" alt="بنر گرافیکی فارسی ساعت جهانی برای کافه‌بازار، مایکت و گوگل‌پلی" width="96%" />
</div>

<br/>

| ساعت اصلی | نقشه ۱۷۶ کشور | آلارم‌ها | کرنومتر و تایمرها | انتخاب زبان در ورود |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/store_assets_fa/fa_store_01_clock.png" width="160"/> | <img src="docs/store_assets_fa/fa_store_02_map.png" width="160"/> | <img src="docs/store_assets_fa/fa_store_03_alarm.png" width="160"/> | <img src="docs/store_assets_fa/fa_store_04_timers.png" width="160"/> | <img src="docs/store_assets_fa/fa_store_05_onboarding.png" width="160"/> |

---

## English Overview

**World Time v2.0.0** is an open-source, 100% offline **time management suite** built with **Flutter** for Android, iOS, and Web.

- **Bilingual Onboarding & RTL Support:** Pick **فارسی (Persian RTL with Vazirmatn)** or **English (LTR with Inter)** on first launch, and toggle anytime inside Explore.
- **World Clock & Focus Clock:** Stacked tabular numerals, animated rolling seconds wheel, `12h/24h` switch, offline NOAA sunrise/sunset duration, and **Light Monochrome ↔ OLED Dark Mode**.
- **Interactive 176-Country Vector Map:** Tap **any country on Earth** (exact polygon hit-testing) to inspect live local time, UTC offset, and capital. Live collision-free clock badges, dynamic night hatching, coral-red meridian line, and scrollable `UTC-12` … `UTC+14` ruler.
- **Alarms:** Wheel-picker creator, custom labels, weekly repeat days, vibrate toggle, live *"Next alarm in…"* readout, swipe-to-delete, and full-screen in-app ringing overlay with Snooze 5m & Dismiss.
- **Timer Hub (`Stopwatch | Count-Up | Countdown`):**
  - **Stopwatch:** Centisecond precision, radial dial progress, fastest/slowest lap highlights.
  - **Count-Up:** Editable session title, optional target goals (`15m–90m`), checkpoint markers.
  - **Countdown:** H/M/S wheel picker, quick presets (`1m–1h`), live ETA, `+1m` boost, completion alert.
- **Explore 56+ Global Cities:** Search in English, Persian, or UTC offset with continent chips.

<div align="center">
  <img src="docs/store_assets/dribbble_hero_1600x1200.png" alt="World Time English Hero Showcase" width="90%" />
</div>

---

## Store & Press Kit Assets

- **Persian Store & Marketing Kit** (`1080×1920` panels, `1024×500` feature graphic, `1600×1200` hero): [`docs/store_assets_fa/`](docs/store_assets_fa)
- **English Store & Marketing Kit** (`1080×1920` panels, `1024×500` feature graphic, `1600×1200` hero, Light/Dark split): [`docs/store_assets/`](docs/store_assets)
- **Raw 2× Retina App Screenshots:** [`docs/screenshots_fa/`](docs/screenshots_fa) & [`docs/screenshots/`](docs/screenshots)

---

## Build & Run Locally

```bash
git clone https://github.com/poryarastegar813-boop/world-time.git
cd world-time

flutter pub get
flutter analyze
flutter test

flutter build apk --release
flutter build appbundle --release
flutter build web --release
```

### Custom Release Signing (Google Play)

GitHub Actions automatically builds, verifies (`apksigner`), and publishes a signed APK & AAB on every `main` / `v*` push. To sign with your own permanent Play Store upload keystore, configure these 4 repository secrets under **Settings → Secrets and variables → Actions**:
`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.

---

## Credits & License

- Map data: [Natural Earth](https://www.naturalearthdata.com/) 110m Admin 0 Countries (Public Domain)
- Fonts: [Inter](https://rsms.me/inter/) & [Vazirmatn](https://github.com/rastikerdar/vazirmatn) (SIL Open Font License)
- Timezone database: IANA via Dart [`timezone`](https://pub.dev/packages/timezone)
- License: [MIT](LICENSE)
