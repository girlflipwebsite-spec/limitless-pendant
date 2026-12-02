// This is a generated file - do not edit.
//
// Generated from pendant.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class RecordingState extends $pb.ProtobufEnum {
  static const RecordingState RECORDING_STATE_NOT_RECORDING = RecordingState._(
      0, _omitEnumNames ? '' : 'RECORDING_STATE_NOT_RECORDING');
  static const RecordingState RECORDING_STATE_RECORDING =
      RecordingState._(1, _omitEnumNames ? '' : 'RECORDING_STATE_RECORDING');
  static const RecordingState RECORDING_STATE_LISTENING =
      RecordingState._(2, _omitEnumNames ? '' : 'RECORDING_STATE_LISTENING');

  static const $core.List<RecordingState> values = <RecordingState>[
    RECORDING_STATE_NOT_RECORDING,
    RECORDING_STATE_RECORDING,
    RECORDING_STATE_LISTENING,
  ];

  static final $core.List<RecordingState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static RecordingState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const RecordingState._(super.value, super.name);
}

class SyncMode extends $pb.ProtobufEnum {
  static const SyncMode SYNC_MODE_UNSPECIFIED =
      SyncMode._(0, _omitEnumNames ? '' : 'SYNC_MODE_UNSPECIFIED');
  static const SyncMode SYNC_MODE_REALTIME =
      SyncMode._(1, _omitEnumNames ? '' : 'SYNC_MODE_REALTIME');
  static const SyncMode SYNC_MODE_BATCH =
      SyncMode._(2, _omitEnumNames ? '' : 'SYNC_MODE_BATCH');

  static const $core.List<SyncMode> values = <SyncMode>[
    SYNC_MODE_UNSPECIFIED,
    SYNC_MODE_REALTIME,
    SYNC_MODE_BATCH,
  ];

  static final $core.List<SyncMode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static SyncMode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SyncMode._(super.value, super.name);
}

class BatteryState extends $pb.ProtobufEnum {
  static const BatteryState BATTERY_STATE_UNKNOWN =
      BatteryState._(0, _omitEnumNames ? '' : 'BATTERY_STATE_UNKNOWN');
  static const BatteryState BATTERY_STATE_CHARGING =
      BatteryState._(1, _omitEnumNames ? '' : 'BATTERY_STATE_CHARGING');
  static const BatteryState BATTERY_STATE_DISCHARGING =
      BatteryState._(2, _omitEnumNames ? '' : 'BATTERY_STATE_DISCHARGING');
  static const BatteryState BATTERY_STATE_NOT_CHARGING =
      BatteryState._(3, _omitEnumNames ? '' : 'BATTERY_STATE_NOT_CHARGING');
  static const BatteryState BATTERY_STATE_FULL =
      BatteryState._(4, _omitEnumNames ? '' : 'BATTERY_STATE_FULL');

  static const $core.List<BatteryState> values = <BatteryState>[
    BATTERY_STATE_UNKNOWN,
    BATTERY_STATE_CHARGING,
    BATTERY_STATE_DISCHARGING,
    BATTERY_STATE_NOT_CHARGING,
    BATTERY_STATE_FULL,
  ];

  static final $core.List<BatteryState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 4);
  static BatteryState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const BatteryState._(super.value, super.name);
}

class UsbState extends $pb.ProtobufEnum {
  static const UsbState USB_STATE_UNKNOWN =
      UsbState._(0, _omitEnumNames ? '' : 'USB_STATE_UNKNOWN');
  static const UsbState USB_STATE_DISCONNECTED =
      UsbState._(1, _omitEnumNames ? '' : 'USB_STATE_DISCONNECTED');
  static const UsbState USB_STATE_CONNECTED =
      UsbState._(2, _omitEnumNames ? '' : 'USB_STATE_CONNECTED');

  static const $core.List<UsbState> values = <UsbState>[
    USB_STATE_UNKNOWN,
    USB_STATE_DISCONNECTED,
    USB_STATE_CONNECTED,
  ];

  static final $core.List<UsbState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static UsbState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const UsbState._(super.value, super.name);
}

class IngestType extends $pb.ProtobufEnum {
  static const IngestType INGEST_TYPE_UNSPECIFIED =
      IngestType._(0, _omitEnumNames ? '' : 'INGEST_TYPE_UNSPECIFIED');
  static const IngestType INGEST_TYPE_AUDIO =
      IngestType._(1, _omitEnumNames ? '' : 'INGEST_TYPE_AUDIO');
  static const IngestType INGEST_TYPE_LOG =
      IngestType._(2, _omitEnumNames ? '' : 'INGEST_TYPE_LOG');
  static const IngestType INGEST_TYPE_IMU =
      IngestType._(3, _omitEnumNames ? '' : 'INGEST_TYPE_IMU');

  static const $core.List<IngestType> values = <IngestType>[
    INGEST_TYPE_UNSPECIFIED,
    INGEST_TYPE_AUDIO,
    INGEST_TYPE_LOG,
    INGEST_TYPE_IMU,
  ];

  static final $core.List<IngestType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static IngestType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const IngestType._(super.value, super.name);
}

class FlashPageError extends $pb.ProtobufEnum {
  static const FlashPageError FLASH_PAGE_ERROR_NONE =
      FlashPageError._(0, _omitEnumNames ? '' : 'FLASH_PAGE_ERROR_NONE');
  static const FlashPageError FLASH_PAGE_ERROR_READ_FAILED =
      FlashPageError._(1, _omitEnumNames ? '' : 'FLASH_PAGE_ERROR_READ_FAILED');
  static const FlashPageError FLASH_PAGE_ERROR_CORRUPT =
      FlashPageError._(2, _omitEnumNames ? '' : 'FLASH_PAGE_ERROR_CORRUPT');

  static const $core.List<FlashPageError> values = <FlashPageError>[
    FLASH_PAGE_ERROR_NONE,
    FLASH_PAGE_ERROR_READ_FAILED,
    FLASH_PAGE_ERROR_CORRUPT,
  ];

  static final $core.List<FlashPageError?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static FlashPageError? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const FlashPageError._(super.value, super.name);
}

class CodecType extends $pb.ProtobufEnum {
  static const CodecType CODEC_TYPE_UNSPECIFIED =
      CodecType._(0, _omitEnumNames ? '' : 'CODEC_TYPE_UNSPECIFIED');
  static const CodecType CODEC_TYPE_OPUS =
      CodecType._(1, _omitEnumNames ? '' : 'CODEC_TYPE_OPUS');
  static const CodecType CODEC_TYPE_PCM =
      CodecType._(2, _omitEnumNames ? '' : 'CODEC_TYPE_PCM');

  static const $core.List<CodecType> values = <CodecType>[
    CODEC_TYPE_UNSPECIFIED,
    CODEC_TYPE_OPUS,
    CODEC_TYPE_PCM,
  ];

  static final $core.List<CodecType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static CodecType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const CodecType._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
