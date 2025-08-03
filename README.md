# Native Bridge Demo

Aplikasi Flutter yang mendemonstrasikan penggunaan native bridge antara Flutter (Dart) dan Kotlin untuk mengakses fitur-fitur sistem Android yang memerlukan akses native.

## Fitur yang Diimplementasikan

### 🔌 Status Pengisian Baterai
- Mendeteksi apakah perangkat sedang mengisi baterai
- Menentukan tipe pengisian (AC/USB/Wireless)
- Menampilkan level baterai dalam persentase

### 🔕 Toggle Do Not Disturb (DND)
- Mengaktifkan/menonaktifkan mode Do Not Disturb
- Memerlukan permission `ACCESS_NOTIFICATION_POLICY`
- Hanya tersedia di Android 6.0 (API 23) ke atas

### 🎧 Deteksi Headset Kabel
- Mengecek apakah headset kabel terhubung
- Menggunakan `AudioManager.isWiredHeadsetOn`

### 🎤 Status Panggilan Telepon
- Mendeteksi status panggilan (IDLE/RINGING/OFFHOOK)
- Menggunakan `TelephonyManager`
- Memerlukan permission `READ_PHONE_STATE`

## Struktur Proyek

```
native_bridge/
├── android/app/src/main/kotlin/com/example/native_bridge/
│   └── MainActivity.kt          # Implementasi MethodChannel
├── lib/
│   ├── main.dart                # UI Flutter
│   └── native_device_service.dart # Service untuk komunikasi dengan native
└── android/app/src/main/
    └── AndroidManifest.xml      # Permissions dan konfigurasi
```

## Implementasi Native Bridge

### Kotlin (Android Native)

```kotlin
class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.native_bridge/device_info"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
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
}
```

### Dart (Flutter)

```dart
class NativeDeviceService {
  static const MethodChannel _channel = MethodChannel('com.example.native_bridge/device_info');

  static Future<Map<String, dynamic>> getChargingStatus() async {
    final String result = await _channel.invokeMethod('getChargingStatus');
    return json.decode(result);
  }
}
```

## Permissions yang Diperlukan

```xml
<uses-permission android:name="android.permission.READ_PHONE_STATE" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
<uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />
<uses-permission android:name="android.permission.BATTERY_STATS" />
```

## Cara Menjalankan

1. **Clone dan setup proyek:**
   ```bash
   flutter pub get
   ```

2. **Pastikan device Android terhubung:**
   ```bash
   flutter devices
   ```

3. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```

4. **Grant permissions saat diminta:**
   - Aplikasi akan meminta permissions yang diperlukan
   - Pastikan untuk memberikan akses ke semua permissions yang diminta

## Testing Fitur

### Status Pengisian
- Hubungkan perangkat ke charger
- Refresh aplikasi untuk melihat perubahan status

### Do Not Disturb
- Tap tombol "Toggle Do Not Disturb"
- Periksa status DND di pengaturan sistem

### Headset
- Hubungkan headset kabel ke perangkat
- Refresh aplikasi untuk melihat status koneksi

### Status Panggilan
- Lakukan panggilan telepon
- Refresh aplikasi untuk melihat perubahan status

## Troubleshooting

### Permission Denied
- Pastikan semua permissions diberikan di pengaturan aplikasi
- Restart aplikasi setelah memberikan permissions

### Method Channel Error
- Pastikan nama channel sama di Kotlin dan Dart
- Periksa log untuk error detail

### Feature Not Working
- Pastikan device mendukung fitur tersebut
- Periksa versi Android (beberapa fitur memerlukan API level tertentu)

## Dependencies

- `flutter`: SDK Flutter
- `permission_handler`: ^11.3.1 - Untuk handling permissions

## Catatan Penting

1. **Android Version Compatibility:**
   - Do Not Disturb memerlukan Android 6.0+ (API 23)
   - Beberapa fitur mungkin tidak tersedia di semua device

2. **Permissions:**
   - Semua permissions harus diberikan secara manual
   - Beberapa permissions memerlukan akses khusus

3. **Testing:**
   - Test di device fisik, bukan emulator
   - Beberapa fitur tidak berfungsi di emulator

## Kontribusi

Silakan buat pull request atau issue untuk perbaikan dan fitur baru.

## License

MIT License
