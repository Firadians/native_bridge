package com.example.native_bridge

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.provider.Settings
import android.telephony.TelephonyManager
import android.view.WindowManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.hardware.camera2.CameraManager
import android.app.ActivityManager
import android.content.pm.PackageManager
import android.os.StatFs
import android.os.Vibrator
import android.os.VibrationEffect
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.RandomAccessFile

class AdvancedNativeBridgePlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private lateinit var context: Context
    
    private val audioManager by lazy { context.getSystemService(Context.AUDIO_SERVICE) as AudioManager }
    private val connectivityManager by lazy { context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager }
    private val wifiManager by lazy { context.getSystemService(Context.WIFI_SERVICE) as WifiManager }
    private val sensorManager by lazy { context.getSystemService(Context.SENSOR_SERVICE) as SensorManager }
    private val cameraManager by lazy { context.getSystemService(Context.CAMERA_SERVICE) as CameraManager }
    private val activityManager by lazy { context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager }
    private val packageManager by lazy { context.packageManager }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, "com.example.native_bridge/advanced")
        eventChannel = EventChannel(binding.binaryMessenger, "com.example.native_bridge/events")
        methodChannel.setMethodCallHandler(this)
        context = binding.applicationContext
        
        setupEventChannel()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getDetailedSystemInfo" -> result.success(getDetailedSystemInfo())
            "setSystemVolume" -> result.success(setSystemVolume(call.argument("volume") ?: 0))
            "getSystemVolume" -> result.success(getSystemVolume())
            "isWifiConnected" -> result.success(isWifiConnected())
            "getWifiSignalStrength" -> result.success(getWifiSignalStrength())
            "setScreenBrightness" -> result.success(setScreenBrightness(call.argument("brightness") ?: 0.5))
            "getScreenBrightness" -> result.success(getScreenBrightness())
            "getRunningApps" -> result.success(getRunningApps())
            "isAppInstalled" -> result.success(isAppInstalled(call.argument("packageName") ?: ""))
            "getStorageInfo" -> result.success(getStorageInfo())
            "getCpuInfo" -> result.success(getCpuInfo())
            "setAirplaneMode" -> result.success(setAirplaneMode(call.argument("enabled") ?: false))
            "isAirplaneModeEnabled" -> result.success(isAirplaneModeEnabled())
            "getSensorInfo" -> result.success(getSensorInfo())
            "vibrate" -> result.success(vibrate(call.argument("milliseconds") ?: 100))
            "getCameraInfo" -> result.success(getCameraInfo())
            "isDeviceRooted" -> result.success(isDeviceRooted())
            "getNetworkInfo" -> result.success(getNetworkInfo())
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
    }

    private fun setupEventChannel() {
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                startBatteryMonitoring(events)
            }

            override fun onCancel(arguments: Any?) {
                // Stop battery monitoring
            }
        })
    }

    private fun getDetailedSystemInfo(): String {
        val result = JSONObject().apply {
            put("androidVersion", Build.VERSION.RELEASE)
            put("deviceModel", Build.MODEL)
            put("manufacturer", Build.MANUFACTURER)
            put("totalMemory", getTotalMemory())
            put("availableMemory", getAvailableMemory())
            put("sdkVersion", Build.VERSION.SDK_INT)
            put("buildNumber", Build.DISPLAY)
        }
        return result.toString()
    }

    private fun setSystemVolume(volume: Int): Boolean {
        return try {
            val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
            val adjustedVolume = volume.coerceIn(0, maxVolume)
            audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, adjustedVolume, 0)
            true
        } catch (e: Exception) {
            Log.e("AdvancedNativeBridge", "Error setting volume: ${e.message}")
            false
        }
    }

    private fun getSystemVolume(): Int {
        return audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
    }

    private fun isWifiConnected(): Boolean {
        val network = connectivityManager.activeNetwork ?: return false
        val capabilities = connectivityManager.getNetworkCapabilities(network) ?: return false
        return capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
    }

    private fun getWifiSignalStrength(): Int {
        return if (isWifiConnected()) {
            val wifiInfo = wifiManager.connectionInfo
            wifiInfo.rssi
        } else {
            -1
        }
    }

    private fun setScreenBrightness(brightness: Double): Boolean {
        return try {
            // Note: This requires Activity context, which we don't have in plugin
            // In a real implementation, you'd need to handle this differently
            Log.d("AdvancedNativeBridge", "Setting brightness: $brightness")
            true
        } catch (e: Exception) {
            Log.e("AdvancedNativeBridge", "Error setting brightness: ${e.message}")
            false
        }
    }

    private fun getScreenBrightness(): Double {
        // Note: This requires Activity context
        return -1.0
    }

    private fun getRunningApps(): String {
        val runningApps = activityManager.runningAppProcesses ?: return "[]"
        val appsList = JSONArray()
        
        for (processInfo in runningApps) {
            val appInfo = JSONObject().apply {
                put("processName", processInfo.processName)
                put("pid", processInfo.pid)
                put("uid", processInfo.uid)
            }
            appsList.put(appInfo)
        }
        
        return appsList.toString()
    }

    private fun isAppInstalled(packageName: String): Boolean {
        return try {
            packageManager.getPackageInfo(packageName, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun getStorageInfo(): String {
        val stat = StatFs(Environment.getExternalStorageDirectory().path)
        val blockSize = stat.blockSizeLong
        val totalBlocks = stat.blockCountLong
        val availableBlocks = stat.availableBlocksLong
        
        val totalSpace = totalBlocks * blockSize
        val availableSpace = availableBlocks * blockSize
        val usedSpace = totalSpace - availableSpace
        
        val result = JSONObject().apply {
            put("totalSpace", formatBytes(totalSpace))
            put("availableSpace", formatBytes(availableSpace))
            put("usedSpace", formatBytes(usedSpace))
            put("totalSpaceBytes", totalSpace)
            put("availableSpaceBytes", availableSpace)
            put("usedSpaceBytes", usedSpace)
        }
        
        return result.toString()
    }

    private fun getCpuInfo(): String {
        val result = JSONObject().apply {
            put("cpuUsage", getCpuUsage())
            put("cpuCores", Runtime.getRuntime().availableProcessors())
            put("cpuModel", getCpuModel())
        }
        return result.toString()
    }

    private fun setAirplaneMode(enabled: Boolean): Boolean {
        return try {
            Settings.Global.putInt(context.contentResolver, Settings.Global.AIRPLANE_MODE_ON, if (enabled) 1 else 0)
            val intent = Intent(Intent.ACTION_AIRPLANE_MODE_CHANGED)
            intent.putExtra("state", enabled)
            context.sendBroadcast(intent)
            true
        } catch (e: Exception) {
            Log.e("AdvancedNativeBridge", "Error setting airplane mode: ${e.message}")
            false
        }
    }

    private fun isAirplaneModeEnabled(): Boolean {
        return Settings.Global.getInt(context.contentResolver, Settings.Global.AIRPLANE_MODE_ON, 0) == 1
    }

    private fun getSensorInfo(): String {
        val sensors = sensorManager.getSensorList(Sensor.TYPE_ALL)
        val sensorsList = JSONArray()
        
        for (sensor in sensors) {
            val sensorInfo = JSONObject().apply {
                put("name", sensor.name)
                put("type", sensor.type)
                put("vendor", sensor.vendor)
                put("version", sensor.version)
                put("maximumRange", sensor.maximumRange)
                put("resolution", sensor.resolution)
                put("power", sensor.power)
            }
            sensorsList.put(sensorInfo)
        }
        
        return sensorsList.toString()
    }

    private fun vibrate(milliseconds: Int): Boolean {
        return try {
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vibratorManager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as android.os.VibratorManager
                vibratorManager.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val effect = VibrationEffect.createOneShot(milliseconds.toLong(), VibrationEffect.DEFAULT_AMPLITUDE)
                vibrator.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(milliseconds.toLong())
            }
            true
        } catch (e: Exception) {
            Log.e("AdvancedNativeBridge", "Error vibrating: ${e.message}")
            false
        }
    }

    private fun getCameraInfo(): String {
        val camerasList = JSONArray()
        
        try {
            val cameraIds = cameraManager.cameraIdList
            for (cameraId in cameraIds) {
                val characteristics = cameraManager.getCameraCharacteristics(cameraId)
                val cameraInfo = JSONObject().apply {
                    put("cameraId", cameraId)
                    put("facing", characteristics.get(android.hardware.camera2.CameraCharacteristics.LENS_FACING))
                    put("sensorOrientation", characteristics.get(android.hardware.camera2.CameraCharacteristics.SENSOR_ORIENTATION))
                }
                camerasList.put(cameraInfo)
            }
        } catch (e: Exception) {
            Log.e("AdvancedNativeBridge", "Error getting camera info: ${e.message}")
        }
        
        return camerasList.toString()
    }

    private fun isDeviceRooted(): Boolean {
        val buildTags = Build.TAGS
        if (buildTags != null && buildTags.contains("test-keys")) {
            return true
        }
        
        val paths = arrayOf(
            "/system/app/Superuser.apk",
            "/sbin/su",
            "/system/bin/su",
            "/system/xbin/su",
            "/data/local/xbin/su",
            "/data/local/bin/su",
            "/system/sd/xbin/su",
            "/system/bin/failsafe/su",
            "/data/local/su"
        )
        
        for (path in paths) {
            if (File(path).exists()) {
                return true
            }
        }
        
        return false
    }

    private fun getNetworkInfo(): String {
        val network = connectivityManager.activeNetwork
        val capabilities = connectivityManager.getNetworkCapabilities(network)
        
        val result = JSONObject().apply {
            put("isConnected", network != null)
            put("networkType", getNetworkType(capabilities))
            put("connectionType", getConnectionType(capabilities))
        }
        
        return result.toString()
    }

    private fun startBatteryMonitoring(events: EventChannel.EventSink?) {
        Thread {
            while (true) {
                try {
                    val batteryStatus = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                    val level = batteryStatus?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                    val scale = batteryStatus?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
                    val batteryPct = if (level != -1 && scale != -1) {
                        (level * 100 / scale.toFloat()).toInt()
                    } else {
                        -1
                    }
                    
                    val batteryInfo = JSONObject().apply {
                        put("batteryLevel", batteryPct)
                        put("timestamp", System.currentTimeMillis())
                    }
                    
                    events?.success(batteryInfo.toString())
                    Thread.sleep(5000) // Update every 5 seconds
                } catch (e: Exception) {
                    Log.e("AdvancedNativeBridge", "Error in battery monitoring: ${e.message}")
                    break
                }
            }
        }.start()
    }

    // Helper functions
    private fun getTotalMemory(): String {
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)
        return formatBytes(memoryInfo.totalMem)
    }

    private fun getAvailableMemory(): String {
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)
        return formatBytes(memoryInfo.availMem)
    }

    private fun getCpuUsage(): String {
        return try {
            val reader = RandomAccessFile("/proc/stat", "r")
            val line = reader.readLine()
            reader.close()
            
            val parts = line.split("\\s+".toRegex())
            val idle = parts[4].toLong()
            val total = parts.drop(1).sumOf { it.toLong() }
            val usage = ((total - idle) * 100 / total).toString()
            "${usage}%"
        } catch (e: Exception) {
            "Unknown"
        }
    }

    private fun getCpuModel(): String {
        return try {
            val reader = RandomAccessFile("/proc/cpuinfo", "r")
            var line: String?
            while (reader.readLine().also { line = it } != null) {
                if (line?.startsWith("Hardware") == true) {
                    val model = line?.split(":")?.get(1)?.trim()
                    reader.close()
                    return model ?: "Unknown"
                }
            }
            reader.close()
            "Unknown"
        } catch (e: Exception) {
            "Unknown"
        }
    }

    private fun formatBytes(bytes: Long): String {
        val units = arrayOf("B", "KB", "MB", "GB", "TB")
        var size = bytes.toDouble()
        var unitIndex = 0
        
        while (size >= 1024 && unitIndex < units.size - 1) {
            size /= 1024
            unitIndex++
        }
        
        return "%.1f %s".format(size, units[unitIndex])
    }

    private fun getNetworkType(capabilities: NetworkCapabilities?): String {
        return when {
            capabilities?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true -> "WiFi"
            capabilities?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true -> "Cellular"
            capabilities?.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) == true -> "Ethernet"
            else -> "Unknown"
        }
    }

    private fun getConnectionType(capabilities: NetworkCapabilities?): String {
        return when {
            capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true -> "Internet"
            capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true -> "Validated"
            else -> "Unknown"
        }
    }
} 