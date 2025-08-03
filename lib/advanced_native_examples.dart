import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:async';

/// Contoh lanjutan penggunaan Native Bridge
/// Menunjukkan implementasi yang lebih kompleks dengan event streaming
class AdvancedNativeExamples {
  static const MethodChannel _channel = MethodChannel('com.example.native_bridge/advanced');
  static const EventChannel _eventChannel = EventChannel('com.example.native_bridge/events');

  /// Stream untuk mendengarkan perubahan status baterai secara real-time
  static Stream<Map<String, dynamic>> get batteryStatusStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      if (event is String) {
        return json.decode(event);
      }
      return <String, dynamic>{};
    });
  }

  /// Mendapatkan informasi sistem yang lebih detail
  static Future<Map<String, dynamic>> getDetailedSystemInfo() async {
    try {
      final String result = await _channel.invokeMethod('getDetailedSystemInfo');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get system info: ${e.message}',
        'androidVersion': 'Unknown',
        'deviceModel': 'Unknown',
        'manufacturer': 'Unknown',
        'totalMemory': 'Unknown',
        'availableMemory': 'Unknown',
      };
    }
  }

  /// Mengatur volume sistem
  static Future<bool> setSystemVolume(int volume) async {
    try {
      final bool result = await _channel.invokeMethod('setSystemVolume', {'volume': volume});
      return result;
    } on PlatformException catch (e) {
      print('Error setting volume: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan volume sistem saat ini
  static Future<int> getSystemVolume() async {
    try {
      final int result = await _channel.invokeMethod('getSystemVolume');
      return result;
    } on PlatformException catch (e) {
      print('Error getting volume: ${e.message}');
      return -1;
    }
  }

  /// Mengecek apakah WiFi terhubung
  static Future<bool> isWifiConnected() async {
    try {
      final bool result = await _channel.invokeMethod('isWifiConnected');
      return result;
    } on PlatformException catch (e) {
      print('Error checking WiFi: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan kekuatan sinyal WiFi
  static Future<int> getWifiSignalStrength() async {
    try {
      final int result = await _channel.invokeMethod('getWifiSignalStrength');
      return result;
    } on PlatformException catch (e) {
      print('Error getting WiFi signal: ${e.message}');
      return -1;
    }
  }

  /// Mengatur brightness layar
  static Future<bool> setScreenBrightness(double brightness) async {
    try {
      final bool result = await _channel.invokeMethod('setScreenBrightness', {
        'brightness': brightness.clamp(0.0, 1.0)
      });
      return result;
    } on PlatformException catch (e) {
      print('Error setting brightness: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan brightness layar saat ini
  static Future<double> getScreenBrightness() async {
    try {
      final double result = await _channel.invokeMethod('getScreenBrightness');
      return result;
    } on PlatformException catch (e) {
      print('Error getting brightness: ${e.message}');
      return -1.0;
    }
  }

  /// Mendapatkan informasi aplikasi yang sedang berjalan
  static Future<List<Map<String, dynamic>>> getRunningApps() async {
    try {
      final String result = await _channel.invokeMethod('getRunningApps');
      final List<dynamic> appsList = json.decode(result);
      return appsList.cast<Map<String, dynamic>>();
    } on PlatformException catch (e) {
      print('Error getting running apps: ${e.message}');
      return [];
    }
  }

  /// Mengecek apakah aplikasi tertentu terinstall
  static Future<bool> isAppInstalled(String packageName) async {
    try {
      final bool result = await _channel.invokeMethod('isAppInstalled', {
        'packageName': packageName
      });
      return result;
    } on PlatformException catch (e) {
      print('Error checking app installation: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan informasi storage
  static Future<Map<String, dynamic>> getStorageInfo() async {
    try {
      final String result = await _channel.invokeMethod('getStorageInfo');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get storage info: ${e.message}',
        'totalSpace': 'Unknown',
        'availableSpace': 'Unknown',
        'usedSpace': 'Unknown',
      };
    }
  }

  /// Mendapatkan informasi CPU
  static Future<Map<String, dynamic>> getCpuInfo() async {
    try {
      final String result = await _channel.invokeMethod('getCpuInfo');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get CPU info: ${e.message}',
        'cpuUsage': 'Unknown',
        'cpuCores': 'Unknown',
        'cpuModel': 'Unknown',
      };
    }
  }

  /// Mengatur mode pesawat
  static Future<bool> setAirplaneMode(bool enabled) async {
    try {
      final bool result = await _channel.invokeMethod('setAirplaneMode', {
        'enabled': enabled
      });
      return result;
    } on PlatformException catch (e) {
      print('Error setting airplane mode: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan status mode pesawat
  static Future<bool> isAirplaneModeEnabled() async {
    try {
      final bool result = await _channel.invokeMethod('isAirplaneModeEnabled');
      return result;
    } on PlatformException catch (e) {
      print('Error checking airplane mode: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan informasi sensor
  static Future<List<Map<String, dynamic>>> getSensorInfo() async {
    try {
      final String result = await _channel.invokeMethod('getSensorInfo');
      final List<dynamic> sensorsList = json.decode(result);
      return sensorsList.cast<Map<String, dynamic>>();
    } on PlatformException catch (e) {
      print('Error getting sensor info: ${e.message}');
      return [];
    }
  }

  /// Mengatur vibrasi
  static Future<bool> vibrate(int milliseconds) async {
    try {
      final bool result = await _channel.invokeMethod('vibrate', {
        'milliseconds': milliseconds
      });
      return result;
    } on PlatformException catch (e) {
      print('Error vibrating: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan informasi kamera
  static Future<List<Map<String, dynamic>>> getCameraInfo() async {
    try {
      final String result = await _channel.invokeMethod('getCameraInfo');
      final List<dynamic> camerasList = json.decode(result);
      return camerasList.cast<Map<String, dynamic>>();
    } on PlatformException catch (e) {
      print('Error getting camera info: ${e.message}');
      return [];
    }
  }

  /// Mengecek apakah device rooted
  static Future<bool> isDeviceRooted() async {
    try {
      final bool result = await _channel.invokeMethod('isDeviceRooted');
      return result;
    } on PlatformException catch (e) {
      print('Error checking root status: ${e.message}');
      return false;
    }
  }

  /// Mendapatkan informasi jaringan
  static Future<Map<String, dynamic>> getNetworkInfo() async {
    try {
      final String result = await _channel.invokeMethod('getNetworkInfo');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get network info: ${e.message}',
        'networkType': 'Unknown',
        'isConnected': false,
        'connectionType': 'Unknown',
      };
    }
  }
}

/// Widget untuk mendemonstrasikan fitur lanjutan
class AdvancedFeaturesDemo extends StatefulWidget {
  const AdvancedFeaturesDemo({super.key});

  @override
  State<AdvancedFeaturesDemo> createState() => _AdvancedFeaturesDemoState();
}

class _AdvancedFeaturesDemoState extends State<AdvancedFeaturesDemo> {
  Map<String, dynamic> _systemInfo = {};
  List<Map<String, dynamic>> _runningApps = [];
  Map<String, dynamic> _storageInfo = {};
  Map<String, dynamic> _networkInfo = {};
  bool _isLoading = false;
  StreamSubscription<Map<String, dynamic>>? _batterySubscription;

  @override
  void initState() {
    super.initState();
    _loadAdvancedData();
    _startBatteryMonitoring();
  }

  @override
  void dispose() {
    _batterySubscription?.cancel();
    super.dispose();
  }

  void _startBatteryMonitoring() {
    _batterySubscription = AdvancedNativeExamples.batteryStatusStream.listen((data) {
      setState(() {
        // Update UI dengan data baterai real-time
      });
    });
  }

  Future<void> _loadAdvancedData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final systemInfo = await AdvancedNativeExamples.getDetailedSystemInfo();
      final runningApps = await AdvancedNativeExamples.getRunningApps();
      final storageInfo = await AdvancedNativeExamples.getStorageInfo();
      final networkInfo = await AdvancedNativeExamples.getNetworkInfo();

      setState(() {
        _systemInfo = systemInfo;
        _runningApps = runningApps;
        _storageInfo = storageInfo;
        _networkInfo = networkInfo;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Error loading advanced data: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Native Features'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAdvancedData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSystemInfoCard(),
                  const SizedBox(height: 16),
                  _buildStorageInfoCard(),
                  const SizedBox(height: 16),
                  _buildNetworkInfoCard(),
                  const SizedBox(height: 16),
                  _buildRunningAppsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSystemInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Sistem',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Android Version:', _systemInfo['androidVersion'] ?? 'Unknown'),
            _buildInfoRow('Device Model:', _systemInfo['deviceModel'] ?? 'Unknown'),
            _buildInfoRow('Manufacturer:', _systemInfo['manufacturer'] ?? 'Unknown'),
            _buildInfoRow('Total Memory:', _systemInfo['totalMemory'] ?? 'Unknown'),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.storage, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Storage',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Total Space:', _storageInfo['totalSpace'] ?? 'Unknown'),
            _buildInfoRow('Available Space:', _storageInfo['availableSpace'] ?? 'Unknown'),
            _buildInfoRow('Used Space:', _storageInfo['usedSpace'] ?? 'Unknown'),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wifi, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Informasi Jaringan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Network Type:', _networkInfo['networkType'] ?? 'Unknown'),
            _buildInfoRow('Is Connected:', _networkInfo['isConnected'] == true ? 'Yes' : 'No'),
            _buildInfoRow('Connection Type:', _networkInfo['connectionType'] ?? 'Unknown'),
          ],
        ),
      ),
    );
  }

  Widget _buildRunningAppsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.apps, color: Colors.purple),
                const SizedBox(width: 8),
                const Text(
                  'Aplikasi yang Berjalan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_runningApps.isEmpty)
              const Text('Tidak ada aplikasi yang berjalan')
            else
              ..._runningApps.take(5).map((app) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        app['appName'] ?? 'Unknown App',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      app['packageName'] ?? 'Unknown Package',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
} 