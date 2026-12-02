// This is a generated file - do not edit.
//
// Generated from pendant.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use recordingStateDescriptor instead')
const RecordingState$json = {
  '1': 'RecordingState',
  '2': [
    {'1': 'RECORDING_STATE_NOT_RECORDING', '2': 0},
    {'1': 'RECORDING_STATE_RECORDING', '2': 1},
    {'1': 'RECORDING_STATE_LISTENING', '2': 2},
  ],
};

/// Descriptor for `RecordingState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List recordingStateDescriptor = $convert.base64Decode(
    'Cg5SZWNvcmRpbmdTdGF0ZRIhCh1SRUNPUkRJTkdfU1RBVEVfTk9UX1JFQ09SRElORxAAEh0KGV'
    'JFQ09SRElOR19TVEFURV9SRUNPUkRJTkcQARIdChlSRUNPUkRJTkdfU1RBVEVfTElTVEVOSU5H'
    'EAI=');

@$core.Deprecated('Use syncModeDescriptor instead')
const SyncMode$json = {
  '1': 'SyncMode',
  '2': [
    {'1': 'SYNC_MODE_UNSPECIFIED', '2': 0},
    {'1': 'SYNC_MODE_REALTIME', '2': 1},
    {'1': 'SYNC_MODE_BATCH', '2': 2},
  ],
};

/// Descriptor for `SyncMode`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List syncModeDescriptor = $convert.base64Decode(
    'CghTeW5jTW9kZRIZChVTWU5DX01PREVfVU5TUEVDSUZJRUQQABIWChJTWU5DX01PREVfUkVBTF'
    'RJTUUQARITCg9TWU5DX01PREVfQkFUQ0gQAg==');

@$core.Deprecated('Use batteryStateDescriptor instead')
const BatteryState$json = {
  '1': 'BatteryState',
  '2': [
    {'1': 'BATTERY_STATE_UNKNOWN', '2': 0},
    {'1': 'BATTERY_STATE_CHARGING', '2': 1},
    {'1': 'BATTERY_STATE_DISCHARGING', '2': 2},
    {'1': 'BATTERY_STATE_NOT_CHARGING', '2': 3},
    {'1': 'BATTERY_STATE_FULL', '2': 4},
  ],
};

/// Descriptor for `BatteryState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List batteryStateDescriptor = $convert.base64Decode(
    'CgxCYXR0ZXJ5U3RhdGUSGQoVQkFUVEVSWV9TVEFURV9VTktOT1dOEAASGgoWQkFUVEVSWV9TVE'
    'FURV9DSEFSR0lORxABEh0KGUJBVFRFUllfU1RBVEVfRElTQ0hBUkdJTkcQAhIeChpCQVRURVJZ'
    'X1NUQVRFX05PVF9DSEFSR0lORxADEhYKEkJBVFRFUllfU1RBVEVfRlVMTBAE');

@$core.Deprecated('Use usbStateDescriptor instead')
const UsbState$json = {
  '1': 'UsbState',
  '2': [
    {'1': 'USB_STATE_UNKNOWN', '2': 0},
    {'1': 'USB_STATE_DISCONNECTED', '2': 1},
    {'1': 'USB_STATE_CONNECTED', '2': 2},
  ],
};

/// Descriptor for `UsbState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List usbStateDescriptor = $convert.base64Decode(
    'CghVc2JTdGF0ZRIVChFVU0JfU1RBVEVfVU5LTk9XThAAEhoKFlVTQl9TVEFURV9ESVNDT05ORU'
    'NURUQQARIXChNVU0JfU1RBVEVfQ09OTkVDVEVEEAI=');

@$core.Deprecated('Use ingestTypeDescriptor instead')
const IngestType$json = {
  '1': 'IngestType',
  '2': [
    {'1': 'INGEST_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'INGEST_TYPE_AUDIO', '2': 1},
    {'1': 'INGEST_TYPE_LOG', '2': 2},
    {'1': 'INGEST_TYPE_IMU', '2': 3},
  ],
};

/// Descriptor for `IngestType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List ingestTypeDescriptor = $convert.base64Decode(
    'CgpJbmdlc3RUeXBlEhsKF0lOR0VTVF9UWVBFX1VOU1BFQ0lGSUVEEAASFQoRSU5HRVNUX1RZUE'
    'VfQVVESU8QARITCg9JTkdFU1RfVFlQRV9MT0cQAhITCg9JTkdFU1RfVFlQRV9JTVUQAw==');

@$core.Deprecated('Use flashPageErrorDescriptor instead')
const FlashPageError$json = {
  '1': 'FlashPageError',
  '2': [
    {'1': 'FLASH_PAGE_ERROR_NONE', '2': 0},
    {'1': 'FLASH_PAGE_ERROR_READ_FAILED', '2': 1},
    {'1': 'FLASH_PAGE_ERROR_CORRUPT', '2': 2},
  ],
};

/// Descriptor for `FlashPageError`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List flashPageErrorDescriptor = $convert.base64Decode(
    'Cg5GbGFzaFBhZ2VFcnJvchIZChVGTEFTSF9QQUdFX0VSUk9SX05PTkUQABIgChxGTEFTSF9QQU'
    'dFX0VSUk9SX1JFQURfRkFJTEVEEAESHAoYRkxBU0hfUEFHRV9FUlJPUl9DT1JSVVBUEAI=');

@$core.Deprecated('Use codecTypeDescriptor instead')
const CodecType$json = {
  '1': 'CodecType',
  '2': [
    {'1': 'CODEC_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'CODEC_TYPE_OPUS', '2': 1},
    {'1': 'CODEC_TYPE_PCM', '2': 2},
  ],
};

/// Descriptor for `CodecType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List codecTypeDescriptor = $convert.base64Decode(
    'CglDb2RlY1R5cGUSGgoWQ09ERUNfVFlQRV9VTlNQRUNJRklFRBAAEhMKD0NPREVDX1RZUEVfT1'
    'BVUxABEhIKDkNPREVDX1RZUEVfUENNEAI=');

@$core.Deprecated('Use bLEMessageFromNativeToPendantDescriptor instead')
const BLEMessageFromNativeToPendant$json = {
  '1': 'BLEMessageFromNativeToPendant',
  '2': [
    {'1': 'index', '3': 1, '4': 1, '5': 5, '10': 'index'},
    {'1': 'ble_fragment_seq', '3': 2, '4': 1, '5': 5, '10': 'bleFragmentSeq'},
    {'1': 'num_fragments', '3': 3, '4': 1, '5': 5, '10': 'numFragments'},
    {'1': 'payload', '3': 4, '4': 1, '5': 12, '10': 'payload'},
  ],
};

/// Descriptor for `BLEMessageFromNativeToPendant`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bLEMessageFromNativeToPendantDescriptor =
    $convert.base64Decode(
        'Ch1CTEVNZXNzYWdlRnJvbU5hdGl2ZVRvUGVuZGFudBIUCgVpbmRleBgBIAEoBVIFaW5kZXgSKA'
        'oQYmxlX2ZyYWdtZW50X3NlcRgCIAEoBVIOYmxlRnJhZ21lbnRTZXESIwoNbnVtX2ZyYWdtZW50'
        'cxgDIAEoBVIMbnVtRnJhZ21lbnRzEhgKB3BheWxvYWQYBCABKAxSB3BheWxvYWQ=');

@$core.Deprecated('Use bLEMessageFromPendantToNativeDescriptor instead')
const BLEMessageFromPendantToNative$json = {
  '1': 'BLEMessageFromPendantToNative',
  '2': [
    {'1': 'index', '3': 1, '4': 1, '5': 5, '10': 'index'},
    {'1': 'ble_fragment_seq', '3': 2, '4': 1, '5': 5, '10': 'bleFragmentSeq'},
    {'1': 'num_fragments', '3': 3, '4': 1, '5': 5, '10': 'numFragments'},
    {'1': 'payload', '3': 4, '4': 1, '5': 12, '10': 'payload'},
  ],
};

/// Descriptor for `BLEMessageFromPendantToNative`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bLEMessageFromPendantToNativeDescriptor =
    $convert.base64Decode(
        'Ch1CTEVNZXNzYWdlRnJvbVBlbmRhbnRUb05hdGl2ZRIUCgVpbmRleBgBIAEoBVIFaW5kZXgSKA'
        'oQYmxlX2ZyYWdtZW50X3NlcRgCIAEoBVIOYmxlRnJhZ21lbnRTZXESIwoNbnVtX2ZyYWdtZW50'
        'cxgDIAEoBVIMbnVtRnJhZ21lbnRzEhgKB3BheWxvYWQYBCABKAxSB3BheWxvYWQ=');

