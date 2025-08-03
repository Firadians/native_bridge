# Panduan Lengkap Native Bridge Flutter-Kotlin

## Overview

Native Bridge adalah teknik untuk menghubungkan Flutter (Dart) dengan kode native Android (Kotlin/Java) untuk mengakses fitur-fitur sistem yang tidak tersedia melalui Flutter SDK.

## Mengapa Perlu Native Bridge?

### Fitur yang Memerlukan Native Access:

1. **🔌 Status Pengisian Baterai**
   - `BatteryManager.EXTRA_PLUGGED` - Mendeteksi tipe pengisian (AC/USB/Wireless)
   - `BatteryManager.EXTRA_STATUS` - Status pengisian (charging/full/discharging)
   - `BatteryManager.EXTRA_LEVEL` - Level baterai dalam persentase

2. **🔕 Toggle Do Not Disturb (DND)**
   - `NotificationManager.setInterruptionFilter()` - Mengatur mode DND
   - Permission: `ACCESS_NOTIFICATION_POLICY`
   - Hanya tersedia di Android 6.0+ (API 23)

3. **🎧 Deteksi Headset Kabel**
   - `AudioManager.isWiredHeadsetOn` - Mengecek koneksi headset
   - `AudioManager.STREAM_MUSIC` - Mengatur volume audio

4. **🎤 Status Panggilan Telepon**
   - `TelephonyManager.callState` - Status panggilan (IDLE/RINGING/OFFHOOK)
   - `PhoneStateListener` - Mendengarkan perubahan status
   - Permission: `READ_PHONE_STATE`

## Implementasi Dasar

### 1. Kotlin (Android Native)

```kotlin
class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.native_bridge/device_info"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getChargingStatus" -> result.success(getChargingStatus())
                    "toggleDoNotDisturb" -> result.success(toggleDoNotDisturb())
                    "isWiredHeadsetConnected" -> result.success(isWiredHeadsetConnected())
                    "getPhoneCallState" -> result.success(getPhoneCallState())
                    else -> result.notImplemented()
                }
            }
    }
    
    private fun getChargingStatus(): String {
        val batteryStatus = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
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
}
```

### 2. Dart (Flutter)

```dart
import 'package:flutter/services.dart';
import 'dart:convert';

class NativeDeviceService {
  static const MethodChannel _channel = MethodChannel('com.example.native_bridge/device_info');

  static Future<Map<String, dynamic>> getChargingStatus() async {
    try {
      final String result = await _channel.invokeMethod('getChargingStatus');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get charging status: ${e.message}',
        'isCharging': false,
        'chargingType': 'Unknown',
        'batteryLevel': -1,
      };
    }
  }
}
```

## Implementasi Lanjutan

### Event Channel untuk Real-time Updates

```kotlin
// Kotlin
private fun setupEventChannel() {
    eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
            startBatteryMonitoring(events)
        }
        
        override fun onCancel(arguments: Any?) {
            // Stop monitoring
        }
    })
}

private fun startBatteryMonitoring(events: EventChannel.EventSink?) {
    Thread {
        while (true) {
            val batteryInfo = getBatteryInfo()
            events?.success(batteryInfo)
            Thread.sleep(5000) // Update every 5 seconds
        }
    }.start()
}
```

```dart
// Dart
class AdvancedNativeExamples {
  static const EventChannel _eventChannel = EventChannel('com.example.native_bridge/events');

  static Stream<Map<String, dynamic>> get batteryStatusStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      if (event is String) {
        return json.decode(event);
      }
      return <String, dynamic>{};
    });
  }
}
```

## Permissions yang Diperlukan

### AndroidManifest.xml

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Permissions untuk fitur native -->
    <uses-permission android:name="android.permission.READ_PHONE_STATE" />
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
    <uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />
    <uses-permission android:name="android.permission.BATTERY_STATS" />
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.WRITE_SETTINGS" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.CAMERA" />
    
    <application>
        <!-- ... -->
    </application>
