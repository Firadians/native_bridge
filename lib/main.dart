import 'package:flutter/material.dart';
import 'native_device_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native Bridge Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DeviceInfoPage(),
    );
  }
}

class DeviceInfoPage extends StatefulWidget {
  const DeviceInfoPage({super.key});

  @override
  State<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends State<DeviceInfoPage> {
  Map<String, dynamic> _chargingStatus = {};
  Map<String, dynamic> _headsetStatus = {};
  Map<String, dynamic> _phoneCallState = {};
  Map<String, dynamic> _dndStatus = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _refreshAllData();
  }

  Future<void> _requestPermissions() async {
    await NativeDeviceService.requestPermissions();
  }

  Future<void> _refreshAllData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final chargingStatus = await NativeDeviceService.getChargingStatus();
      final headsetStatus = await NativeDeviceService.isWiredHeadsetConnected();
      final phoneCallState = await NativeDeviceService.getPhoneCallState();

      setState(() {
        _chargingStatus = chargingStatus;
        _headsetStatus = headsetStatus;
        _phoneCallState = phoneCallState;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Error refreshing data: $e');
    }
  }

  Future<void> _toggleDoNotDisturb() async {
    try {
      final result = await NativeDeviceService.toggleDoNotDisturb();
      setState(() {
        _dndStatus = result;
      });
      
      if (result['success'] == true) {
        _showSuccessSnackBar('Do Not Disturb ${result['newState'] == 'DND_ON' ? 'enabled' : 'disabled'}');
      } else {
        if (result['requiresPermission'] == true) {
          _showPermissionDialog();
        } else {
          _showErrorSnackBar(result['error'] ?? 'Failed to toggle DND');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error toggling DND: $e');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: const Text(
            'This app needs access to notification policy to toggle Do Not Disturb mode. '
            'Please grant permission in the settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await NativeDeviceService.openNotificationPolicySettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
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
        title: const Text('Native Bridge Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshAllData,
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
                  _buildChargingStatusCard(),
                  const SizedBox(height: 16),
                  _buildHeadsetStatusCard(),
                  const SizedBox(height: 16),
                  _buildPhoneCallStateCard(),
                  const SizedBox(height: 16),
                  _buildDoNotDisturbCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildChargingStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.battery_charging_full,
                  color: _chargingStatus['isCharging'] == true ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Status Pengisian Baterai',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Status Pengisian:', _chargingStatus['isCharging'] == true ? 'Sedang Mengisi' : 'Tidak Mengisi'),
            _buildInfoRow('Tipe Pengisian:', _chargingStatus['chargingType'] ?? 'Unknown'),
            _buildInfoRow('Level Baterai:', '${_chargingStatus['batteryLevel'] ?? 'Unknown'}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadsetStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.headphones,
                  color: _headsetStatus['isConnected'] == true ? Colors.blue : Colors.grey,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Status Headset',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Headset Terhubung:', _headsetStatus['isConnected'] == true ? 'Ya' : 'Tidak'),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneCallStateCard() {
    final callState = _phoneCallState['callState'] ?? 'UNKNOWN';
    IconData callIcon;
    Color callColor;

    switch (callState) {
      case 'RINGING':
        callIcon = Icons.call_received;
        callColor = Colors.orange;
        break;
      case 'OFFHOOK':
        callIcon = Icons.call;
        callColor = Colors.green;
        break;
      default:
        callIcon = Icons.call_end;
        callColor = Colors.grey;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(callIcon, color: callColor),
                const SizedBox(width: 8),
                const Text(
                  'Status Panggilan Telepon',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Status:', callState),
            _buildInfoRow('Kode Status:', '${_phoneCallState['callStateCode'] ?? 'Unknown'}'),
          ],
        ),
      ),
    );
  }

  Widget _buildDoNotDisturbCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.do_not_disturb,
                  color: _dndStatus['newState'] == 'DND_ON' ? Colors.red : Colors.grey,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Do Not Disturb',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Status:', _dndStatus['newState'] ?? 'Unknown'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _toggleDoNotDisturb,
                child: const Text('Toggle Do Not Disturb'),
              ),
            ),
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
