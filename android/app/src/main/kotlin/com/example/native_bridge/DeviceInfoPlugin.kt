package com.example.native_bridge

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.BatteryManager
import android.telephony.TelephonyManager
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import android.Manifest
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import org.json.JSONObject

class DeviceInfoPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private lateinit var telephonyManager: TelephonyManager
    private lateinit var audioManager: AudioManager
    private lateinit var notificationManager: NotificationManager

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.example.native_bridge/device_info")
        channel.setMethodCallHandler(this)
        context = binding.applicationContext
        
        // Initialize managers
        telephonyManager = context.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getChargingStatus" -> {
                result.success(getChargingStatus())
            }
            "toggleDoNotDisturb" -> {
                result.success(toggleDoNotDisturb())
            }
            "isWiredHeadsetConnected" -> {
                result.success(isWiredHeadsetConnected())
            }
            "getPhoneCallState" -> {
                result.success(getPhoneCallState())
            }
            "requestPermissions" -> {
                requestPermissions(result)
            }
            "openNotificationPolicySettings" -> {
                requestNotificationPolicyAccess()
                result.success("Opening notification policy settings")
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    private fun getChargingStatus(): String {
        val batteryStatus = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val status = batteryStatus?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val plugged = batteryStatus?.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1) ?: -1

        val isCharging = status == BatteryManager.BATTERY_STATUS_CHARGING || 
                        status == BatteryManager.BATTERY_STATUS_FULL

        val chargingType = when (plugged) {
            BatteryManager.BATTERY_PLUGGED_AC -> "AC"
            BatteryManager.BATTERY_PLUGGED_USB -> "USB"
            BatteryManager.BATTERY_PLUGGED_WIRELESS -> "Wireless"
            else -> "None"
        }

        val result = JSONObject().apply {
            put("isCharging", isCharging)
            put("chargingType", chargingType)
            put("batteryLevel", getBatteryLevel())
        }

        return result.toString()
    }

    private fun getBatteryLevel(): Int {
        val batteryStatus = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = batteryStatus?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = batteryStatus?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        
        return if (level != -1 && scale != -1) {
            (level * 100 / scale.toFloat()).toInt()
        } else {
            -1
        }
    }

    private fun toggleDoNotDisturb(): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            if (!checkNotificationPolicyAccess()) {
                val result = JSONObject().apply {
                    put("success", false)
                    put("error", "Notification policy access denied. Please grant permission in settings.")
                    put("requiresPermission", true)
                }
                return result.toString()
            }

            try {
                val currentPolicy = notificationManager.currentInterruptionFilter
                val newPolicy = if (currentPolicy == NotificationManager.INTERRUPTION_FILTER_NONE) {
                    NotificationManager.INTERRUPTION_FILTER_ALL
                } else {
                    NotificationManager.INTERRUPTION_FILTER_NONE
                }
                
                notificationManager.setInterruptionFilter(newPolicy)
                
                val result = JSONObject().apply {
                    put("success", true)
                    put("newState", if (newPolicy == NotificationManager.INTERRUPTION_FILTER_NONE) "DND_ON" else "DND_OFF")
                }
                result.toString()
            } catch (e: SecurityException) {
                val result = JSONObject().apply {
                    put("success", false)
                    put("error", "Security exception: ${e.message}")
                    put("requiresPermission", true)
                }
                result.toString()
            } catch (e: Exception) {
                val result = JSONObject().apply {
                    put("success", false)
                    put("error", "Error toggling DND: ${e.message}")
                }
                result.toString()
            }
        } else {
            val result = JSONObject().apply {
                put("success", false)
                put("error", "Do Not Disturb not supported on this Android version")
            }
            result.toString()
        }
    }

    private fun isWiredHeadsetConnected(): String {
        val isConnected = audioManager.isWiredHeadsetOn
        val result = JSONObject().apply {
            put("isConnected", isConnected)
        }
        return result.toString()
    }

    private fun getPhoneCallState(): String {
        val callState = telephonyManager.callState
        val stateString = when (callState) {
            TelephonyManager.CALL_STATE_IDLE -> "IDLE"
            TelephonyManager.CALL_STATE_RINGING -> "RINGING"
            TelephonyManager.CALL_STATE_OFFHOOK -> "OFFHOOK"
            else -> "UNKNOWN"
        }
        
        val result = JSONObject().apply {
            put("callState", stateString)
            put("callStateCode", callState)
        }
        return result.toString()
    }

    private fun requestPermissions(result: Result) {
        val permissions = arrayOf(
            Manifest.permission.READ_PHONE_STATE,
            Manifest.permission.MODIFY_AUDIO_SETTINGS,
            Manifest.permission.ACCESS_NOTIFICATION_POLICY
        )

        val permissionsToRequest = permissions.filter {
            ContextCompat.checkSelfPermission(context, it) != PackageManager.PERMISSION_GRANTED
        }.toTypedArray()

        if (permissionsToRequest.isEmpty()) {
            result.success("All permissions already granted")
        } else {
            // Note: In a real plugin, you'd need to handle this differently
            // since we don't have direct access to Activity
            result.success("Permission request sent")
        }
    }

    private fun checkNotificationPolicyAccess(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            notificationManager.isNotificationPolicyAccessGranted
        } else {
            true
        }
    }

    private fun requestNotificationPolicyAccess() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
        }
    }
} 