@$core.Deprecated('Use serverCommandMsgDescriptor instead')
const ServerCommandMsg$json = {
  '1': 'ServerCommandMsg',
  '2': [
    {
      '1': 'set_manufacturing_mode',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetManufacturingMode',
      '9': 0,
      '10': 'setManufacturingMode'
    },
    {
      '1': 'set_mac_address',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetMacAddress',
      '9': 0,
      '10': 'setMacAddress'
    },
    {
      '1': 'set_led',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetLed',
      '9': 0,
      '10': 'setLed'
    },
    {
      '1': 'add_wifi_credentials',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pendant.AddWifiCredentials',
      '9': 0,
      '10': 'addWifiCredentials'
    },
    {
      '1': 'set_ble_pair',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetBLEPair',
      '9': 0,
      '10': 'setBlePair'
    },
    {
      '1': 'set_current_time',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetCurrentTime',
      '9': 0,
      '10': 'setCurrentTime'
    },
    {
      '1': 'delete_flash_page',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pendant.DeleteFlashPage',
      '9': 0,
      '10': 'deleteFlashPage'
    },
    {
      '1': 'download_flash_pages',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pendant.DownloadFlashPages',
      '9': 0,
      '10': 'downloadFlashPages'
    },
    {
      '1': 'set_ingest_token',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetIngestToken',
      '9': 0,
      '10': 'setIngestToken'
    },
    {
      '1': 'factory_reset_pendant',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pendant.FactoryResetPendant',
      '9': 0,
      '10': 'factoryResetPendant'
    },
    {
      '1': 'reset_device',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pendant.ResetDevice',
      '9': 0,
      '10': 'resetDevice'
    },
    {
      '1': 'authenticate_success_ack',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pendant.AuthenticateSuccessAckMessage',
      '9': 0,
      '10': 'authenticateSuccessAck'
    },
    {
      '1': 'set_device_name',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetDeviceName',
      '9': 0,
      '10': 'setDeviceName'
    },
    {
      '1': 'get_device_info',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.pendant.GetDeviceInfo',
      '9': 0,
      '10': 'getDeviceInfo'
    },
    {
      '1': 'unpair_bluetooth',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.pendant.UnpairBluetooth',
      '9': 0,
      '10': 'unpairBluetooth'
    },
    {
      '1': 'set_debug_features',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetDebugFeatures',
      '9': 0,
      '10': 'setDebugFeatures'
    },
    {
      '1': 'start_recording',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.pendant.StartRecording',
      '9': 0,
      '10': 'startRecording'
    },
    {
      '1': 'stop_recording',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.pendant.StopRecording',
      '9': 0,
      '10': 'stopRecording'
    },
    {
      '1': 'connect_to_wifi',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.pendant.ConnectToWifi',
      '9': 0,
      '10': 'connectToWifi'
    },
    {
      '1': 'connect_to_backend',
      '3': 20,
      '4': 1,
      '5': 11,
      '6': '.pendant.ConnectToBackend',
      '9': 0,
      '10': 'connectToBackend'
    },
    {
      '1': 'get_device_status',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.pendant.GetDeviceStatus',
      '9': 0,
      '10': 'getDeviceStatus'
    },
    {
      '1': 'set_server_info',
      '3': 22,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetServerInfo',
      '9': 0,
      '10': 'setServerInfo'
    },
    {
      '1': 'disconnect_wifi',
      '3': 23,
      '4': 1,
      '5': 11,
      '6': '.pendant.DisconnectWifi',
      '9': 0,
      '10': 'disconnectWifi'
    },
    {
      '1': 'set_vad_threshold',
      '3': 24,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetVADThreshold',
      '9': 0,
      '10': 'setVadThreshold'
    },
    {
      '1': 'clear_pendant_storage',
      '3': 25,
      '4': 1,
      '5': 11,
      '6': '.pendant.ClearPendantStorage',
      '9': 0,
      '10': 'clearPendantStorage'
    },
    {
      '1': 'set_led_brightness',
      '3': 26,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetLEDBrightness',
      '9': 0,
      '10': 'setLedBrightness'
    },
    {
      '1': 'set_device_on_shipping_mode',
      '3': 27,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetDeviceOnShippingMode',
      '9': 0,
      '10': 'setDeviceOnShippingMode'
    },
    {
      '1': 'set_audio_encryption_server_public_key',
      '3': 28,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetServerPublicKey',
      '9': 0,
      '10': 'setAudioEncryptionServerPublicKey'
    },
    {
      '1': 'prepare_for_firmware_update',
      '3': 29,
      '4': 1,
      '5': 11,
      '6': '.pendant.PrepareForFirmwareUpdate',
      '9': 0,
      '10': 'prepareForFirmwareUpdate'
    },
    {
      '1': 'sync_firmware_update_state',
      '3': 31,
      '4': 1,
      '5': 11,
      '6': '.pendant.SyncFirmwareUpdateState',
      '9': 0,
      '10': 'syncFirmwareUpdateState'
    },
    {
      '1': 'push_opus_frames',
      '3': 32,
      '4': 1,
      '5': 11,
      '6': '.pendant.PushOpusFrames',
      '9': 0,
      '10': 'pushOpusFrames'
    },
    {
      '1': 'real_time_audio_ack',
      '3': 33,
      '4': 1,
      '5': 11,
      '6': '.pendant.RealTimeAudioAck',
      '9': 0,
      '10': 'realTimeAudioAck'
    },
    {
      '1': 'real_time_audio_data',
      '3': 34,
      '4': 1,
      '5': 11,
      '6': '.pendant.RealTimeAudioData',
      '9': 0,
      '10': 'realTimeAudioData'
    },
    {
      '1': 'request_data',
      '3': 30,
      '4': 1,
      '5': 11,
      '6': '.pendant.RequestData',
      '9': 1,
      '10': 'requestData',
      '17': true
    },
  ],
  '8': [
    {'1': 'content'},
    {'1': '_request_data'},
  ],
};

/// Descriptor for `ServerCommandMsg`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverCommandMsgDescriptor = $convert.base64Decode(
    'ChBTZXJ2ZXJDb21tYW5kTXNnElUKFnNldF9tYW51ZmFjdHVyaW5nX21vZGUYASABKAsyHS5wZW'
    '5kYW50LlNldE1hbnVmYWN0dXJpbmdNb2RlSABSFHNldE1hbnVmYWN0dXJpbmdNb2RlEkAKD3Nl'
    'dF9tYWNfYWRkcmVzcxgCIAEoCzIWLnBlbmRhbnQuU2V0TWFjQWRkcmVzc0gAUg1zZXRNYWNBZG'
    'RyZXNzEioKB3NldF9sZWQYAyABKAsyDy5wZW5kYW50LlNldExlZEgAUgZzZXRMZWQSTwoUYWRk'
    'X3dpZmlfY3JlZGVudGlhbHMYBCABKAsyGy5wZW5kYW50LkFkZFdpZmlDcmVkZW50aWFsc0gAUh'
    'JhZGRXaWZpQ3JlZGVudGlhbHMSNwoMc2V0X2JsZV9wYWlyGAUgASgLMhMucGVuZGFudC5TZXRC'
    'TEVQYWlySABSCnNldEJsZVBhaXISQwoQc2V0X2N1cnJlbnRfdGltZRgGIAEoCzIXLnBlbmRhbn'
    'QuU2V0Q3VycmVudFRpbWVIAFIOc2V0Q3VycmVudFRpbWUSRgoRZGVsZXRlX2ZsYXNoX3BhZ2UY'
    'ByABKAsyGC5wZW5kYW50LkRlbGV0ZUZsYXNoUGFnZUgAUg9kZWxldGVGbGFzaFBhZ2USTwoUZG'
    '93bmxvYWRfZmxhc2hfcGFnZXMYCCABKAsyGy5wZW5kYW50LkRvd25sb2FkRmxhc2hQYWdlc0gA'
    'UhJkb3dubG9hZEZsYXNoUGFnZXMSQwoQc2V0X2luZ2VzdF90b2tlbhgJIAEoCzIXLnBlbmRhbn'
    'QuU2V0SW5nZXN0VG9rZW5IAFIOc2V0SW5nZXN0VG9rZW4SUgoVZmFjdG9yeV9yZXNldF9wZW5k'
    'YW50GAogASgLMhwucGVuZGFudC5GYWN0b3J5UmVzZXRQZW5kYW50SABSE2ZhY3RvcnlSZXNldF'
    'BlbmRhbnQSOQoMcmVzZXRfZGV2aWNlGAsgASgLMhQucGVuZGFudC5SZXNldERldmljZUgAUgty'
    'ZXNldERldmljZRJiChhhdXRoZW50aWNhdGVfc3VjY2Vzc19hY2sYDCABKAsyJi5wZW5kYW50Lk'
    'F1dGhlbnRpY2F0ZVN1Y2Nlc3NBY2tNZXNzYWdlSABSFmF1dGhlbnRpY2F0ZVN1Y2Nlc3NBY2sS'
    'QAoPc2V0X2RldmljZV9uYW1lGA0gASgLMhYucGVuZGFudC5TZXREZXZpY2VOYW1lSABSDXNldE'
    'RldmljZU5hbWUSQAoPZ2V0X2RldmljZV9pbmZvGA4gASgLMhYucGVuZGFudC5HZXREZXZpY2VJ'
    'bmZvSABSDWdldERldmljZUluZm8SRQoQdW5wYWlyX2JsdWV0b290aBgPIAEoCzIYLnBlbmRhbn'
    'QuVW5wYWlyQmx1ZXRvb3RoSABSD3VucGFpckJsdWV0b290aBJJChJzZXRfZGVidWdfZmVhdHVy'
    'ZXMYECABKAsyGS5wZW5kYW50LlNldERlYnVnRmVhdHVyZXNIAFIQc2V0RGVidWdGZWF0dXJlcx'
    'JCCg9zdGFydF9yZWNvcmRpbmcYESABKAsyFy5wZW5kYW50LlN0YXJ0UmVjb3JkaW5nSABSDnN0'
    'YXJ0UmVjb3JkaW5nEj8KDnN0b3BfcmVjb3JkaW5nGBIgASgLMhYucGVuZGFudC5TdG9wUmVjb3'
    'JkaW5nSABSDXN0b3BSZWNvcmRpbmcSQAoPY29ubmVjdF90b193aWZpGBMgASgLMhYucGVuZGFu'
    'dC5Db25uZWN0VG9XaWZpSABSDWNvbm5lY3RUb1dpZmkSSQoSY29ubmVjdF90b19iYWNrZW5kGB'
    'QgASgLMhkucGVuZGFudC5Db25uZWN0VG9CYWNrZW5kSABSEGNvbm5lY3RUb0JhY2tlbmQSRgoR'
    'Z2V0X2RldmljZV9zdGF0dXMYFSABKAsyGC5wZW5kYW50LkdldERldmljZVN0YXR1c0gAUg9nZX'
    'REZXZpY2VTdGF0dXMSQAoPc2V0X3NlcnZlcl9pbmZvGBYgASgLMhYucGVuZGFudC5TZXRTZXJ2'
    'ZXJJbmZvSABSDXNldFNlcnZlckluZm8SQgoPZGlzY29ubmVjdF93aWZpGBcgASgLMhcucGVuZG'
    'FudC5EaXNjb25uZWN0V2lmaUgAUg5kaXNjb25uZWN0V2lmaRJGChFzZXRfdmFkX3RocmVzaG9s'
    'ZBgYIAEoCzIYLnBlbmRhbnQuU2V0VkFEVGhyZXNob2xkSABSD3NldFZhZFRocmVzaG9sZBJSCh'
    'VjbGVhcl9wZW5kYW50X3N0b3JhZ2UYGSABKAsyHC5wZW5kYW50LkNsZWFyUGVuZGFudFN0b3Jh'
    'Z2VIAFITY2xlYXJQZW5kYW50U3RvcmFnZRJJChJzZXRfbGVkX2JyaWdodG5lc3MYGiABKAsyGS'
    '5wZW5kYW50LlNldExFREJyaWdodG5lc3NIAFIQc2V0TGVkQnJpZ2h0bmVzcxJgChtzZXRfZGV2'
    'aWNlX29uX3NoaXBwaW5nX21vZGUYGyABKAsyIC5wZW5kYW50LlNldERldmljZU9uU2hpcHBpbm'
    'dNb2RlSABSF3NldERldmljZU9uU2hpcHBpbmdNb2RlEnAKJnNldF9hdWRpb19lbmNyeXB0aW9u'
    'X3NlcnZlcl9wdWJsaWNfa2V5GBwgASgLMhsucGVuZGFudC5TZXRTZXJ2ZXJQdWJsaWNLZXlIAF'
    'Ihc2V0QXVkaW9FbmNyeXB0aW9uU2VydmVyUHVibGljS2V5EmIKG3ByZXBhcmVfZm9yX2Zpcm13'
    'YXJlX3VwZGF0ZRgdIAEoCzIhLnBlbmRhbnQuUHJlcGFyZUZvckZpcm13YXJlVXBkYXRlSABSGH'
    'ByZXBhcmVGb3JGaXJtd2FyZVVwZGF0ZRJfChpzeW5jX2Zpcm13YXJlX3VwZGF0ZV9zdGF0ZRgf'
    'IAEoCzIgLnBlbmRhbnQuU3luY0Zpcm13YXJlVXBkYXRlU3RhdGVIAFIXc3luY0Zpcm13YXJlVX'
    'BkYXRlU3RhdGUSQwoQcHVzaF9vcHVzX2ZyYW1lcxggIAEoCzIXLnBlbmRhbnQuUHVzaE9wdXNG'
    'cmFtZXNIAFIOcHVzaE9wdXNGcmFtZXMSSgoTcmVhbF90aW1lX2F1ZGlvX2FjaxghIAEoCzIZLn'
    'BlbmRhbnQuUmVhbFRpbWVBdWRpb0Fja0gAUhByZWFsVGltZUF1ZGlvQWNrEk0KFHJlYWxfdGlt'
    'ZV9hdWRpb19kYXRhGCIgASgLMhoucGVuZGFudC5SZWFsVGltZUF1ZGlvRGF0YUgAUhFyZWFsVG'
    'ltZUF1ZGlvRGF0YRI8CgxyZXF1ZXN0X2RhdGEYHiABKAsyFC5wZW5kYW50LlJlcXVlc3REYXRh'
    'SAFSC3JlcXVlc3REYXRhiAEBQgkKB2NvbnRlbnRCDwoNX3JlcXVlc3RfZGF0YQ==');

