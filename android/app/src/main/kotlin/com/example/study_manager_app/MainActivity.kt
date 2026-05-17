package com.example.study_manager_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.study_manager.app/alarm"

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        NotificationHelper.createChannel(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleAlarm" -> {
                        val taskId = call.argument<Int>("taskId") ?: 0
                        val title = call.argument<String>("title") ?: ""
                        val subject = call.argument<String>("subject") ?: ""
                        val hour = call.argument<Int>("hour") ?: 0
                        val minute = call.argument<Int>("minute") ?: 0
                        val day = call.argument<Int>("day") ?: 1
                        val month = call.argument<Int>("month") ?: 1
                        val year = call.argument<Int>("year") ?: 2024
                        
                        AlarmScheduler.schedule(this, taskId, title, subject, hour, minute, day, month, year)
                        result.success(true)
                    }
                    "cancelAlarm" -> {
                        val taskId = call.argument<Int>("taskId") ?: 0
                        AlarmScheduler.cancel(this, taskId)
                        result.success(true)
                    }
                    "showNotification" -> {
                        val title = call.argument<String>("title") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        val id = call.argument<Int>("id") ?: 0
                        NotificationHelper.show(this, id, title, body)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}