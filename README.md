# FreshDrop v13 — Signed Universal APK & PHP/MySQL Web Panel

> Private repository for **FreshDrop — Pure Water, Healthy Life**.

## Direct Downloads (v13)
| File | Description | Direct Link |
|---|---|---|
| **`FreshDrop_Signed_v13.apk`** | **Single Universal Signed Android APK** (`com.freshdrop.app`, v13.0.0+13 — Airy sky-blue water splash, Opus clear-voice P2P calling, Slide-to-Answer only, NO call notifications!) | [Download APK](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Signed_v13.apk) |
| **`FreshDrop_Server_v13.zip`** | Complete PHP 8+ & MySQL Web Panel (Customer Deposits & Jars tab, Admin SMTP + OTP Email Template editor, live 3-language EN/HI/MR auto-translator, dynamic favicon + `manifest.php`, deep-ocean Delivery Track UI, glossy Profiles, auto-GPS & auto-redirect after order) | [Download Server ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Server_v13.zip) |

## What's Fixed & New in v13
- **Single Clean Call Answer Control + Zero Call Notifications:**
  - Removed the duplicate **"Tap to Pick Up"** button on incoming calls — ONLY the green draggable **Slide to Answer →** slider + red Decline button remain.
  - Stopped sending notifications when placing a call across `api/voice.php`, `fd_rtc.js`, `assets/notify.js`, and Android `FreshDropBgService.kt` (direct live ring only; Order & Chat notifications remain active).
- **Clear-Voice Calling Audit & Opus FEC Tuning:**
  - Added `preferOpusClearVoice(sdp)` (`stereo=0;useinbandfec=1;usedtx=0;maxaveragebitrate=48000;ptime=20`) on both Offer & Answer SDP.
  - Added `cleanupPeer()` to prevent stale mic/stream leaks, `accepting` guard against concurrent accept/poll races, `defaultMuted = false`, and `onconnectionstatechange` audio replay.
- **Simple Admin Tab — Customer Deposits & Jars:**
  - New dedicated **🫙 Customer Deposits & Jars** tab under *Team & Finance* showing every customer's **Jars Held**, **Returned**, **Refundable Deposit (₹)**, **Orders / Last Order**, live KPI cards, search, `"Only holding jars"` filter, CSV export, `± Adjust` modal & 1-click WhatsApp reminder.
- **Complete 3-Language Auto-Translator (`EN / हिं / मर`):**
  - New `assets/js/fd_i18n_auto.js` using a fast offline dictionary + `MutationObserver` that automatically translates **past and future dynamically rendered text** across Customer, Rider & Admin panels with 1-tap `EN | हिं | मर` switchers.
- **Airy Sky-Blue Water Splash & Onboarding Redesign:**
  - Brand-new floating **20L Jar & Mineral Bottles** hero image (`water-splash-sky.jpg`) on an airy sky-blue/white canvas (`#d8f0ff → #ffffff`) with rounded white bottom sheet and pill CTA — live across both Flutter APK & Web PWA.
- **Deep-Ocean Delivery Tracking Redesign:**
  - Full-width live zoomable Leaflet map at top with floating Back/Share buttons + floating **white ETA card** (`#order · date`, status, bold ETA), overlapping curved **deep-ocean navy drawer** with glowing cyan 4-stage progress track, frosted rider card, In-App Call / Masked Chat, copyable OTP box & itemized bill breakdown.
- **Glossy Theme-Based Profile Pages & Admin Settings:**
  - Upgraded **Customer Profile** & **Rider Profile** with gradient hero banners, circular avatar + camera badge, quick stat pills & grouped icon-tile cards.
  - Upgraded **Admin Settings** with glossy hero header, sticky Save bar, and **hover/tap `!` info tooltip badges** on EVERY input field explaining its exact function.
- **Admin Email OTP SMTP Settings & Editable Template:**
  - Configure `smtp_host`, `smtp_port`, `smtp_secure`, `smtp_user`, `smtp_pass`, `smtp_from_name`, `otp_subject`, and `otp_template` (`{{OTP}}`, `{{NAME}}`, `{{STORE}}`, `{{MINS}}`) directly from Admin Panel + **✉ Test Send** button. Direct-sends OTP to the linked email without ever exposing the OTP on the login screen.
- **Changeable Favicon Across Apps, Manifest & Notifications:**
  - Added dynamic **`manifest.php`**, wired live Admin-editable favicon into all 3 apps, Web Notification API (`icon` & `badge`), toast cards, and instant live tab refresh on upload.
- **Auto-Location Always On Open & Order Auto-Redirect:**
  - Silently refreshes GPS location **every time** the Customer App opens (no one-time/empty-address gate).
  - Order confirmation popup now **automatically redirects to Track Order (`#track-<id>`)** after a smooth 2-second countdown.
