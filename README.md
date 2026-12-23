# FreshDrop v9 — Signed Universal Android APK, iOS Source & PHP/MySQL Server

> Private repository for **FreshDrop — Pure Water, Healthy Life**.

## Direct Downloads (v9)
| File | Description | Direct Link |
|---|---|---|
| **`FreshDrop_Signed_v9.apk`** | **Single Universal Signed Android APK** (`com.freshdrop.app`, v9.0.0) — works on ARM64, ARMv7 & x86_64 phones | [Download APK](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Signed_v9.apk) |
| **`FreshDrop_Server_v9.zip`** | Complete updated PHP 8+ & MySQL backend (Customer, Rider, Admin + `/setup.php` + `/api/voice.php`) | [Download Server ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Server_v9.zip) |
| **`FreshDrop_Flutter_Source_v9.zip`** | Complete Flutter project source (Android + iOS + GitHub Actions workflows) | [Download Source ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Flutter_Source_v9.zip) |

## What's New in v9
- **Single Universal Signed APK** — removed separate ARM64/ARMv7 split APKs.
- **100% Fixed In-App Masked Calling & Live Chat** — bidirectional WebRTC ICE candidate exchange + queuing, HD 48kHz Opus audio, mute & speaker controls, WAF-safe `/api/voice.php` & `/api/messages.php`, instant `BroadcastChannel` + fast polling, optional TURN server config.
- **Real Out-of-App Native OS Notifications (Swiggy-Style)** — sticky Kotlin foreground service (`FreshDropBgService.kt`) polls orders, chat & incoming calls using session cookies even when minimized/closed, with loud ringtone + full-screen call intent & deep-link tap routing (`#call-ID`, `#track-ID`, `#shopchat`, `#orders`). Fake in-app toast popups are suppressed inside the APK.
- **Run in Background Permission** — added "Unrestricted Battery / Run in Background" permission request on the onboarding Permissions screen.
- **Draggable Quick Controls Pill (Hidden by Default)** — individual On/Off toggle in both Customer and Rider Profile/Settings; drag anywhere and position is remembered.
- **Zero Demo Credentials & Admin-Only Testing OTPs** — removed demo login hints from Customer, Rider, and Admin screens; recent testing OTPs appear exclusively in **Admin → Settings → Testing OTP Monitor** (Super Admin only).
- **Persistent Virtual Demo Rider** — survives Admin `reset_database` with joystick, speed slider & auto-drive intact.
- **HD Rider Images Everywhere** — new `rider-avatar-hd.jpg` & `rider-banner-hd.jpg` across Rider App, Customer Tracking, Admin Panel & Flutter Role Picker.
- **Glossy Floating Water-Drop Bottom Nav & Gap Fix** — modern white floating pill nav with popping 3D blue active water-drop bubble, top status-bar gap removed (`body.in-flutter`), and "Install App" tab hidden inside the APK.

## Easy Deployment Steps
1. Upload & extract **`FreshDrop_Server_v9.zip`** onto your PHP/MySQL host (`htdocs/freshdrop` or `public_html`), keeping your live `config.php` database credentials (or configure via `/setup.php`).
2. Download and install **`FreshDrop_Signed_v9.apk`** on any Android phone.
3. On first launch, tap **Allow All & Continue** and allow **Unrestricted battery usage** so background notifications, incoming masked calls, and rider GPS keep working when minimized/closed.
4. For **iOS**: run the included `.github/workflows/build_ios.yml` workflow on GitHub Actions (macOS runner) and sign via Xcode / Apple Developer account.