@$core.Deprecated('Use setManufacturingModeDescriptor instead')
const SetManufacturingMode$json = {
  '1': 'SetManufacturingMode',
};

/// Descriptor for `SetManufacturingMode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setManufacturingModeDescriptor =
    $convert.base64Decode('ChRTZXRNYW51ZmFjdHVyaW5nTW9kZQ==');

@$core.Deprecated('Use setMacAddressDescriptor instead')
const SetMacAddress$json = {
  '1': 'SetMacAddress',
  '2': [
    {'1': 'mac_address', '3': 1, '4': 1, '5': 12, '10': 'macAddress'},
  ],
};

/// Descriptor for `SetMacAddress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setMacAddressDescriptor = $convert.base64Decode(
    'Cg1TZXRNYWNBZGRyZXNzEh8KC21hY19hZGRyZXNzGAEgASgMUgptYWNBZGRyZXNz');

@$core.Deprecated('Use setLedDescriptor instead')
const SetLed$json = {
  '1': 'SetLed',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 5, '10': 'state'},
  ],
};

/// Descriptor for `SetLed`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setLedDescriptor =
    $convert.base64Decode('CgZTZXRMZWQSFAoFc3RhdGUYASABKAVSBXN0YXRl');

@$core.Deprecated('Use addWifiCredentialsDescriptor instead')
const AddWifiCredentials$json = {
  '1': 'AddWifiCredentials',
  '2': [
    {'1': 'ssid', '3': 1, '4': 1, '5': 9, '10': 'ssid'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
  ],
};

/// Descriptor for `AddWifiCredentials`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addWifiCredentialsDescriptor = $convert.base64Decode(
    'ChJBZGRXaWZpQ3JlZGVudGlhbHMSEgoEc3NpZBgBIAEoCVIEc3NpZBIaCghwYXNzd29yZBgCIA'
    'EoCVIIcGFzc3dvcmQ=');

@$core.Deprecated('Use setBLEPairDescriptor instead')
const SetBLEPair$json = {
  '1': 'SetBLEPair',
  '2': [
    {'1': 'enable', '3': 1, '4': 1, '5': 8, '10': 'enable'},
  ],
};

/// Descriptor for `SetBLEPair`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setBLEPairDescriptor =
    $convert.base64Decode('CgpTZXRCTEVQYWlyEhYKBmVuYWJsZRgBIAEoCFIGZW5hYmxl');

@$core.Deprecated('Use setCurrentTimeDescriptor instead')
const SetCurrentTime$json = {
  '1': 'SetCurrentTime',
  '2': [
    {'1': 'timestamp_ms', '3': 1, '4': 1, '5': 3, '10': 'timestampMs'},
  ],
};

/// Descriptor for `SetCurrentTime`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setCurrentTimeDescriptor = $convert.base64Decode(
    'Cg5TZXRDdXJyZW50VGltZRIhCgx0aW1lc3RhbXBfbXMYASABKANSC3RpbWVzdGFtcE1z');

@$core.Deprecated('Use deleteFlashPageDescriptor instead')
const DeleteFlashPage$json = {
  '1': 'DeleteFlashPage',
  '2': [
    {'1': 'page_index', '3': 1, '4': 1, '5': 5, '10': 'pageIndex'},
  ],
};

/// Descriptor for `DeleteFlashPage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteFlashPageDescriptor = $convert.base64Decode(
    'Cg9EZWxldGVGbGFzaFBhZ2USHQoKcGFnZV9pbmRleBgBIAEoBVIJcGFnZUluZGV4');

@$core.Deprecated('Use downloadFlashPagesDescriptor instead')
const DownloadFlashPages$json = {
  '1': 'DownloadFlashPages',
  '2': [
    {
      '1': 'batch_mode_enabled',
      '3': 1,
      '4': 1,
      '5': 8,
      '10': 'batchModeEnabled'
    },
    {
      '1': 'real_time_mode_enabled',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'realTimeModeEnabled'
    },
  ],
};

/// Descriptor for `DownloadFlashPages`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List downloadFlashPagesDescriptor = $convert.base64Decode(
    'ChJEb3dubG9hZEZsYXNoUGFnZXMSLAoSYmF0Y2hfbW9kZV9lbmFibGVkGAEgASgIUhBiYXRjaE'
    '1vZGVFbmFibGVkEjMKFnJlYWxfdGltZV9tb2RlX2VuYWJsZWQYAiABKAhSE3JlYWxUaW1lTW9k'
    'ZUVuYWJsZWQ=');

