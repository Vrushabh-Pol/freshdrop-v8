package com.freshdrop.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.location.LocationManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.webkit.CookieManager
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * FreshDrop v9 sticky background service:
 * - Shows a silent ongoing status notification so Android keeps the service alive.
 * - Polls /api/notifications.php and /api/voice.php every few seconds using WebView session cookies.
 * - Fires real native OS notifications (Orders, Live Chat, and full-screen ringing Masked Calls).
 * - Optionally broadcasts Rider GPS location while logged in and location permission is granted.
 */
class FreshDropBgService : Service() {

    companion object {
        const val PREFS = "fd_bg_prefs"
        const val CH_SERVICE = "freshdrop_service"
        const val CH_ORDERS = "freshdrop_orders"
        const val CH_CHAT = "freshdrop_chat"
        const val CH_CALLS = "freshdrop_calls"
        const val SERVICE_NOTIF_ID = 9001

        fun ensureChannels(ctx: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            val svc = NotificationChannel(CH_SERVICE, "FreshDrop Background Sync", NotificationManager.IMPORTANCE_LOW).apply {
                description = "Keeps live alerts, incoming masked calls, and delivery tracking active."
                setShowBadge(false)
            }
            val orders = NotificationChannel(CH_ORDERS, "Order & Delivery Updates", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "New orders, dispatch updates, delivery OTP & offers."
                enableVibration(true)
            }
            val chat = NotificationChannel(CH_CHAT, "Masked Live Chat", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Instant privacy-masked chat messages."
                enableVibration(true)
            }
            val ringUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            val ringAttrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val calls = NotificationChannel(CH_CALLS, "Incoming Masked Calls", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Loud ringing alerts for private in-app calls."
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 700, 350, 700, 350, 700)
                setSound(ringUri, ringAttrs)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            nm.createNotificationChannel(svc)
            nm.createNotificationChannel(orders)
            nm.createNotificationChannel(chat)
            nm.createNotificationChannel(calls)
        }

        fun showOsNotification(ctx: Context, title: String, body: String, route: String, kind: String) {
            ensureChannels(ctx)
            val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val k = kind.lowercase()
            val isCall = k == "call" || route.startsWith("#call-")
            val isChat = k == "chat" || route.contains("chat")
            val channelId = when {
                isCall -> CH_CALLS
                isChat -> CH_CHAT
                else -> CH_ORDERS
            }
            val launch = Intent(ctx, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("fd_route", route)
                putExtra("fd_kind", k)
            }
            val reqCode = ((System.currentTimeMillis() and 0x7FFF) + (if (isCall) 50000 else 0)).toInt()
            val piFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
            val pi = PendingIntent.getActivity(ctx, reqCode, launch, piFlags)

            val builder = NotificationCompat.Builder(ctx, channelId)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(if (title.isBlank()) "FreshDrop" else title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(if (isCall) NotificationCompat.PRIORITY_MAX else NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setContentIntent(pi)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

            if (isCall) {
                val ringUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                builder
                    .setCategory(NotificationCompat.CATEGORY_CALL)
                    .setSound(ringUri)
                    .setVibrate(longArrayOf(0, 700, 350, 700, 350, 700))
                    .setFullScreenIntent(pi, true)
                    .setOngoing(false)
            } else {
                builder.setCategory(if (isChat) NotificationCompat.CATEGORY_MESSAGE else NotificationCompat.CATEGORY_EVENT)
                builder.setDefaults(NotificationCompat.DEFAULT_ALL)
            }

            nm.notify(if (isCall) 9500 else reqCode, builder.build())
        }

        fun start(ctx: Context) {
            try {
                val intent = Intent(ctx, FreshDropBgService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    ctx.startForegroundService(intent)
                } else {
                    ctx.startService(intent)
                }
            } catch (_: Throwable) {}
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private val pool = Executors.newSingleThreadExecutor()
    private var tickCount = 0
    private var running = false

    private val poller = object : Runnable {
        override fun run() {
            if (!running) return
            tickCount++
            pool.execute { pollOnce(tickCount) }
            handler.postDelayed(this, 4500L)
        }
    }

    override fun onCreate() {
        super.onCreate()
        ensureChannels(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startAsForeground()
        if (!running) {
            running = true
            handler.postDelayed(poller, 1500L)
        }
        return START_STICKY
    }

    private fun startAsForeground() {
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val role = prefs.getString("role", "customer") ?: "customer"
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val piFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        val pi = PendingIntent.getActivity(this, 1001, openIntent, piFlags)

        val notif = NotificationCompat.Builder(this, CH_SERVICE)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(if (role == "rider") "FreshDrop Partner Active" else "FreshDrop Alerts Active")
            .setContentText(if (role == "rider") "Receiving orders, calls & live tracking" else "Ready for live updates & private calls")
            .setOngoing(true)
            .setSilent(true)
            .setContentIntent(pi)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val hasLoc = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED ||
                    ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
                var fgsType = ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                if (hasLoc) {
                    fgsType = fgsType or ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
                }
                startForeground(SERVICE_NOTIF_ID, notif, fgsType)
            } else {
                startForeground(SERVICE_NOTIF_ID, notif)
            }
        } catch (_: Throwable) {
            try {
                startForeground(SERVICE_NOTIF_ID, notif)
            } catch (_: Throwable) {}
        }
    }

    private fun getCookie(baseUrl: String): String {
        return try {
            CookieManager.getInstance().getCookie(baseUrl) ?: ""
        } catch (_: Throwable) {
            ""
        }
    }

    private fun httpGet(urlStr: String, cookie: String): String? {
        var conn: HttpURLConnection? = null
        return try {
            conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 6000
                readTimeout = 6000
                setRequestProperty("Accept", "application/json")
                if (cookie.isNotBlank()) setRequestProperty("Cookie", cookie)
            }
            if (conn.responseCode in 200..299) conn.inputStream.bufferedReader().use { it.readText() } else null
        } catch (_: Throwable) {
            null
        } finally {
            conn?.disconnect()
        }
    }

    private fun httpPostJson(urlStr: String, cookie: String, csrf: String, body: String) {
        var conn: HttpURLConnection? = null
        try {
            conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 6000
                readTimeout = 6000
                doOutput = true
                setRequestProperty("Content-Type", "application/json")
                if (cookie.isNotBlank()) setRequestProperty("Cookie", cookie)
                if (csrf.isNotBlank()) setRequestProperty("X-CSRF-Token", csrf)
            }
            OutputStreamWriter(conn.outputStream).use { it.write(body) }
            conn.responseCode
        } catch (_: Throwable) {
        } finally {
            conn?.disconnect()
        }
    }

    private fun pollOnce(tick: Int) {
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val serverUrl = (prefs.getString("server_url", "") ?: "").trimEnd('/')
        val role = prefs.getString("role", "customer") ?: "customer"
        val csrf = prefs.getString("csrf", "") ?: ""
        if (!serverUrl.startsWith("http")) return
        val cookie = getCookie(serverUrl)
        if (cookie.isBlank()) return

        // 1) Check incoming masked voice calls (fast: every tick)
        try {
            val raw = httpGet("$serverUrl/api/voice.php?action=poll&app=$role", cookie)
            if (raw != null && raw.trimStart().startsWith("{")) {
                val obj = JSONObject(raw)
                if (obj.optBoolean("ok", false)) {
                    val inc = obj.optJSONObject("incoming")
                    if (inc != null) {
                        val cid = inc.optInt("id", 0)
                        val lastCid = prefs.getInt("last_call_id", 0)
                        if (cid > 0 && cid != lastCid) {
                            prefs.edit().putInt("last_call_id", cid).apply()
                            val peer = inc.optString("peer_name", if (role == "rider") "Customer" else "Delivery Partner")
                            showOsNotification(
                                this,
                                "📞 Incoming Masked Call",
                                "$peer is calling (number hidden). Tap to answer!",
                                "#call-$cid",
                                "call"
                            )
                        }
                    }
                }
            }
        } catch (_: Throwable) {}

        // 2) Check new notifications (every 2nd tick ~9s)
        if (tick % 2 == 0) {
            try {
                val raw = httpGet("$serverUrl/api/notifications.php?app=$role", cookie)
                if (raw != null && raw.trimStart().startsWith("{")) {
                    val obj = JSONObject(raw)
                    if (obj.optBoolean("ok", false)) {
                        val items = obj.optJSONArray("items")
                        if (items != null && items.length() > 0) {
                            val maxKnown = prefs.getInt("last_notif_id", -1)
                            val newest = items.getJSONObject(0).optInt("id", 0)
                            if (maxKnown < 0) {
                                // First run after login: prime watermark without spamming history
                                prefs.edit().putInt("last_notif_id", newest).apply()
                            } else if (newest > maxKnown) {
                                var notified = 0
                                for (i in items.length() - 1 downTo 0) {
                                    val it = items.getJSONObject(i)
                                    val id = it.optInt("id", 0)
                                    val isRead = it.optInt("is_read", 0)
                                    if (id > maxKnown && isRead == 0 && notified < 3) {
                                        val type = it.optString("type", "info")
                                        if (type != "call") {
                                            showOsNotification(
                                                this,
                                                it.optString("title", "FreshDrop"),
                                                it.optString("body", ""),
                                                it.optString("link", if (role == "rider") "#orders" else "#home"),
                                                type
                                            )
                                            notified++
                                        }
                                    }
                                }
                                prefs.edit().putInt("last_notif_id", newest).apply()
                            }
                        }
                    }
                }
            } catch (_: Throwable) {}
        }

        // 3) Background GPS update for logged-in Delivery Partners (every 3rd tick ~13s)
        if (role == "rider" && tick % 3 == 0 && csrf.isNotBlank()) {
            try {
                val hasFine = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
                val hasCoarse = ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
                if (hasFine || hasCoarse) {
                    val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
                    val loc = (if (hasFine) lm.getLastKnownLocation(LocationManager.GPS_PROVIDER) else null)
                        ?: lm.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
                    if (loc != null) {
                        val payload = JSONObject()
                            .put("action", "location")
                            .put("lat", loc.latitude)
                            .put("lng", loc.longitude)
                            .toString()
                        httpPostJson("$serverUrl/api/rider.php", cookie, csrf, payload)
                    }
                }
            } catch (_: Throwable) {}
        }
    }

    override fun onDestroy() {
        running = false
        handler.removeCallbacksAndMessages(null)
        pool.shutdownNow()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
