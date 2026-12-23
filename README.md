# FreshDrop v10 — Signed Universal Android APK & PHP/MySQL Web Panel

> Private repository for **FreshDrop — Pure Water, Healthy Life**.

## Direct Downloads (v10)
| File | Description | Direct Link |
|---|---|---|
| **`FreshDrop_Signed_v10.apk`** | **Single Universal Signed Android APK** (`com.freshdrop.app`, v10.0.0+10) | [Download APK](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Signed_v10.apk) |
| **`FreshDrop_Server_v10.zip`** | Complete updated PHP 8+ & MySQL Web Panel (Customer, Rider, Admin, GST Invoice, Branding CRUD) | [Download Server ZIP](https://github.com/Vrushabh-Pol/freshdrop-v8/raw/main/downloads/FreshDrop_Server_v10.zip) |

## What's New in v10
- **Fixed ₹200 vs ₹500 Collection Mismatch + Detailed Bill Breakdown:** Rider app now defaults empty-jar count to `expected_empties` for Exchange orders (so 2 × 50L Exchange jars at ₹200 shows **Collect ₹200**, not ₹500!). Full itemized bill breakdown (Subtotal, Delivery, Discount, Upfront New Jar Deposit, Missing Empty Jar Deposit, Total, Already Paid, Net to Collect) appears identically across Customer, Rider, and Invoice.
- **Unbreakable Mock Call & Mock Live Chat:** Dual-mode local + server engine works instantly even offline or if CSRF/network glitches occur, with realistic ringing + vibration, working Speaker/Mute/End controls, automatic phone masking, and smart contextual auto-replies. Added **Mock Chat** button on Customer Home and **Mock Call / Mock Chat** buttons inside Rider Profile.
- **Admin Branding & Media CRUD (`🎨 App Icon, Splash & Media`):** Upload/replace/reset **App Icon, Favicon, Splash Screen image, Tour Slides, Hero Banner, Rider Banner, Default Rider Avatar**, and manage a **Custom Media Library**. Syncs dynamically across Web Apps & Flutter Splash Screen via `/api/branding.php`.
- **Professional GST Tax Invoice:** Modern A4/mobile print-ready GST invoice shared by Customer & Admin with **GSTIN, HSN (`2201`), CGST+SGST or IGST, Inclusive/Exclusive toggle, Non-Taxable Refundable Deposit separation, Amount in Words, Terms & Authorized Signatory**, all editable in Admin Settings.
- **Full-Page & Fullscreen Maps Across All 3 Apps:** Admin **Live Fleet Map** fills the entire screen beside the sidebar menu bar with floating controls & legend. Customer & Rider maps now have **zoom buttons (`+ / -`), smooth pan/pinch/scroll zoom**, and a **⛶ Full Map** toggle.