@$core.Deprecated('Use setIngestTokenDescriptor instead')
const SetIngestToken$json = {
  '1': 'SetIngestToken',
  '2': [
    {'1': 'token', '3': 1, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `SetIngestToken`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setIngestTokenDescriptor = $convert
    .base64Decode('Cg5TZXRJbmdlc3RUb2tlbhIUCgV0b2tlbhgBIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use factoryResetPendantDescriptor instead')
const FactoryResetPendant$json = {
  '1': 'FactoryResetPendant',
};

/// Descriptor for `FactoryResetPendant`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List factoryResetPendantDescriptor =
    $convert.base64Decode('ChNGYWN0b3J5UmVzZXRQZW5kYW50');

@$core.Deprecated('Use resetDeviceDescriptor instead')
const ResetDevice$json = {
  '1': 'ResetDevice',
};

/// Descriptor for `ResetDevice`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resetDeviceDescriptor =
    $convert.base64Decode('CgtSZXNldERldmljZQ==');

@$core.Deprecated('Use authenticateSuccessAckMessageDescriptor instead')
const AuthenticateSuccessAckMessage$json = {
  '1': 'AuthenticateSuccessAckMessage',
};

/// Descriptor for `AuthenticateSuccessAckMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List authenticateSuccessAckMessageDescriptor =
    $convert.base64Decode('Ch1BdXRoZW50aWNhdGVTdWNjZXNzQWNrTWVzc2FnZQ==');

@$core.Deprecated('Use setDeviceNameDescriptor instead')
const SetDeviceName$json = {
  '1': 'SetDeviceName',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SetDeviceName`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDeviceNameDescriptor =
    $convert.base64Decode('Cg1TZXREZXZpY2VOYW1lEhIKBG5hbWUYASABKAlSBG5hbWU=');

@$core.Deprecated('Use getDeviceInfoDescriptor instead')
const GetDeviceInfo$json = {
  '1': 'GetDeviceInfo',
};

/// Descriptor for `GetDeviceInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDeviceInfoDescriptor =
    $convert.base64Decode('Cg1HZXREZXZpY2VJbmZv');

@$core.Deprecated('Use unpairBluetoothDescriptor instead')
const UnpairBluetooth$json = {
  '1': 'UnpairBluetooth',
};

/// Descriptor for `UnpairBluetooth`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unpairBluetoothDescriptor =
    $convert.base64Decode('Cg9VbnBhaXJCbHVldG9vdGg=');

@$core.Deprecated('Use setDebugFeaturesDescriptor instead')
const SetDebugFeatures$json = {
  '1': 'SetDebugFeatures',
  '2': [
    {'1': 'enable', '3': 1, '4': 1, '5': 8, '10': 'enable'},
  ],
};

/// Descriptor for `SetDebugFeatures`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDebugFeaturesDescriptor = $convert
    .base64Decode('ChBTZXREZWJ1Z0ZlYXR1cmVzEhYKBmVuYWJsZRgBIAEoCFIGZW5hYmxl');

@$core.Deprecated('Use startRecordingDescriptor instead')
const StartRecording$json = {
  '1': 'StartRecording',
};

/// Descriptor for `StartRecording`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startRecordingDescriptor =
    $convert.base64Decode('Cg5TdGFydFJlY29yZGluZw==');

@$core.Deprecated('Use stopRecordingDescriptor instead')
const StopRecording$json = {
  '1': 'StopRecording',
};

/// Descriptor for `StopRecording`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stopRecordingDescriptor =
    $convert.base64Decode('Cg1TdG9wUmVjb3JkaW5n');

@$core.Deprecated('Use connectToWifiDescriptor instead')
const ConnectToWifi$json = {
  '1': 'ConnectToWifi',
  '2': [
    {'1': 'ssid', '3': 1, '4': 1, '5': 9, '10': 'ssid'},
  ],
};

/// Descriptor for `ConnectToWifi`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectToWifiDescriptor =
    $convert.base64Decode('Cg1Db25uZWN0VG9XaWZpEhIKBHNzaWQYASABKAlSBHNzaWQ=');

@$core.Deprecated('Use connectToBackendDescriptor instead')
const ConnectToBackend$json = {
  '1': 'ConnectToBackend',
};

/// Descriptor for `ConnectToBackend`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectToBackendDescriptor =
    $convert.base64Decode('ChBDb25uZWN0VG9CYWNrZW5k');

@$core.Deprecated('Use getDeviceStatusDescriptor instead')
const GetDeviceStatus$json = {
  '1': 'GetDeviceStatus',
};

/// Descriptor for `GetDeviceStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDeviceStatusDescriptor =
    $convert.base64Decode('Cg9HZXREZXZpY2VTdGF0dXM=');

@$core.Deprecated('Use setServerInfoDescriptor instead')
const SetServerInfo$json = {
  '1': 'SetServerInfo',
  '2': [
    {'1': 'server_url', '3': 1, '4': 1, '5': 9, '10': 'serverUrl'},
  ],
};

/// Descriptor for `SetServerInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setServerInfoDescriptor = $convert.base64Decode(
    'Cg1TZXRTZXJ2ZXJJbmZvEh0KCnNlcnZlcl91cmwYASABKAlSCXNlcnZlclVybA==');

@$core.Deprecated('Use disconnectWifiDescriptor instead')
const DisconnectWifi$json = {
  '1': 'DisconnectWifi',
};

/// Descriptor for `DisconnectWifi`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List disconnectWifiDescriptor =
    $convert.base64Decode('Cg5EaXNjb25uZWN0V2lmaQ==');

@$core.Deprecated('Use setVADThresholdDescriptor instead')
const SetVADThreshold$json = {
  '1': 'SetVADThreshold',
  '2': [
    {'1': 'threshold', '3': 1, '4': 1, '5': 2, '10': 'threshold'},
  ],
};

/// Descriptor for `SetVADThreshold`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setVADThresholdDescriptor = $convert.base64Decode(
    'Cg9TZXRWQURUaHJlc2hvbGQSHAoJdGhyZXNob2xkGAEgASgCUgl0aHJlc2hvbGQ=');

@$core.Deprecated('Use clearPendantStorageDescriptor instead')
const ClearPendantStorage$json = {
  '1': 'ClearPendantStorage',
};

/// Descriptor for `ClearPendantStorage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List clearPendantStorageDescriptor =
    $convert.base64Decode('ChNDbGVhclBlbmRhbnRTdG9yYWdl');

@$core.Deprecated('Use setLEDBrightnessDescriptor instead')
const SetLEDBrightness$json = {
  '1': 'SetLEDBrightness',
  '2': [
    {'1': 'brightness', '3': 1, '4': 1, '5': 5, '10': 'brightness'},
  ],
};

/// Descriptor for `SetLEDBrightness`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setLEDBrightnessDescriptor = $convert.base64Decode(
    'ChBTZXRMRURCcmlnaHRuZXNzEh4KCmJyaWdodG5lc3MYASABKAVSCmJyaWdodG5lc3M=');

@$core.Deprecated('Use setDeviceOnShippingModeDescriptor instead')
const SetDeviceOnShippingMode$json = {
  '1': 'SetDeviceOnShippingMode',
};

/// Descriptor for `SetDeviceOnShippingMode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDeviceOnShippingModeDescriptor =
    $convert.base64Decode('ChdTZXREZXZpY2VPblNoaXBwaW5nTW9kZQ==');

@$core.Deprecated('Use setServerPublicKeyDescriptor instead')
const SetServerPublicKey$json = {
  '1': 'SetServerPublicKey',
  '2': [
    {'1': 'public_key', '3': 1, '4': 1, '5': 12, '10': 'publicKey'},
  ],
};

/// Descriptor for `SetServerPublicKey`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setServerPublicKeyDescriptor =
    $convert.base64Decode(
        'ChJTZXRTZXJ2ZXJQdWJsaWNLZXkSHQoKcHVibGljX2tleRgBIAEoDFIJcHVibGljS2V5');

@$core.Deprecated('Use prepareForFirmwareUpdateDescriptor instead')
const PrepareForFirmwareUpdate$json = {
  '1': 'PrepareForFirmwareUpdate',
};

/// Descriptor for `PrepareForFirmwareUpdate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List prepareForFirmwareUpdateDescriptor =
    $convert.base64Decode('ChhQcmVwYXJlRm9yRmlybXdhcmVVcGRhdGU=');

@$core.Deprecated('Use syncFirmwareUpdateStateDescriptor instead')
const SyncFirmwareUpdateState$json = {
  '1': 'SyncFirmwareUpdateState',
};

/// Descriptor for `SyncFirmwareUpdateState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncFirmwareUpdateStateDescriptor =
    $convert.base64Decode('ChdTeW5jRmlybXdhcmVVcGRhdGVTdGF0ZQ==');

@$core.Deprecated('Use pushOpusFramesDescriptor instead')
const PushOpusFrames$json = {
  '1': 'PushOpusFrames',
  '2': [
    {'1': 'frames', '3': 1, '4': 1, '5': 12, '10': 'frames'},
  ],
};

/// Descriptor for `PushOpusFrames`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pushOpusFramesDescriptor = $convert
    .base64Decode('Cg5QdXNoT3B1c0ZyYW1lcxIWCgZmcmFtZXMYASABKAxSBmZyYW1lcw==');

@$core.Deprecated('Use realTimeAudioAckDescriptor instead')
const RealTimeAudioAck$json = {
  '1': 'RealTimeAudioAck',
  '2': [
    {'1': 'seq', '3': 1, '4': 1, '5': 3, '10': 'seq'},
  ],
};

/// Descriptor for `RealTimeAudioAck`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List realTimeAudioAckDescriptor =
    $convert.base64Decode('ChBSZWFsVGltZUF1ZGlvQWNrEhAKA3NlcRgBIAEoA1IDc2Vx');

@$core.Deprecated('Use realTimeAudioDataDescriptor instead')
const RealTimeAudioData$json = {
  '1': 'RealTimeAudioData',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'seq', '3': 2, '4': 1, '5': 3, '10': 'seq'},
  ],
};

