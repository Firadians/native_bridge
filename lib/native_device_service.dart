import 'package:flutter/services.dart';
import 'dart:convert';

class NativeDeviceService {
  static const MethodChannel _channel = MethodChannel('com.example.native_bridge/device_info');

  /// Mendapatkan status pengisian baterai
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

  /// Toggle mode Do Not Disturb
  static Future<Map<String, dynamic>> toggleDoNotDisturb() async {
    try {
      final String result = await _channel.invokeMethod('toggleDoNotDisturb');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': 'Failed to toggle DND: ${e.message}',
      };
    }
  }

  /// Open notification policy settings
  static Future<String> openNotificationPolicySettings() async {
    try {
      final String result = await _channel.invokeMethod('openNotificationPolicySettings');
      return result;
    } on PlatformException catch (e) {
      return 'Failed to open settings: ${e.message}';
    }
  }

  /// Mengecek apakah headset kabel terhubung
  static Future<Map<String, dynamic>> isWiredHeadsetConnected() async {
    try {
      final String result = await _channel.invokeMethod('isWiredHeadsetConnected');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to check headset status: ${e.message}',
        'isConnected': false,
      };
    }
  }

  /// Mendapatkan status panggilan telepon
  static Future<Map<String, dynamic>> getPhoneCallState() async {
    try {
      final String result = await _channel.invokeMethod('getPhoneCallState');
      return json.decode(result);
    } on PlatformException catch (e) {
      return {
        'error': 'Failed to get phone call state: ${e.message}',
        'callState': 'UNKNOWN',
        'callStateCode': -1,
      };
    }
  }

  /// Meminta permissions yang diperlukan
  static Future<String> requestPermissions() async {
    try {
      final String result = await _channel.invokeMethod('requestPermissions');
      return result;
    } on PlatformException catch (e) {
      return 'Failed to request permissions: ${e.message}';
    }
  }
} 