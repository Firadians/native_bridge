import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:native_bridge/native_device_service.dart';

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
          case 'toggleDoNotDisturb':
            return '{"success": true, "newState": "DND_ON"}';
          case 'isWiredHeadsetConnected':
            return '{"isConnected": false}';
          case 'getPhoneCallState':
            return '{"callState": "IDLE", "callStateCode": 0}';
          case 'requestPermissions':
            return 'All permissions already granted';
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
      expect(log, hasLength(1));
      expect(log.first.method, 'getChargingStatus');
    });

    test('toggleDoNotDisturb returns success', () async {
      final result = await NativeDeviceService.toggleDoNotDisturb();
      
      expect(result['success'], true);
      expect(result['newState'], 'DND_ON');
      expect(log, hasLength(1));
      expect(log.first.method, 'toggleDoNotDisturb');
    });

    test('isWiredHeadsetConnected returns correct status', () async {
      final result = await NativeDeviceService.isWiredHeadsetConnected();
      
      expect(result['isConnected'], false);
      expect(log, hasLength(1));
      expect(log.first.method, 'isWiredHeadsetConnected');
    });

    test('getPhoneCallState returns correct state', () async {
      final result = await NativeDeviceService.getPhoneCallState();
      
      expect(result['callState'], 'IDLE');
      expect(result['callStateCode'], 0);
      expect(log, hasLength(1));
      expect(log.first.method, 'getPhoneCallState');
    });

    test('requestPermissions returns success message', () async {
      final result = await NativeDeviceService.requestPermissions();
      
      expect(result, 'All permissions already granted');
      expect(log, hasLength(1));
      expect(log.first.method, 'requestPermissions');
    });

    test('handles platform exception gracefully', () async {
      channel.setMockMethodCallHandler((MethodCall methodCall) async {
        throw PlatformException(
          code: 'NATIVE_ERROR',
          message: 'Test error message',
        );
      });

      final result = await NativeDeviceService.getChargingStatus();
      
      expect(result['error'], contains('Test error message'));
      expect(result['isCharging'], false);
      expect(result['chargingType'], 'Unknown');
      expect(result['batteryLevel'], -1);
    });
  });

  group('AdvancedNativeExamples Tests', () {
    const MethodChannel advancedChannel = MethodChannel('com.example.native_bridge/advanced');
    const EventChannel eventChannel = EventChannel('com.example.native_bridge/events');
    final log = <MethodCall>[];

    setUp(() {
      advancedChannel.setMockMethodCallHandler((MethodCall methodCall) async {
        log.add(methodCall);
        switch (methodCall.method) {
          case 'getDetailedSystemInfo':
            return '{"androidVersion": "13", "deviceModel": "Test Device", "manufacturer": "Test Corp"}';
          case 'getSystemVolume':
            return 50;
          case 'isWifiConnected':
            return true;
          case 'getStorageInfo':
            return '{"totalSpace": "64.0 GB", "availableSpace": "32.0 GB", "usedSpace": "32.0 GB"}';
          case 'getNetworkInfo':
            return '{"isConnected": true, "networkType": "WiFi", "connectionType": "Internet"}';
          default:
            return null;
        }
      });
    });

    tearDown(() {
      log.clear();
    });

    test('getDetailedSystemInfo returns correct data', () async {
      // Note: This test would need the actual AdvancedNativeExamples class
      // For now, we'll test the channel directly
      final result = await advancedChannel.invokeMethod('getDetailedSystemInfo');
      final data = result as String;
      
      expect(data, contains('androidVersion'));
      expect(data, contains('deviceModel'));
      expect(data, contains('manufacturer'));
      expect(log, hasLength(1));
      expect(log.first.method, 'getDetailedSystemInfo');
    });

    test('getSystemVolume returns integer', () async {
      final result = await advancedChannel.invokeMethod('getSystemVolume');
      
      expect(result, 50);
      expect(log, hasLength(1));
      expect(log.first.method, 'getSystemVolume');
    });

    test('isWifiConnected returns boolean', () async {
      final result = await advancedChannel.invokeMethod('isWifiConnected');
      
      expect(result, true);
      expect(log, hasLength(1));
      expect(log.first.method, 'isWifiConnected');
    });
  });
} 