/// Descriptor for `RealTimeAudioData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List realTimeAudioDataDescriptor = $convert.base64Decode(
    'ChFSZWFsVGltZUF1ZGlvRGF0YRISCgRkYXRhGAEgASgMUgRkYXRhEhAKA3NlcRgCIAEoA1IDc2'
    'Vx');

@$core.Deprecated('Use requestDataDescriptor instead')
const RequestData$json = {
  '1': 'RequestData',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 5, '10': 'requestId'},
  ],
};

/// Descriptor for `RequestData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List requestDataDescriptor = $convert.base64Decode(
    'CgtSZXF1ZXN0RGF0YRIdCgpyZXF1ZXN0X2lkGAEgASgFUglyZXF1ZXN0SWQ=');

@$core.Deprecated('Use pendantAllMsgDescriptor instead')
const PendantAllMsg$json = {
  '1': 'PendantAllMsg',
  '2': [
    {
      '1': 'device_info',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pendant.DeviceInfoMsg',
      '9': 0,
      '10': 'deviceInfo'
    },
    {
      '1': 'storage_buffer',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pendant.StorageBufferMsg',
      '9': 0,
      '10': 'storageBuffer'
    },
    {
      '1': 'set_current_time_response',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetCurrentTimeResponse',
      '9': 0,
      '10': 'setCurrentTimeResponse'
    },
    {
      '1': 'authenticate_ingest',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pendant.AuthenticateIngestMessage',
      '9': 0,
      '10': 'authenticateIngest'
    },
    {
      '1': 'device_status',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pendant.DeviceStatus',
      '9': 0,
      '10': 'deviceStatus'
    },
    {
      '1': 'battery_status',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pendant.BatteryStatus',
      '9': 0,
      '10': 'batteryStatus'
    },
    {
      '1': 'button_status',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pendant.ButtonStatus',
      '9': 0,
      '10': 'buttonStatus'
    },
    {
      '1': 'real_time_audio_data',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pendant.RealTimeAudioDataResponse',
      '9': 0,
      '10': 'realTimeAudioData'
    },
    {
      '1': 'real_time_audio_ack',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pendant.RealTimeAudioAckResponse',
      '9': 0,
      '10': 'realTimeAudioAck'
    },
    {
      '1': 'response_data',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pendant.ResponseData',
      '9': 1,
      '10': 'responseData',
      '17': true
    },
  ],
  '8': [
    {'1': 'content'},
    {'1': '_response_data'},
  ],
};

/// Descriptor for `PendantAllMsg`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pendantAllMsgDescriptor = $convert.base64Decode(
    'Cg1QZW5kYW50QWxsTXNnEjkKC2RldmljZV9pbmZvGAEgASgLMhYucGVuZGFudC5EZXZpY2VJbm'
    'ZvTXNnSABSCmRldmljZUluZm8SQgoOc3RvcmFnZV9idWZmZXIYAiABKAsyGS5wZW5kYW50LlN0'
    'b3JhZ2VCdWZmZXJNc2dIAFINc3RvcmFnZUJ1ZmZlchJcChlzZXRfY3VycmVudF90aW1lX3Jlc3'
    'BvbnNlGAMgASgLMh8ucGVuZGFudC5TZXRDdXJyZW50VGltZVJlc3BvbnNlSABSFnNldEN1cnJl'
    'bnRUaW1lUmVzcG9uc2USVQoTYXV0aGVudGljYXRlX2luZ2VzdBgEIAEoCzIiLnBlbmRhbnQuQX'
    'V0aGVudGljYXRlSW5nZXN0TWVzc2FnZUgAUhJhdXRoZW50aWNhdGVJbmdlc3QSPAoNZGV2aWNl'
    'X3N0YXR1cxgFIAEoCzIVLnBlbmRhbnQuRGV2aWNlU3RhdHVzSABSDGRldmljZVN0YXR1cxI/Cg'
    '5iYXR0ZXJ5X3N0YXR1cxgHIAEoCzIWLnBlbmRhbnQuQmF0dGVyeVN0YXR1c0gAUg1iYXR0ZXJ5'
    'U3RhdHVzEjwKDWJ1dHRvbl9zdGF0dXMYCCABKAsyFS5wZW5kYW50LkJ1dHRvblN0YXR1c0gAUg'
    'xidXR0b25TdGF0dXMSVQoUcmVhbF90aW1lX2F1ZGlvX2RhdGEYCSABKAsyIi5wZW5kYW50LlJl'
    'YWxUaW1lQXVkaW9EYXRhUmVzcG9uc2VIAFIRcmVhbFRpbWVBdWRpb0RhdGESUgoTcmVhbF90aW'
    '1lX2F1ZGlvX2FjaxgKIAEoCzIhLnBlbmRhbnQuUmVhbFRpbWVBdWRpb0Fja1Jlc3BvbnNlSABS'
    'EHJlYWxUaW1lQXVkaW9BY2sSPwoNcmVzcG9uc2VfZGF0YRgGIAEoCzIVLnBlbmRhbnQuUmVzcG'
    '9uc2VEYXRhSAFSDHJlc3BvbnNlRGF0YYgBAUIJCgdjb250ZW50QhAKDl9yZXNwb25zZV9kYXRh');

@$core.Deprecated('Use deviceInfoMsgDescriptor instead')
const DeviceInfoMsg$json = {
  '1': 'DeviceInfoMsg',
  '2': [
    {'1': 'firmware_version', '3': 3, '4': 1, '5': 9, '10': 'firmwareVersion'},
    {'1': 'mac_address', '3': 9, '4': 1, '5': 12, '10': 'macAddress'},
  ],
};

/// Descriptor for `DeviceInfoMsg`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceInfoMsgDescriptor = $convert.base64Decode(
    'Cg1EZXZpY2VJbmZvTXNnEikKEGZpcm13YXJlX3ZlcnNpb24YAyABKAlSD2Zpcm13YXJlVmVyc2'
    'lvbhIfCgttYWNfYWRkcmVzcxgJIAEoDFIKbWFjQWRkcmVzcw==');

@$core.Deprecated('Use storageBufferMsgDescriptor instead')
const StorageBufferMsg$json = {
  '1': 'StorageBufferMsg',
  '2': [
    {
      '1': 'ingest_type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pendant.IngestType',
      '10': 'ingestType'
    },
    {'1': 'session', '3': 2, '4': 1, '5': 5, '10': 'session'},
    {'1': 'run', '3': 3, '4': 1, '5': 5, '10': 'run'},
    {'1': 'seq', '3': 4, '4': 1, '5': 3, '10': 'seq'},
    {'1': 'index', '3': 5, '4': 1, '5': 5, '10': 'index'},
    {'1': 'flash_page', '3': 6, '4': 1, '5': 12, '10': 'flashPage'},
    {
      '1': 'flash_page_error',
      '3': 7,
      '4': 1,
      '5': 14,
      '6': '.pendant.FlashPageError',
      '10': 'flashPageError'
    },
  ],
};

/// Descriptor for `StorageBufferMsg`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageBufferMsgDescriptor = $convert.base64Decode(
    'ChBTdG9yYWdlQnVmZmVyTXNnEjQKC2luZ2VzdF90eXBlGAEgASgOMhMucGVuZGFudC5Jbmdlc3'
    'RUeXBlUgppbmdlc3RUeXBlEhgKB3Nlc3Npb24YAiABKAVSB3Nlc3Npb24SEAoDcnVuGAMgASgF'
    'UgNydW4SEAoDc2VxGAQgASgDUgNzZXESFAoFaW5kZXgYBSABKAVSBWluZGV4Eh0KCmZsYXNoX3'
    'BhZ2UYBiABKAxSCWZsYXNoUGFnZRJBChBmbGFzaF9wYWdlX2Vycm9yGAcgASgOMhcucGVuZGFu'
    'dC5GbGFzaFBhZ2VFcnJvclIOZmxhc2hQYWdlRXJyb3I=');

@$core.Deprecated('Use setCurrentTimeResponseDescriptor instead')
const SetCurrentTimeResponse$json = {
  '1': 'SetCurrentTimeResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `SetCurrentTimeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setCurrentTimeResponseDescriptor =
    $convert.base64Decode(
        'ChZTZXRDdXJyZW50VGltZVJlc3BvbnNlEhgKB3N1Y2Nlc3MYASABKAhSB3N1Y2Nlc3M=');

@$core.Deprecated('Use authenticateIngestMessageDescriptor instead')
const AuthenticateIngestMessage$json = {
  '1': 'AuthenticateIngestMessage',
  '2': [
    {'1': 'authenticated', '3': 1, '4': 1, '5': 8, '10': 'authenticated'},
    {'1': 'challenge', '3': 2, '4': 1, '5': 9, '10': 'challenge'},
  ],
};

/// Descriptor for `AuthenticateIngestMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List authenticateIngestMessageDescriptor =
    $convert.base64Decode(
        'ChlBdXRoZW50aWNhdGVJbmdlc3RNZXNzYWdlEiQKDWF1dGhlbnRpY2F0ZWQYASABKAhSDWF1dG'
        'hlbnRpY2F0ZWQSHAoJY2hhbGxlbmdlGAIgASgJUgljaGFsbGVuZ2U=');

@$core.Deprecated('Use storageStateDescriptor instead')
const StorageState$json = {
  '1': 'StorageState',
  '2': [
    {'1': 'oldest_flash_page', '3': 1, '4': 1, '5': 5, '10': 'oldestFlashPage'},
    {'1': 'newest_flash_page', '3': 2, '4': 1, '5': 5, '10': 'newestFlashPage'},
    {
      '1': 'current_storage_session',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'currentStorageSession'
    },
    {
      '1': 'free_capture_pages',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'freeCapturePages'
    },
    {
      '1': 'total_capture_pages',
      '3': 5,
      '4': 1,
      '5': 5,
      '10': 'totalCapturePages'
    },
  ],
};

/// Descriptor for `StorageState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageStateDescriptor = $convert.base64Decode(
    'CgxTdG9yYWdlU3RhdGUSKgoRb2xkZXN0X2ZsYXNoX3BhZ2UYASABKAVSD29sZGVzdEZsYXNoUG'
    'FnZRIqChFuZXdlc3RfZmxhc2hfcGFnZRgCIAEoBVIPbmV3ZXN0Rmxhc2hQYWdlEjYKF2N1cnJl'
    'bnRfc3RvcmFnZV9zZXNzaW9uGAMgASgFUhVjdXJyZW50U3RvcmFnZVNlc3Npb24SLAoSZnJlZV'
    '9jYXB0dXJlX3BhZ2VzGAQgASgFUhBmcmVlQ2FwdHVyZVBhZ2VzEi4KE3RvdGFsX2NhcHR1cmVf'
    'cGFnZXMYBSABKAVSEXRvdGFsQ2FwdHVyZVBhZ2Vz');

