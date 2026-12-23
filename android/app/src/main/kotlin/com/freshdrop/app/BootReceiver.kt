package com.freshdrop.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val act = intent.action ?: return
        if (act == Intent.ACTION_BOOT_COMPLETED || act == Intent.ACTION_MY_PACKAGE_REPLACED) {
            val prefs = context.getSharedPreferences(FreshDropBgService.PREFS, Context.MODE_PRIVATE)
            if (!prefs.getString("server_url", "").isNullOrBlank()) {
                FreshDropBgService.start(context)
            }
        }
    }
}
