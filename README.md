# FreshDrop v12 — Signed Universal APK & PHP/MySQL Web Panel

> Private repository for **FreshDrop — Pure Water, Healthy Life**.

## Direct Downloads (v12)
| File | Description | Direct Link |
|---|---|---|
| **`FreshDrop_Signed_v12.apk`** | **Single Universal Signed Android APK** (`com.freshdrop.app`, v12.0.0+12 — Native Bluetooth/Speaker/Earpiece audio routing!) | [Download APK](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Signed_v12.apk) |
| **`FreshDrop_Server_v12.zip`** | Complete PHP 8+ & MySQL Web Panel (Persistent WebRTC Audio, Slide-to-Answer, Live Scratch Canvas, Mobile Admin Map z-index fix, OTP Live 5s Auto-Refresh, Strict Login Security & Smooth Animations) | [Download Server ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Server_v12.zip) |

## What's Fixed & New in v12
- **Fixed Silent Received Call Audio (100% Audible!):**
  - Moved `<audio id="fd-remote-audio-persist">` onto `document.body` (outside `#fd-call-ov`) so switching from Ringing → Connected never destroys `srcObject`!
  - Explicitly unlocks & calls `.play()` inside the user gesture (`Slide to Answer` / `Accept`) and on `ontrack`, with mic constraint fallback.
- **Native Bluetooth, Speaker & Earpiece Audio Routing:**
  - Added native Android `AudioManager` routing (`MODE_IN_COMMUNICATION`, `setCommunicationDevice` on API 31+, `startBluetoothSco`/`isSpeakerphoneOn` on API 24–30) + Web `setSinkId` fallback.
  - Added `BLUETOOTH` / `BLUETOOTH_CONNECT` permissions in `AndroidManifest.xml`.
  - Call screen displays a 3-way **📱 Earpiece / 🔊 Speaker / 🎧 Bluetooth** selector (auto-detects & selects connected Bluetooth headset!).
- **Modern Call Animations & Recording Notice:**
  - Draggable green **Slide to Answer →** pill (plus Tap to Pick Up fallback), animated pulsing avatar rings, live bouncing equalizer bars, red hang-up button with bounce feedback, and visible **`● Calls may be recorded for quality & safety checks`** disclosure badge.
- **Live Finger-Scratch Canvas Scratch Card:**
  - Real metallic gold foil `<canvas>` modal — rub your finger or mouse to scratch away foil with live `%` progress, haptic vibration, peel fade & confetti burst!
- **Admin Mobile Map Menu Fix:**
  - Fixed z-index stacking (`.sidebar: 1200`, `.backdrop: 1150`, `.topbar: 1100`, isolated `#fleet-map` context) so opening the menu bar on mobile over the map always renders cleanly on top!
- **Testing OTP Live Auto-Refresh:**
  - **Admin → Settings → Testing OTP Monitor** now auto-refreshes every **5 seconds** with a `● LIVE 5s` badge, timestamp & manual `↻` button.
- **Strict Login Security & Smooth Animations:**
  - Tightened brute-force lockout to **5 tries / 15 min** across Customer, Rider & Admin logins, timing-safe dummy `password_verify` checks, and Admin login success/failure IP audit logging.
  - Added smooth GPU-accelerated view/card/button transitions (respecting `prefers-reduced-motion`).