@$core.Deprecated('Use deviceRecordingStatusDescriptor instead')
const DeviceRecordingStatus$json = {
  '1': 'DeviceRecordingStatus',
  '2': [
    {
      '1': 'recording_state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pendant.RecordingState',
      '10': 'recordingState'
    },
    {'1': 'recording_source', '3': 2, '4': 1, '5': 5, '10': 'recordingSource'},
    {'1': 'vad_level', '3': 3, '4': 1, '5': 5, '10': 'vadLevel'},
  ],
};

/// Descriptor for `DeviceRecordingStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceRecordingStatusDescriptor = $convert.base64Decode(
    'ChVEZXZpY2VSZWNvcmRpbmdTdGF0dXMSQAoPcmVjb3JkaW5nX3N0YXRlGAEgASgOMhcucGVuZG'
    'FudC5SZWNvcmRpbmdTdGF0ZVIOcmVjb3JkaW5nU3RhdGUSKQoQcmVjb3JkaW5nX3NvdXJjZRgC'
    'IAEoBVIPcmVjb3JkaW5nU291cmNlEhsKCXZhZF9sZXZlbBgDIAEoBVIIdmFkTGV2ZWw=');

@$core.Deprecated('Use deviceStatusDescriptor instead')
const DeviceStatus$json = {
  '1': 'DeviceStatus',
  '2': [
    {
      '1': 'wifi_status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pendant.WifiStatus',
      '10': 'wifiStatus'
    },
    {
      '1': 'server_info',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetServerInfo',
      '10': 'serverInfo'
    },
    {
      '1': 'vad_threshold',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pendant.SetVADThreshold',
      '10': 'vadThreshold'
    },
    {'1': 'led_brightness', '3': 4, '4': 1, '5': 5, '10': 'ledBrightness'},
    {
      '1': 'storage_state',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pendant.StorageState',
      '10': 'storageState'
    },
    {
      '1': 'sync_mode',
      '3': 6,
      '4': 1,
      '5': 14,
      '6': '.pendant.SyncMode',
      '10': 'syncMode'
    },
    {
      '1': 'recording_status',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pendant.DeviceRecordingStatus',
      '10': 'recordingStatus'
    },
    {'1': 'has_all_fields', '3': 8, '4': 1, '5': 8, '10': 'hasAllFields'},
    {
      '1': 'battery_status',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pendant.BatteryStatus',
      '10': 'batteryStatus'
    },
  ],
};

/// Descriptor for `DeviceStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deviceStatusDescriptor = $convert.base64Decode(
    'CgxEZXZpY2VTdGF0dXMSNAoLd2lmaV9zdGF0dXMYASABKAsyEy5wZW5kYW50LldpZmlTdGF0dX'
    'NSCndpZmlTdGF0dXMSNwoLc2VydmVyX2luZm8YAiABKAsyFi5wZW5kYW50LlNldFNlcnZlcklu'
    'Zm9SCnNlcnZlckluZm8SPQoNdmFkX3RocmVzaG9sZBgDIAEoCzIYLnBlbmRhbnQuU2V0VkFEVG'
    'hyZXNob2xkUgx2YWRUaHJlc2hvbGQSJQoObGVkX2JyaWdodG5lc3MYBCABKAVSDWxlZEJyaWdo'
    'dG5lc3MSOgoNc3RvcmFnZV9zdGF0ZRgFIAEoCzIVLnBlbmRhbnQuU3RvcmFnZVN0YXRlUgxzdG'
    '9yYWdlU3RhdGUSLgoJc3luY19tb2RlGAYgASgOMhEucGVuZGFudC5TeW5jTW9kZVIIc3luY01v'
    'ZGUSSQoQcmVjb3JkaW5nX3N0YXR1cxgHIAEoCzIeLnBlbmRhbnQuRGV2aWNlUmVjb3JkaW5nU3'
    'RhdHVzUg9yZWNvcmRpbmdTdGF0dXMSJAoOaGFzX2FsbF9maWVsZHMYCCABKAhSDGhhc0FsbEZp'
    'ZWxkcxI9Cg5iYXR0ZXJ5X3N0YXR1cxgJIAEoCzIWLnBlbmRhbnQuQmF0dGVyeVN0YXR1c1INYm'
    'F0dGVyeVN0YXR1cw==');

@$core.Deprecated('Use batteryStatusDescriptor instead')
const BatteryStatus$json = {
  '1': 'BatteryStatus',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.pendant.BatteryState',
      '10': 'state'
    },
    {'1': 'voltage', '3': 2, '4': 1, '5': 5, '10': 'voltage'},
    {'1': 'current', '3': 3, '4': 1, '5': 5, '10': 'current'},
    {'1': 'temperature', '3': 4, '4': 1, '5': 5, '10': 'temperature'},
    {'1': 'soc', '3': 5, '4': 1, '5': 5, '10': 'soc'},
    {'1': 'capacity', '3': 6, '4': 1, '5': 5, '10': 'capacity'},
    {
      '1': 'over_operating_temperature',
      '3': 7,
      '4': 1,
      '5': 8,
      '10': 'overOperatingTemperature'
    },
    {
      '1': 'under_operating_temperature',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'underOperatingTemperature'
    },
    {
      '1': 'usb_state',
      '3': 9,
      '4': 1,
      '5': 14,
      '6': '.pendant.UsbState',
      '10': 'usbState'
    },
  ],
};

/// Descriptor for `BatteryStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batteryStatusDescriptor = $convert.base64Decode(
    'Cg1CYXR0ZXJ5U3RhdHVzEisKBXN0YXRlGAEgASgOMhUucGVuZGFudC5CYXR0ZXJ5U3RhdGVSBX'
    'N0YXRlEhgKB3ZvbHRhZ2UYAiABKAVSB3ZvbHRhZ2USGAoHY3VycmVudBgDIAEoBVIHY3VycmVu'
    'dBIgCgt0ZW1wZXJhdHVyZRgEIAEoBVILdGVtcGVyYXR1cmUSEAoDc29jGAUgASgFUgNzb2MSGg'
    'oIY2FwYWNpdHkYBiABKAVSCGNhcGFjaXR5EjwKGm92ZXJfb3BlcmF0aW5nX3RlbXBlcmF0dXJl'
    'GAcgASgIUhhvdmVyT3BlcmF0aW5nVGVtcGVyYXR1cmUSPgobdW5kZXJfb3BlcmF0aW5nX3RlbX'
    'BlcmF0dXJlGAggASgIUhl1bmRlck9wZXJhdGluZ1RlbXBlcmF0dXJlEi4KCXVzYl9zdGF0ZRgJ'
    'IAEoDjIRLnBlbmRhbnQuVXNiU3RhdGVSCHVzYlN0YXRl');

@$core.Deprecated('Use buttonStatusDescriptor instead')
const ButtonStatus$json = {
  '1': 'ButtonStatus',
  '2': [
    {'1': 'pressed', '3': 1, '4': 1, '5': 8, '10': 'pressed'},
  ],
};

/// Descriptor for `ButtonStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List buttonStatusDescriptor = $convert
    .base64Decode('CgxCdXR0b25TdGF0dXMSGAoHcHJlc3NlZBgBIAEoCFIHcHJlc3NlZA==');

@$core.Deprecated('Use realTimeAudioDataResponseDescriptor instead')
const RealTimeAudioDataResponse$json = {
  '1': 'RealTimeAudioDataResponse',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'seq', '3': 2, '4': 1, '5': 3, '10': 'seq'},
  ],
};

/// Descriptor for `RealTimeAudioDataResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List realTimeAudioDataResponseDescriptor =
    $convert.base64Decode(
        'ChlSZWFsVGltZUF1ZGlvRGF0YVJlc3BvbnNlEhIKBGRhdGEYASABKAxSBGRhdGESEAoDc2VxGA'
        'IgASgDUgNzZXE=');

@$core.Deprecated('Use realTimeAudioAckResponseDescriptor instead')
const RealTimeAudioAckResponse$json = {
  '1': 'RealTimeAudioAckResponse',
  '2': [
    {'1': 'seq', '3': 1, '4': 1, '5': 3, '10': 'seq'},
  ],
};

