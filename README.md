# FreshDrop v11 — Signed Universal APK, Desktop Workflows & PHP/MySQL Web Panel

> Private repository for **FreshDrop — Pure Water, Healthy Life**.

## Direct Downloads (v11)
| File | Description | Direct Link |
|---|---|---|
| **`FreshDrop_Signed_v11.apk`** | **Single Universal Signed Android APK** (`com.freshdrop.app`, v11.0.0+11 — Customer, Rider & **Admin Panel**) | [Download APK](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Signed_v11.apk) |
| **`FreshDrop_Server_v11.zip`** | Complete hardened PHP 8+ & MySQL Web Panel (includes `fd_rtc.js`, locked batched WebRTC ICE, full-screen HD splash/intro, GST Invoice, Branding CRUD & `branding_get` fix) | [Download Server ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Server_v11.zip) |

## What's Fixed & New in v11
- **100% Fixed Call & Mock Chat Buttons (`assets/js/fd_rtc.js`):**
  - Removed the regex lookbehind (`(?<!\d)`) that crashed parsing on older Android WebViews & iOS Safari.
  - Renamed script from `call_chat.js` → **`fd_rtc.js`** so firewalls/ad-blockers never block the file.
  - Added **batched + MySQL-locked ICE candidate exchange** in `api/voice.php` so real P2P WebRTC voice calls never drop candidates during negotiation.
  - Zero silent failures: explicit user alert if module is ever missing.
- **Full-Screen HD Image Splash & Intro Screens Across ALL Apps & Panels:**
  - Customer Splash & Onboarding Tour, Rider Splash & Login, Admin Login (frosted glass over HD water background), and Flutter App Splash (`assets/images/splash_bg.jpg`, live-overridden from Admin Branding!).
- **Security Hardening:**
  - Hardened root `.htaccess` (blocks `config.php`, `.sql`, `.log`, `.env`, dotfiles; security headers).
  - Hardened `uploads/.htaccess` (blocks PHP, scripts, HTML & SVG execution).
  - Added `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, and stripped `X-Powered-By` in `includes/bootstrap.php`.
  - Restricted Branding uploads to safe raster images (`PNG, JPG, WEBP, GIF` — SVG blocked against XSS).
- **Flutter Admin Panel + Windows & macOS Desktop Builds:**
  - Added **Admin Management Panel** right inside the Flutter role picker (alongside Customer & Driver/Rider).
  - Added **`.github/workflows/build_desktop.yml`** to build native **Windows** and **macOS** desktop apps for free on GitHub Actions (`Actions → Build Desktop Apps → Run workflow`).
