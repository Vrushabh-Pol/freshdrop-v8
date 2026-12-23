# 💧 FreshDrop v8 — Super Easy Step-by-Step Setup Guide (100% Free Options)

Follow these simple steps in order. No coding needed!

---

## Step 1: Upload the Web Server (PHP + MySQL Backend & Web Admin Panel)
1. Download **`FreshDrop_Server_v8.zip`**.
2. Open your hosting panel (**InfinityFree** `htdocs/` or **XAMPP** `htdocs/freshdrop/`).
3. Upload & extract all files inside **`FreshDrop_Server_v8.zip`** (keep your existing `uploads/` folder if upgrading).
   - Every single line and function from `freshdrop7.zip` is preserved — **nothing removed!**

## Step 2: Run the New Setup & Database Manager Page (`/setup.php`)
1. Open in your browser: **`https://yourdomain.com/setup.php`**
2. Enter the default Setup PIN: **`123123`** *(change it right away inside the page!)*
3. Check / edit your **MySQL Database Credentials** (`DB Host`, `DB Name`, `DB User`, `DB Pass`).
4. Click **🧪 Test DB Connection** — verify you see green **Connected**.
5. Click **🔧 Verify / Repair Schema v7** — creates/updates all tables automatically.
6. Click **💾 Save All Configuration** — saves securely to `config_local.php` and syncs to MySQL.

## Step 3: Add Razorpay Payment Gateway (Zero App Rebuild!)
1. Sign up free at **razorpay.com** → Dashboard → **Settings → API Keys → Generate Key** (start in **Test Mode**, switch to Live later).
2. Paste **Razorpay Key ID** (`rzp_test_...` or `rzp_live_...`) and **Key Secret** into either:
   - **`https://yourdomain.com/setup.php`** → Razorpay section, **OR**
   - **Admin Panel → All Settings & DB Reset → Razorpay section**.
3. Save! Online Checkout (UPI/GPay/PhonePe/Cards/NetBanking), Wallet Recharge & Split Payments turn on **instantly** in the Android/iOS apps with zero rebuild!

## Step 4: Install the Signed Android App (`.apk`)
1. Download **`FreshDrop_Signed_v8.apk`** to your Android phone.
2. Tap it to install (allow *"Install from unknown sources"* if prompted).
3. On first open:
   - Watch the animated **FreshDrop** splash screen.
   - Tap **Allow All & Continue** to grant **Location (GPS), Microphone (clear-voice masked call), Notifications, Camera & Storage/Photos**.
   - Pick **Login as Customer** or **Use as Driver / Rider**!
   - Tap the small **⚙ gear icon** on the role screen anytime if you move to a new domain (default: `https://freshdrop.zya.me`).
   - Inside the app, tap the small floating **tune pill** (top-right) anytime to **Switch Customer ↔ Driver**, **Re-detect GPS**, or **Reload**.

## Step 5: Build & Install the iOS App (iPhone)
> **Important Note on Apple iOS Signing:** Linux servers cannot produce an Apple-signed installable `.ipa` (Apple requires macOS + Xcode + an Apple Developer account — **$99/yr** for App Store/TestFlight or **free personal Apple ID** for 7-day sideload via AltStore/Sideloadly).

### Free Option A: Build Unsigned `.ipa` Automatically on GitHub Actions
1. Create a free account at **github.com** and create a new repository.
2. Upload the contents of **`FreshDrop_Flutter_Source_v8.zip`** to that repo (including the hidden `.github/workflows/` folder).
3. Go to the **Actions** tab → click **Build FreshDrop iOS IPA (Unsigned)** → **Run workflow**.
4. In ~6 minutes, download **`FreshDrop-iOS-Unsigned-IPA`** from Artifacts.
5. Install on your iPhone using free **Sideloadly** or **AltStore** (with your free Apple ID), or sign with Xcode + paid Apple Developer account for TestFlight / App Store.

### Free Option B: Free iOS Fullscreen App (Instant — Zero Apple Fee)
- Open `https://yourdomain.com/customer/` (or `/rider/`) in **Safari** → tap **Share** → **Add to Home Screen** (runs fullscreen with no browser bar!).

## Step 6: Test Clear-Voice Masked Calling & Zero-Delay Live Chat
1. Open **Customer** & **Driver/Rider** apps (needs **HTTPS** on your server so WebRTC microphone is allowed!).
2. Allow **Microphone** when prompted.
3. Calls use **HD 48kHz Opus + Echo Cancellation + Noise Suppression + Auto Gain Control** with 4 free STUN servers — neither side ever sees the other's phone number!
4. Live Shop Support Chat uses **`/api/helpdesk.php`** (no `"chat"` word so InfinityFree & ad-blockers won't block it!) with **instant 0ms cross-tab sync + 1.5s live polling**.

## Step 7: Optional Free Upgrades (5 Minutes Each)
- **Free Google Sign-In:** console.cloud.google.com → APIs & Services → Credentials → Create OAuth **Web Application** Client ID → add your domain under *Authorised JavaScript origins* → paste in Admin Settings.
- **Free Email OTP (Gmail SMTP):** Google Account → Security → 2-Step Verification → **App Passwords** → paste 16-char password in `/setup.php`.
- **Free Background Ring Push (`ntfy.sh`):** Pick random topic names (e.g. `freshdrop-admin-x92k8m`), save in `/setup.php`, and subscribe in the free **ntfy** mobile app!
- **Free 5:00 AM Subscription Cron:** Copy the Cron URL from Admin Panel → Settings into **cron-job.org** (daily at 5:00 AM IST).

## Important Keystore Backup Reminder
Keep **`android/app/freshdrop-release.jks`** and **`android/key.properties`** (inside `FreshDrop_Flutter_Source_v8.zip`) safe! You need the same keystore to publish future APK updates over the existing app (and for Google Play upload).