/// Descriptor for `RealTimeAudioAckResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List realTimeAudioAckResponseDescriptor =
    $convert.base64Decode(
        'ChhSZWFsVGltZUF1ZGlvQWNrUmVzcG9uc2USEAoDc2VxGAEgASgDUgNzZXE=');

@$core.Deprecated('Use responseDataDescriptor instead')
const ResponseData$json = {
  '1': 'ResponseData',
  '2': [
    {'1': 'request_id', '3': 1, '4': 1, '5': 5, '10': 'requestId'},
    {'1': 'success', '3': 2, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `ResponseData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List responseDataDescriptor = $convert.base64Decode(
    'CgxSZXNwb25zZURhdGESHQoKcmVxdWVzdF9pZBgBIAEoBVIJcmVxdWVzdElkEhgKB3N1Y2Nlc3'
    'MYAiABKAhSB3N1Y2Nlc3M=');

@$core.Deprecated('Use flashPageDescriptor instead')
const FlashPage$json = {
  '1': 'FlashPage',
  '2': [
    {
      '1': 'absolute_timestamp_ms',
      '3': 1,
      '4': 1,
      '5': 3,
      '10': 'absoluteTimestampMs'
    },
    {'1': 'boot_uptime_ms', '3': 2, '4': 1, '5': 3, '10': 'bootUptimeMs'},
    {
      '1': 'chunks',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pendant.Chunk',
      '10': 'chunks'
    },
  ],
};

/// Descriptor for `FlashPage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List flashPageDescriptor = $convert.base64Decode(
    'CglGbGFzaFBhZ2USMgoVYWJzb2x1dGVfdGltZXN0YW1wX21zGAEgASgDUhNhYnNvbHV0ZVRpbW'
    'VzdGFtcE1zEiQKDmJvb3RfdXB0aW1lX21zGAIgASgDUgxib290VXB0aW1lTXMSJgoGY2h1bmtz'
    'GAMgAygLMg4ucGVuZGFudC5DaHVua1IGY2h1bmtz');

@$core.Deprecated('Use chunkDescriptor instead')
const Chunk$json = {
  '1': 'Chunk',
  '2': [
    {'1': 'time_offset_ms', '3': 1, '4': 1, '5': 5, '10': 'timeOffsetMs'},
    {
      '1': 'audio_data',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pendant.PendantAudioData',
      '10': 'audioData'
    },
    {
      '1': 'button_status',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.pendant.ButtonStatus',
      '10': 'buttonStatus'
    },
    {
      '1': 'wifi_status',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pendant.WifiStatus',
      '10': 'wifiStatus'
    },
    {
      '1': 'ble_status',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pendant.BleStatus',
      '10': 'bleStatus'
    },
    {
      '1': 'battery_status',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.pendant.BatteryStatus',
      '10': 'batteryStatus'
    },
    {
      '1': 'usb_status',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.pendant.UsbStatus',
      '10': 'usbStatus'
    },
    {
      '1': 'imu_data',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.pendant.ImuData',
      '10': 'imuData'
    },
    {
      '1': 'recording_status',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.pendant.RecordingStatus',
      '10': 'recordingStatus'
    },
    {
      '1': 'log_output',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.pendant.LogOutput',
      '10': 'logOutput'
    },
    {
      '1': 'runtime_status',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.pendant.RuntimeStatus',
      '10': 'runtimeStatus'
    },
    {
      '1': 'storage_status',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.pendant.StorageStatus',
      '10': 'storageStatus'
    },
    {
      '1': 'cpu_status',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pendant.CpuStatus',
      '10': 'cpuStatus'
    },
  ],
};

/// Descriptor for `Chunk`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List chunkDescriptor = $convert.base64Decode(
    'CgVDaHVuaxIkCg50aW1lX29mZnNldF9tcxgBIAEoBVIMdGltZU9mZnNldE1zEjgKCmF1ZGlvX2'
    'RhdGEYAiABKAsyGS5wZW5kYW50LlBlbmRhbnRBdWRpb0RhdGFSCWF1ZGlvRGF0YRI6Cg1idXR0'
    'b25fc3RhdHVzGAMgASgLMhUucGVuZGFudC5CdXR0b25TdGF0dXNSDGJ1dHRvblN0YXR1cxI0Cg'
    't3aWZpX3N0YXR1cxgEIAEoCzITLnBlbmRhbnQuV2lmaVN0YXR1c1IKd2lmaVN0YXR1cxIxCgpi'
    'bGVfc3RhdHVzGAUgASgLMhIucGVuZGFudC5CbGVTdGF0dXNSCWJsZVN0YXR1cxI9Cg5iYXR0ZX'
    'J5X3N0YXR1cxgGIAEoCzIWLnBlbmRhbnQuQmF0dGVyeVN0YXR1c1INYmF0dGVyeVN0YXR1cxIx'
    'Cgp1c2Jfc3RhdHVzGAcgASgLMhIucGVuZGFudC5Vc2JTdGF0dXNSCXVzYlN0YXR1cxIrCghpbX'
    'VfZGF0YRgIIAEoCzIQLnBlbmRhbnQuSW11RGF0YVIHaW11RGF0YRJDChByZWNvcmRpbmdfc3Rh'
    'dHVzGAkgASgLMhgucGVuZGFudC5SZWNvcmRpbmdTdGF0dXNSD3JlY29yZGluZ1N0YXR1cxIxCg'
    'psb2dfb3V0cHV0GAogASgLMhIucGVuZGFudC5Mb2dPdXRwdXRSCWxvZ091dHB1dBI9Cg5ydW50'
    'aW1lX3N0YXR1cxgLIAEoCzIWLnBlbmRhbnQuUnVudGltZVN0YXR1c1INcnVudGltZVN0YXR1cx'
    'I9Cg5zdG9yYWdlX3N0YXR1cxgMIAEoCzIWLnBlbmRhbnQuU3RvcmFnZVN0YXR1c1INc3RvcmFn'
    'ZVN0YXR1cxIxCgpjcHVfc3RhdHVzGA0gASgLMhIucGVuZGFudC5DcHVTdGF0dXNSCWNwdVN0YX'
    'R1cw==');

@$core.Deprecated('Use wifiStatusDescriptor instead')
const WifiStatus$json = {
  '1': 'WifiStatus',
  '2': [
    {'1': 'connected', '3': 1, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'ssid', '3': 2, '4': 1, '5': 9, '10': 'ssid'},
    {'1': 'rssi', '3': 3, '4': 1, '5': 5, '10': 'rssi'},
  ],
};

/// Descriptor for `WifiStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List wifiStatusDescriptor = $convert.base64Decode(
    'CgpXaWZpU3RhdHVzEhwKCWNvbm5lY3RlZBgBIAEoCFIJY29ubmVjdGVkEhIKBHNzaWQYAiABKA'
    'lSBHNzaWQSEgoEcnNzaRgDIAEoBVIEcnNzaQ==');

@$core.Deprecated('Use bleStatusDescriptor instead')
const BleStatus$json = {
  '1': 'BleStatus',
  '2': [
    {'1': 'connected', '3': 1, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'mtu', '3': 2, '4': 1, '5': 5, '10': 'mtu'},
  ],
};

/// Descriptor for `BleStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bleStatusDescriptor = $convert.base64Decode(
    'CglCbGVTdGF0dXMSHAoJY29ubmVjdGVkGAEgASgIUgljb25uZWN0ZWQSEAoDbXR1GAIgASgFUg'
    'NtdHU=');

@$core.Deprecated('Use usbStatusDescriptor instead')
const UsbStatus$json = {
  '1': 'UsbStatus',
  '2': [
    {'1': 'connected', '3': 1, '4': 1, '5': 8, '10': 'connected'},
  ],
};

/// Descriptor for `UsbStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List usbStatusDescriptor = $convert
    .base64Decode('CglVc2JTdGF0dXMSHAoJY29ubmVjdGVkGAEgASgIUgljb25uZWN0ZWQ=');

@$core.Deprecated('Use recordingStatusDescriptor instead')
const RecordingStatus$json = {
  '1': 'RecordingStatus',
  '2': [
    {'1': 'is_recording', '3': 1, '4': 1, '5': 8, '10': 'isRecording'},
  ],
};

/// Descriptor for `RecordingStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recordingStatusDescriptor = $convert.base64Decode(
    'Cg9SZWNvcmRpbmdTdGF0dXMSIQoMaXNfcmVjb3JkaW5nGAEgASgIUgtpc1JlY29yZGluZw==');

@$core.Deprecated('Use storageStatusDescriptor instead')
const StorageStatus$json = {
  '1': 'StorageStatus',
  '2': [
    {'1': 'used_percent', '3': 1, '4': 1, '5': 5, '10': 'usedPercent'},
    {'1': 'used_bytes', '3': 2, '4': 1, '5': 3, '10': 'usedBytes'},
    {'1': 'total_bytes', '3': 3, '4': 1, '5': 3, '10': 'totalBytes'},
  ],
};

/// Descriptor for `StorageStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storageStatusDescriptor = $convert.base64Decode(
    'Cg1TdG9yYWdlU3RhdHVzEiEKDHVzZWRfcGVyY2VudBgBIAEoBVILdXNlZFBlcmNlbnQSHQoKdX'
    'NlZF9ieXRlcxgCIAEoA1IJdXNlZEJ5dGVzEh8KC3RvdGFsX2J5dGVzGAMgASgDUgp0b3RhbEJ5'
    'dGVz');

