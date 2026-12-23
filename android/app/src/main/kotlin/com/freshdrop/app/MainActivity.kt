package com.freshdrop.app

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.freshdrop.app/native"
    private var methodChannel: MethodChannel? = null
    private var pendingRoute: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
        FreshDropBgService.ensureChannels(this)
        captureRoute(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureRoute(intent)?.let { route ->
            methodChannel?.invokeMethod("openRoute", route)
        }
    }

    private fun captureRoute(intent: Intent?): String? {
        val route = intent?.getStringExtra("fd_route")?.takeIf { it.isNotBlank() } ?: return null
        pendingRoute = route
        intent.removeExtra("fd_route")
        return route
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "showNotification" -> {
                    val title = call.argument<String>("title") ?: "FreshDrop"
                    val body = call.argument<String>("body") ?: ""
                    val route = call.argument<String>("route") ?: ""
                    val kind = call.argument<String>("kind") ?: "info"
                    FreshDropBgService.showOsNotification(this, title, body, route, kind)
                    result.success(true)
                }
                "syncAuth" -> {
                    val serverUrl = call.argument<String>("serverUrl") ?: ""
                    val role = call.argument<String>("role") ?: "customer"
                    val csrf = call.argument<String>("csrf") ?: ""
                    val prefs = getSharedPreferences(FreshDropBgService.PREFS, Context.MODE_PRIVATE)
                    prefs.edit()
                        .putString("server_url", serverUrl)
                        .putString("role", role)
                        .putString("csrf", csrf)
                        .apply()
                    if (serverUrl.startsWith("http")) {
                        FreshDropBgService.start(this)
                    }
                    result.success(true)
                }
                "stopBgService" -> {
                    stopService(Intent(this, FreshDropBgService::class.java))
                    result.success(true)
                }
                "consumePendingRoute" -> {
                    val r = pendingRoute
                    pendingRoute = null
                    result.success(r)
                }
                "requestIgnoreBattery" -> {
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                                val i = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                    data = Uri.parse("package:$packageName")
                                }
                                startActivity(i)
                            }
                        }
                        result.success(true)
                    } catch (_: Throwable) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