</manifest>
```

### Runtime Permissions

```kotlin
private fun requestPermissions(result: MethodChannel.Result) {
    val permissions = arrayOf(
        Manifest.permission.READ_PHONE_STATE,
        Manifest.permission.MODIFY_AUDIO_SETTINGS,
        Manifest.permission.ACCESS_NOTIFICATION_POLICY
    )

    val permissionsToRequest = permissions.filter {
        ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
    }.toTypedArray()

    if (permissionsToRequest.isEmpty()) {
        result.success("All permissions already granted")
    } else {
        ActivityCompat.requestPermissions(this, permissionsToRequest, 1001)
        result.success("Permission request sent")
    }
}
```

## Fitur Lanjutan

### 1. Volume Control

```kotlin
private fun setSystemVolume(volume: Int): Boolean {
    return try {
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val adjustedVolume = volume.coerceIn(0, maxVolume)
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, adjustedVolume, 0)
        true
    } catch (e: Exception) {
        false
    }
}
```

### 2. Screen Brightness

```kotlin
private fun setScreenBrightness(brightness: Double): Boolean {
    return try {
        val window = (context as? android.app.Activity)?.window
        val layoutParams = window?.attributes
        layoutParams?.screenBrightness = brightness.toFloat()
        window?.attributes = layoutParams
        true
    } catch (e: Exception) {
        false
    }
}
```

### 3. WiFi Information

```kotlin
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
```

### 4. Storage Information

```kotlin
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
    }
    
    return result.toString()
}
```

## Error Handling

### Kotlin Error Handling

```kotlin
private fun safeNativeCall(operation: () -> String): String {
    return try {
        operation()
    } catch (e: Exception) {
        Log.e("NativeBridge", "Error in native call: ${e.message}")
        val errorResult = JSONObject().apply {
            put("error", e.message ?: "Unknown error")
            put("success", false)
        }
        errorResult.toString()
    }
}
```

### Dart Error Handling

```dart
static Future<Map<String, dynamic>> safeNativeCall(Future<String> Function() operation) async {
  try {
    final String result = await operation();
    return json.decode(result);
  } on PlatformException catch (e) {
    return {
      'error': 'Platform error: ${e.message}',
      'success': false,
    };
  } catch (e) {
    return {
      'error': 'Unexpected error: $e',
      'success': false,
    };
  }
}
```

## Testing

### Unit Testing

```dart
// test/native_bridge_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:your_app/native_device_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NativeDeviceService Tests', () {
    const MethodChannel channel = MethodChannel('com.example.native_bridge/device_info');
    final log = <MethodCall>[];

    setUp(() {
      channel.setMockMethodCallHandler((MethodCall methodCall) async {
        log.add(methodCall);
        switch (methodCall.method) {
          case 'getChargingStatus':
            return '{"isCharging": true, "chargingType": "AC", "batteryLevel": 85}';
          default:
            return null;
        }
      });
    });

    tearDown(() {
      log.clear();
    });

    test('getChargingStatus returns correct data', () async {
      final result = await NativeDeviceService.getChargingStatus();
      expect(result['isCharging'], true);
      expect(result['chargingType'], 'AC');
      expect(result['batteryLevel'], 85);
    });
  });
}
```

## Best Practices

### 1. Channel Naming Convention

```kotlin
// Gunakan format: com.package.name/feature
private val CHANNEL = "com.example.native_bridge/device_info"
private val ADVANCED_CHANNEL = "com.example.native_bridge/advanced"
private val EVENT_CHANNEL = "com.example.native_bridge/events"
```

### 2. JSON Serialization

```kotlin
// Gunakan JSONObject untuk konsistensi
val result = JSONObject().apply {
    put("isCharging", isCharging)
    put("chargingType", chargingType)
    put("batteryLevel", batteryLevel)
}
return result.toString()
```

### 3. Error Handling

```kotlin
// Selalu handle exceptions
try {
    // Native operation
    result.success(operationResult)
} catch (e: Exception) {
    Log.e("NativeBridge", "Error: ${e.message}")
    result.error("NATIVE_ERROR", e.message, null)
}
```

### 4. Performance Optimization

```kotlin
// Cache system services
private val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
private val telephonyManager = context.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager

// Gunakan lazy initialization untuk heavy operations
private val batteryManager by lazy { 
    context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager 
}
```

## Troubleshooting

### Common Issues

1. **Method Channel Not Found**
   - Pastikan nama channel sama di Kotlin dan Dart
   - Periksa apakah MainActivity dikonfigurasi dengan benar

2. **Permission Denied**
   - Pastikan permissions dideklarasikan di AndroidManifest.xml
   - Request runtime permissions untuk Android 6.0+

3. **Feature Not Working**
   - Periksa versi Android (beberapa fitur memerlukan API level tertentu)
   - Test di device fisik, bukan emulator

4. **Performance Issues**
   - Gunakan caching untuk system services
   - Implementasikan lazy loading untuk heavy operations

### Debug Tips

```kotlin
// Tambahkan logging untuk debug
Log.d("NativeBridge", "Method called: ${call.method}")
Log.d("NativeBridge", "Result: $result")
```

```dart
// Tambahkan logging di Dart
print('Calling native method: ${methodName}');
print('Native result: $result');
```

## Kesimpulan

Native Bridge memungkinkan Flutter mengakses fitur-fitur sistem Android yang tidak tersedia melalui Flutter SDK. Dengan implementasi yang tepat, Anda dapat membuat aplikasi yang lebih powerful dan memiliki akses penuh ke kemampuan native Android.

Kunci sukses dalam implementasi Native Bridge:
1. **Perencanaan yang baik** - Identifikasi fitur yang benar-benar memerlukan native access
2. **Error handling yang robust** - Selalu handle exceptions dan error cases
3. **Testing yang komprehensif** - Test di berbagai device dan Android version
4. **Dokumentasi yang jelas** - Dokumentasikan semua method dan parameter
5. **Performance optimization** - Optimalkan untuk performance dan memory usage 