@$core.Deprecated('Use cpuStatusDescriptor instead')
const CpuStatus$json = {
  '1': 'CpuStatus',
  '2': [
    {'1': 'usage_percent', '3': 1, '4': 1, '5': 5, '10': 'usagePercent'},
    {'1': 'temperature', '3': 2, '4': 1, '5': 5, '10': 'temperature'},
  ],
};

/// Descriptor for `CpuStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cpuStatusDescriptor = $convert.base64Decode(
    'CglDcHVTdGF0dXMSIwoNdXNhZ2VfcGVyY2VudBgBIAEoBVIMdXNhZ2VQZXJjZW50EiAKC3RlbX'
    'BlcmF0dXJlGAIgASgFUgt0ZW1wZXJhdHVyZQ==');

@$core.Deprecated('Use pendantAudioDataDescriptor instead')
const PendantAudioData$json = {
  '1': 'PendantAudioData',
  '2': [
    {'1': 'pcm_omni_mic_data', '3': 1, '4': 1, '5': 12, '10': 'pcmOmniMicData'},
    {
      '1': 'pcm_directional_mic_data',
      '3': 2,
      '4': 1,
      '5': 12,
      '10': 'pcmDirectionalMicData'
    },
    {
      '1': 'pcm_beamforming_data',
      '3': 3,
      '4': 1,
      '5': 12,
      '10': 'pcmBeamformingData'
    },
    {
      '1': 'codec_beamforming_data',
      '3': 4,
      '4': 1,
      '5': 12,
      '10': 'codecBeamformingData'
    },
    {
      '1': 'codec_manual_beamforming_data',
      '3': 5,
      '4': 1,
      '5': 12,
      '10': 'codecManualBeamformingData'
    },
    {'1': 'reserved_1', '3': 6, '4': 1, '5': 12, '10': 'reserved1'},
    {
      '1': 'pcm_manual_beamforming_data',
      '3': 7,
      '4': 1,
      '5': 12,
      '10': 'pcmManualBeamformingData'
    },
    {
      '1': 'did_start_recording',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'didStartRecording'
    },
    {
      '1': 'did_stop_recording',
      '3': 9,
      '4': 1,
      '5': 8,
      '10': 'didStopRecording'
    },
    {
      '1': 'codec_type',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.pendant.CodecType',
      '10': 'codecType'
    },
    {'1': 'num_frames', '3': 11, '4': 1, '5': 5, '10': 'numFrames'},
    {
      '1': 'degree_of_arrival',
      '3': 12,
      '4': 1,
      '5': 5,
      '10': 'degreeOfArrival'
    },
    {
      '1': 'encrypted_codec_beamforming_data',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.pendant.EncryptedBytes',
      '10': 'encryptedCodecBeamformingData'
    },
  ],
};

/// Descriptor for `PendantAudioData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pendantAudioDataDescriptor = $convert.base64Decode(
    'ChBQZW5kYW50QXVkaW9EYXRhEikKEXBjbV9vbW5pX21pY19kYXRhGAEgASgMUg5wY21PbW5pTW'
    'ljRGF0YRI3ChhwY21fZGlyZWN0aW9uYWxfbWljX2RhdGEYAiABKAxSFXBjbURpcmVjdGlvbmFs'
    'TWljRGF0YRIwChRwY21fYmVhbWZvcm1pbmdfZGF0YRgDIAEoDFIScGNtQmVhbWZvcm1pbmdEYX'
    'RhEjQKFmNvZGVjX2JlYW1mb3JtaW5nX2RhdGEYBCABKAxSFGNvZGVjQmVhbWZvcm1pbmdEYXRh'
    'EkEKHWNvZGVjX21hbnVhbF9iZWFtZm9ybWluZ19kYXRhGAUgASgMUhpjb2RlY01hbnVhbEJlYW'
    '1mb3JtaW5nRGF0YRIdCgpyZXNlcnZlZF8xGAYgASgMUglyZXNlcnZlZDESPQobcGNtX21hbnVh'
    'bF9iZWFtZm9ybWluZ19kYXRhGAcgASgMUhhwY21NYW51YWxCZWFtZm9ybWluZ0RhdGESLgoTZG'
    'lkX3N0YXJ0X3JlY29yZGluZxgIIAEoCFIRZGlkU3RhcnRSZWNvcmRpbmcSLAoSZGlkX3N0b3Bf'
    'cmVjb3JkaW5nGAkgASgIUhBkaWRTdG9wUmVjb3JkaW5nEjEKCmNvZGVjX3R5cGUYCiABKA4yEi'
    '5wZW5kYW50LkNvZGVjVHlwZVIJY29kZWNUeXBlEh0KCm51bV9mcmFtZXMYCyABKAVSCW51bUZy'
    'YW1lcxIqChFkZWdyZWVfb2ZfYXJyaXZhbBgMIAEoBVIPZGVncmVlT2ZBcnJpdmFsEmAKIGVuY3'
    'J5cHRlZF9jb2RlY19iZWFtZm9ybWluZ19kYXRhGA0gASgLMhcucGVuZGFudC5FbmNyeXB0ZWRC'
    'eXRlc1IdZW5jcnlwdGVkQ29kZWNCZWFtZm9ybWluZ0RhdGE=');

@$core.Deprecated('Use encryptedBytesDescriptor instead')
const EncryptedBytes$json = {
  '1': 'EncryptedBytes',
  '2': [
    {'1': 'ciphertext', '3': 1, '4': 1, '5': 12, '10': 'ciphertext'},
    {'1': 'nonce', '3': 2, '4': 1, '5': 12, '10': 'nonce'},
    {'1': 'tag', '3': 3, '4': 1, '5': 12, '10': 'tag'},
  ],
};

/// Descriptor for `EncryptedBytes`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List encryptedBytesDescriptor = $convert.base64Decode(
    'Cg5FbmNyeXB0ZWRCeXRlcxIeCgpjaXBoZXJ0ZXh0GAEgASgMUgpjaXBoZXJ0ZXh0EhQKBW5vbm'
    'NlGAIgASgMUgVub25jZRIQCgN0YWcYAyABKAxSA3RhZw==');

@$core.Deprecated('Use runtimeStatusDescriptor instead')
const RuntimeStatus$json = {
  '1': 'RuntimeStatus',
  '2': [
    {'1': 'cpu_usage', '3': 1, '4': 1, '5': 5, '10': 'cpuUsage'},
    {'1': 'memory_usage', '3': 2, '4': 1, '5': 5, '10': 'memoryUsage'},
  ],
};

/// Descriptor for `RuntimeStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List runtimeStatusDescriptor = $convert.base64Decode(
    'Cg1SdW50aW1lU3RhdHVzEhsKCWNwdV91c2FnZRgBIAEoBVIIY3B1VXNhZ2USIQoMbWVtb3J5X3'
    'VzYWdlGAIgASgFUgttZW1vcnlVc2FnZQ==');

@$core.Deprecated('Use logOutputDescriptor instead')
const LogOutput$json = {
  '1': 'LogOutput',
  '2': [
    {'1': 'message', '3': 1, '4': 1, '5': 9, '10': 'message'},
    {'1': 'level', '3': 2, '4': 1, '5': 5, '10': 'level'},
  ],
};

/// Descriptor for `LogOutput`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logOutputDescriptor = $convert.base64Decode(
    'CglMb2dPdXRwdXQSGAoHbWVzc2FnZRgBIAEoCVIHbWVzc2FnZRIUCgVsZXZlbBgCIAEoBVIFbG'
    'V2ZWw=');

@$core.Deprecated('Use imuDataDescriptor instead')
const ImuData$json = {
  '1': 'ImuData',
  '2': [
    {
      '1': 'readings',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pendant.ImuReading',
      '10': 'readings'
    },
  ],
};

/// Descriptor for `ImuData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imuDataDescriptor = $convert.base64Decode(
    'CgdJbXVEYXRhEi8KCHJlYWRpbmdzGAEgAygLMhMucGVuZGFudC5JbXVSZWFkaW5nUghyZWFkaW'
    '5ncw==');

@$core.Deprecated('Use imuReadingDescriptor instead')
const ImuReading$json = {
  '1': 'ImuReading',
  '2': [
    {'1': 'accel_x', '3': 1, '4': 1, '5': 2, '10': 'accelX'},
    {'1': 'accel_y', '3': 2, '4': 1, '5': 2, '10': 'accelY'},
    {'1': 'accel_z', '3': 3, '4': 1, '5': 2, '10': 'accelZ'},
    {'1': 'gyro_x', '3': 4, '4': 1, '5': 2, '10': 'gyroX'},
    {'1': 'gyro_y', '3': 5, '4': 1, '5': 2, '10': 'gyroY'},
    {'1': 'gyro_z', '3': 6, '4': 1, '5': 2, '10': 'gyroZ'},
  ],
};

/// Descriptor for `ImuReading`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List imuReadingDescriptor = $convert.base64Decode(
    'CgpJbXVSZWFkaW5nEhcKB2FjY2VsX3gYASABKAJSBmFjY2VsWBIXCgdhY2NlbF95GAIgASgCUg'
    'ZhY2NlbFkSFwoHYWNjZWxfehgDIAEoAlIGYWNjZWxaEhUKBmd5cm9feBgEIAEoAlIFZ3lyb1gS'
    'FQoGZ3lyb195GAUgASgCUgVneXJvWRIVCgZneXJvX3oYBiABKAJSBWd5cm9a');
