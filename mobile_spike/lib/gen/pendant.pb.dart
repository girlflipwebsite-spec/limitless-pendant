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

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'pendant.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'pendant.pbenum.dart';

class BLEMessageFromNativeToPendant extends $pb.GeneratedMessage {
  factory BLEMessageFromNativeToPendant({
    $core.int? index,
    $core.int? bleFragmentSeq,
    $core.int? numFragments,
    $core.List<$core.int>? payload,
  }) {
    final result = BLEMessageFromNativeToPendant._();
    if (index != null) result.index = index;
    if (bleFragmentSeq != null) result.bleFragmentSeq = bleFragmentSeq;
    if (numFragments != null) result.numFragments = numFragments;
    if (payload != null) result.payload = payload;
    return result;
  }

  BLEMessageFromNativeToPendant._();

  factory BLEMessageFromNativeToPendant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BLEMessageFromNativeToPendant()..mergeFromBuffer(data, registry);
  factory BLEMessageFromNativeToPendant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BLEMessageFromNativeToPendant()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BLEMessageFromNativeToPendant',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: BLEMessageFromNativeToPendant.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'index')
    ..aI(2, _omitFieldNames ? '' : 'bleFragmentSeq')
    ..aI(3, _omitFieldNames ? '' : 'numFragments')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'payload', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BLEMessageFromNativeToPendant clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BLEMessageFromNativeToPendant copyWith(
          void Function(BLEMessageFromNativeToPendant) updates) =>
      super.copyWith(
              (message) => updates(message as BLEMessageFromNativeToPendant))
          as BLEMessageFromNativeToPendant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BLEMessageFromNativeToPendant() / BLEMessageFromNativeToPendant.new instead')
  static BLEMessageFromNativeToPendant create() =>
      BLEMessageFromNativeToPendant._();
  static $pb.GeneratedMessage $_createMessage() =>
      BLEMessageFromNativeToPendant._();
  @$core.override
  BLEMessageFromNativeToPendant createEmptyInstance() =>
      BLEMessageFromNativeToPendant._();
  @$core.pragma('dart2js:noInline')
  static BLEMessageFromNativeToPendant getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BLEMessageFromNativeToPendant>(
          BLEMessageFromNativeToPendant.$_createMessage);
  static BLEMessageFromNativeToPendant? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get index => $_getIZ(0);
  @$pb.TagNumber(1)
  set index($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get bleFragmentSeq => $_getIZ(1);
  @$pb.TagNumber(2)
  set bleFragmentSeq($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBleFragmentSeq() => $_has(1);
  @$pb.TagNumber(2)
  void clearBleFragmentSeq() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get numFragments => $_getIZ(2);
  @$pb.TagNumber(3)
  set numFragments($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNumFragments() => $_has(2);
  @$pb.TagNumber(3)
  void clearNumFragments() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get payload => $_getN(3);
  @$pb.TagNumber(4)
  set payload($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayload() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayload() => $_clearField(4);
}

class BLEMessageFromPendantToNative extends $pb.GeneratedMessage {
  factory BLEMessageFromPendantToNative({
    $core.int? index,
    $core.int? bleFragmentSeq,
    $core.int? numFragments,
    $core.List<$core.int>? payload,
  }) {
    final result = BLEMessageFromPendantToNative._();
    if (index != null) result.index = index;
    if (bleFragmentSeq != null) result.bleFragmentSeq = bleFragmentSeq;
    if (numFragments != null) result.numFragments = numFragments;
    if (payload != null) result.payload = payload;
    return result;
  }

  BLEMessageFromPendantToNative._();

  factory BLEMessageFromPendantToNative.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BLEMessageFromPendantToNative()..mergeFromBuffer(data, registry);
  factory BLEMessageFromPendantToNative.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BLEMessageFromPendantToNative()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BLEMessageFromPendantToNative',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: BLEMessageFromPendantToNative.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'index')
    ..aI(2, _omitFieldNames ? '' : 'bleFragmentSeq')
    ..aI(3, _omitFieldNames ? '' : 'numFragments')
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'payload', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BLEMessageFromPendantToNative clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BLEMessageFromPendantToNative copyWith(
          void Function(BLEMessageFromPendantToNative) updates) =>
      super.copyWith(
              (message) => updates(message as BLEMessageFromPendantToNative))
          as BLEMessageFromPendantToNative;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use BLEMessageFromPendantToNative() / BLEMessageFromPendantToNative.new instead')
  static BLEMessageFromPendantToNative create() =>
      BLEMessageFromPendantToNative._();
  static $pb.GeneratedMessage $_createMessage() =>
      BLEMessageFromPendantToNative._();
  @$core.override
  BLEMessageFromPendantToNative createEmptyInstance() =>
      BLEMessageFromPendantToNative._();
  @$core.pragma('dart2js:noInline')
  static BLEMessageFromPendantToNative getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BLEMessageFromPendantToNative>(
          BLEMessageFromPendantToNative.$_createMessage);
  static BLEMessageFromPendantToNative? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get index => $_getIZ(0);
  @$pb.TagNumber(1)
  set index($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get bleFragmentSeq => $_getIZ(1);
  @$pb.TagNumber(2)
  set bleFragmentSeq($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBleFragmentSeq() => $_has(1);
  @$pb.TagNumber(2)
  void clearBleFragmentSeq() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get numFragments => $_getIZ(2);
  @$pb.TagNumber(3)
  set numFragments($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNumFragments() => $_has(2);
  @$pb.TagNumber(3)
  void clearNumFragments() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get payload => $_getN(3);
  @$pb.TagNumber(4)
  set payload($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayload() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayload() => $_clearField(4);
}

enum ServerCommandMsg_Content {
  setManufacturingMode,
  setMacAddress,
  setLed,
  addWifiCredentials,
  setBlePair,
  setCurrentTime,
  deleteFlashPage,
  downloadFlashPages,
  setIngestToken,
  factoryResetPendant,
  resetDevice,
  authenticateSuccessAck,
  setDeviceName,
  getDeviceInfo,
  unpairBluetooth,
  setDebugFeatures,
  startRecording,
  stopRecording,
  connectToWifi,
  connectToBackend,
  getDeviceStatus,
  setServerInfo,
  disconnectWifi,
  setVadThreshold,
  clearPendantStorage,
  setLedBrightness,
  setDeviceOnShippingMode,
  setAudioEncryptionServerPublicKey,
  prepareForFirmwareUpdate,
  syncFirmwareUpdateState,
  pushOpusFrames,
  realTimeAudioAck,
  realTimeAudioData,
  notSet
}

class ServerCommandMsg extends $pb.GeneratedMessage {
  factory ServerCommandMsg({
    SetManufacturingMode? setManufacturingMode,
    SetMacAddress? setMacAddress,
    SetLed? setLed,
    AddWifiCredentials? addWifiCredentials,
    SetBLEPair? setBlePair,
    SetCurrentTime? setCurrentTime,
    DeleteFlashPage? deleteFlashPage,
    DownloadFlashPages? downloadFlashPages,
    SetIngestToken? setIngestToken,
    FactoryResetPendant? factoryResetPendant,
    ResetDevice? resetDevice,
    AuthenticateSuccessAckMessage? authenticateSuccessAck,
    SetDeviceName? setDeviceName,
    GetDeviceInfo? getDeviceInfo,
    UnpairBluetooth? unpairBluetooth,
    SetDebugFeatures? setDebugFeatures,
    StartRecording? startRecording,
    StopRecording? stopRecording,
    ConnectToWifi? connectToWifi,
    ConnectToBackend? connectToBackend,
    GetDeviceStatus? getDeviceStatus,
    SetServerInfo? setServerInfo,
    DisconnectWifi? disconnectWifi,
    SetVADThreshold? setVadThreshold,
    ClearPendantStorage? clearPendantStorage,
    SetLEDBrightness? setLedBrightness,
    SetDeviceOnShippingMode? setDeviceOnShippingMode,
    SetServerPublicKey? setAudioEncryptionServerPublicKey,
    PrepareForFirmwareUpdate? prepareForFirmwareUpdate,
    RequestData? requestData,
    SyncFirmwareUpdateState? syncFirmwareUpdateState,
    PushOpusFrames? pushOpusFrames,
    RealTimeAudioAck? realTimeAudioAck,
    RealTimeAudioData? realTimeAudioData,
  }) {
    final result = ServerCommandMsg._();
    if (setManufacturingMode != null)
      result.setManufacturingMode = setManufacturingMode;
    if (setMacAddress != null) result.setMacAddress = setMacAddress;
    if (setLed != null) result.setLed = setLed;
    if (addWifiCredentials != null)
      result.addWifiCredentials = addWifiCredentials;
    if (setBlePair != null) result.setBlePair = setBlePair;
    if (setCurrentTime != null) result.setCurrentTime = setCurrentTime;
    if (deleteFlashPage != null) result.deleteFlashPage = deleteFlashPage;
    if (downloadFlashPages != null)
      result.downloadFlashPages = downloadFlashPages;
    if (setIngestToken != null) result.setIngestToken = setIngestToken;
    if (factoryResetPendant != null)
      result.factoryResetPendant = factoryResetPendant;
    if (resetDevice != null) result.resetDevice = resetDevice;
    if (authenticateSuccessAck != null)
      result.authenticateSuccessAck = authenticateSuccessAck;
    if (setDeviceName != null) result.setDeviceName = setDeviceName;
    if (getDeviceInfo != null) result.getDeviceInfo = getDeviceInfo;
    if (unpairBluetooth != null) result.unpairBluetooth = unpairBluetooth;
    if (setDebugFeatures != null) result.setDebugFeatures = setDebugFeatures;
    if (startRecording != null) result.startRecording = startRecording;
    if (stopRecording != null) result.stopRecording = stopRecording;
    if (connectToWifi != null) result.connectToWifi = connectToWifi;
    if (connectToBackend != null) result.connectToBackend = connectToBackend;
    if (getDeviceStatus != null) result.getDeviceStatus = getDeviceStatus;
    if (setServerInfo != null) result.setServerInfo = setServerInfo;
    if (disconnectWifi != null) result.disconnectWifi = disconnectWifi;
    if (setVadThreshold != null) result.setVadThreshold = setVadThreshold;
    if (clearPendantStorage != null)
      result.clearPendantStorage = clearPendantStorage;
    if (setLedBrightness != null) result.setLedBrightness = setLedBrightness;
    if (setDeviceOnShippingMode != null)
      result.setDeviceOnShippingMode = setDeviceOnShippingMode;
    if (setAudioEncryptionServerPublicKey != null)
      result.setAudioEncryptionServerPublicKey =
          setAudioEncryptionServerPublicKey;
    if (prepareForFirmwareUpdate != null)
      result.prepareForFirmwareUpdate = prepareForFirmwareUpdate;
    if (requestData != null) result.requestData = requestData;
    if (syncFirmwareUpdateState != null)
      result.syncFirmwareUpdateState = syncFirmwareUpdateState;
    if (pushOpusFrames != null) result.pushOpusFrames = pushOpusFrames;
    if (realTimeAudioAck != null) result.realTimeAudioAck = realTimeAudioAck;
    if (realTimeAudioData != null) result.realTimeAudioData = realTimeAudioData;
    return result;
  }

  ServerCommandMsg._();

  factory ServerCommandMsg.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCommandMsg()..mergeFromBuffer(data, registry);
  factory ServerCommandMsg.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerCommandMsg()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ServerCommandMsg_Content>
      _ServerCommandMsg_ContentByTag = {
    1: ServerCommandMsg_Content.setManufacturingMode,
    2: ServerCommandMsg_Content.setMacAddress,
    3: ServerCommandMsg_Content.setLed,
    4: ServerCommandMsg_Content.addWifiCredentials,
    5: ServerCommandMsg_Content.setBlePair,
    6: ServerCommandMsg_Content.setCurrentTime,
    7: ServerCommandMsg_Content.deleteFlashPage,
    8: ServerCommandMsg_Content.downloadFlashPages,
    9: ServerCommandMsg_Content.setIngestToken,
    10: ServerCommandMsg_Content.factoryResetPendant,
    11: ServerCommandMsg_Content.resetDevice,
    12: ServerCommandMsg_Content.authenticateSuccessAck,
    13: ServerCommandMsg_Content.setDeviceName,
    14: ServerCommandMsg_Content.getDeviceInfo,
    15: ServerCommandMsg_Content.unpairBluetooth,
    16: ServerCommandMsg_Content.setDebugFeatures,
    17: ServerCommandMsg_Content.startRecording,
    18: ServerCommandMsg_Content.stopRecording,
    19: ServerCommandMsg_Content.connectToWifi,
    20: ServerCommandMsg_Content.connectToBackend,
    21: ServerCommandMsg_Content.getDeviceStatus,
    22: ServerCommandMsg_Content.setServerInfo,
    23: ServerCommandMsg_Content.disconnectWifi,
    24: ServerCommandMsg_Content.setVadThreshold,
    25: ServerCommandMsg_Content.clearPendantStorage,
    26: ServerCommandMsg_Content.setLedBrightness,
    27: ServerCommandMsg_Content.setDeviceOnShippingMode,
    28: ServerCommandMsg_Content.setAudioEncryptionServerPublicKey,
    29: ServerCommandMsg_Content.prepareForFirmwareUpdate,
    31: ServerCommandMsg_Content.syncFirmwareUpdateState,
    32: ServerCommandMsg_Content.pushOpusFrames,
    33: ServerCommandMsg_Content.realTimeAudioAck,
    34: ServerCommandMsg_Content.realTimeAudioData,
    0: ServerCommandMsg_Content.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerCommandMsg',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ServerCommandMsg.$_createMessage)
    ..oo(0, [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      17,
      18,
      19,
      20,
      21,
      22,
      23,
      24,
      25,
      26,
      27,
      28,
      29,
      31,
      32,
      33,
      34
    ])
    ..aOM<SetManufacturingMode>(
        1, _omitFieldNames ? '' : 'setManufacturingMode',
        subBuilder: SetManufacturingMode.$_createMessage)
    ..aOM<SetMacAddress>(2, _omitFieldNames ? '' : 'setMacAddress',
        subBuilder: SetMacAddress.$_createMessage)
    ..aOM<SetLed>(3, _omitFieldNames ? '' : 'setLed',
        subBuilder: SetLed.$_createMessage)
    ..aOM<AddWifiCredentials>(4, _omitFieldNames ? '' : 'addWifiCredentials',
        subBuilder: AddWifiCredentials.$_createMessage)
    ..aOM<SetBLEPair>(5, _omitFieldNames ? '' : 'setBlePair',
        subBuilder: SetBLEPair.$_createMessage)
    ..aOM<SetCurrentTime>(6, _omitFieldNames ? '' : 'setCurrentTime',
        subBuilder: SetCurrentTime.$_createMessage)
    ..aOM<DeleteFlashPage>(7, _omitFieldNames ? '' : 'deleteFlashPage',
        subBuilder: DeleteFlashPage.$_createMessage)
    ..aOM<DownloadFlashPages>(8, _omitFieldNames ? '' : 'downloadFlashPages',
        subBuilder: DownloadFlashPages.$_createMessage)
    ..aOM<SetIngestToken>(9, _omitFieldNames ? '' : 'setIngestToken',
        subBuilder: SetIngestToken.$_createMessage)
    ..aOM<FactoryResetPendant>(10, _omitFieldNames ? '' : 'factoryResetPendant',
        subBuilder: FactoryResetPendant.$_createMessage)
    ..aOM<ResetDevice>(11, _omitFieldNames ? '' : 'resetDevice',
        subBuilder: ResetDevice.$_createMessage)
    ..aOM<AuthenticateSuccessAckMessage>(
        12, _omitFieldNames ? '' : 'authenticateSuccessAck',
        subBuilder: AuthenticateSuccessAckMessage.$_createMessage)
    ..aOM<SetDeviceName>(13, _omitFieldNames ? '' : 'setDeviceName',
        subBuilder: SetDeviceName.$_createMessage)
    ..aOM<GetDeviceInfo>(14, _omitFieldNames ? '' : 'getDeviceInfo',
        subBuilder: GetDeviceInfo.$_createMessage)
    ..aOM<UnpairBluetooth>(15, _omitFieldNames ? '' : 'unpairBluetooth',
        subBuilder: UnpairBluetooth.$_createMessage)
    ..aOM<SetDebugFeatures>(16, _omitFieldNames ? '' : 'setDebugFeatures',
        subBuilder: SetDebugFeatures.$_createMessage)
    ..aOM<StartRecording>(17, _omitFieldNames ? '' : 'startRecording',
        subBuilder: StartRecording.$_createMessage)
    ..aOM<StopRecording>(18, _omitFieldNames ? '' : 'stopRecording',
        subBuilder: StopRecording.$_createMessage)
    ..aOM<ConnectToWifi>(19, _omitFieldNames ? '' : 'connectToWifi',
        subBuilder: ConnectToWifi.$_createMessage)
    ..aOM<ConnectToBackend>(20, _omitFieldNames ? '' : 'connectToBackend',
        subBuilder: ConnectToBackend.$_createMessage)
    ..aOM<GetDeviceStatus>(21, _omitFieldNames ? '' : 'getDeviceStatus',
        subBuilder: GetDeviceStatus.$_createMessage)
    ..aOM<SetServerInfo>(22, _omitFieldNames ? '' : 'setServerInfo',
        subBuilder: SetServerInfo.$_createMessage)
    ..aOM<DisconnectWifi>(23, _omitFieldNames ? '' : 'disconnectWifi',
        subBuilder: DisconnectWifi.$_createMessage)
    ..aOM<SetVADThreshold>(24, _omitFieldNames ? '' : 'setVadThreshold',
        subBuilder: SetVADThreshold.$_createMessage)
    ..aOM<ClearPendantStorage>(25, _omitFieldNames ? '' : 'clearPendantStorage',
        subBuilder: ClearPendantStorage.$_createMessage)
    ..aOM<SetLEDBrightness>(26, _omitFieldNames ? '' : 'setLedBrightness',
        subBuilder: SetLEDBrightness.$_createMessage)
    ..aOM<SetDeviceOnShippingMode>(
        27, _omitFieldNames ? '' : 'setDeviceOnShippingMode',
        subBuilder: SetDeviceOnShippingMode.$_createMessage)
    ..aOM<SetServerPublicKey>(
        28, _omitFieldNames ? '' : 'setAudioEncryptionServerPublicKey',
        subBuilder: SetServerPublicKey.$_createMessage)
    ..aOM<PrepareForFirmwareUpdate>(
        29, _omitFieldNames ? '' : 'prepareForFirmwareUpdate',
        subBuilder: PrepareForFirmwareUpdate.$_createMessage)
    ..aOM<RequestData>(30, _omitFieldNames ? '' : 'requestData',
        subBuilder: RequestData.$_createMessage)
    ..aOM<SyncFirmwareUpdateState>(
        31, _omitFieldNames ? '' : 'syncFirmwareUpdateState',
        subBuilder: SyncFirmwareUpdateState.$_createMessage)
    ..aOM<PushOpusFrames>(32, _omitFieldNames ? '' : 'pushOpusFrames',
        subBuilder: PushOpusFrames.$_createMessage)
    ..aOM<RealTimeAudioAck>(33, _omitFieldNames ? '' : 'realTimeAudioAck',
        subBuilder: RealTimeAudioAck.$_createMessage)
    ..aOM<RealTimeAudioData>(34, _omitFieldNames ? '' : 'realTimeAudioData',
        subBuilder: RealTimeAudioData.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCommandMsg clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerCommandMsg copyWith(void Function(ServerCommandMsg) updates) =>
      super.copyWith((message) => updates(message as ServerCommandMsg))
          as ServerCommandMsg;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServerCommandMsg() / ServerCommandMsg.new instead')
  static ServerCommandMsg create() => ServerCommandMsg._();
  static $pb.GeneratedMessage $_createMessage() => ServerCommandMsg._();
  @$core.override
  ServerCommandMsg createEmptyInstance() => ServerCommandMsg._();
  @$core.pragma('dart2js:noInline')
  static ServerCommandMsg getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServerCommandMsg>(
          ServerCommandMsg.$_createMessage);
  static ServerCommandMsg? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  @$pb.TagNumber(15)
  @$pb.TagNumber(16)
  @$pb.TagNumber(17)
  @$pb.TagNumber(18)
  @$pb.TagNumber(19)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  @$pb.TagNumber(22)
  @$pb.TagNumber(23)
  @$pb.TagNumber(24)
  @$pb.TagNumber(25)
  @$pb.TagNumber(26)
  @$pb.TagNumber(27)
  @$pb.TagNumber(28)
  @$pb.TagNumber(29)
  @$pb.TagNumber(31)
  @$pb.TagNumber(32)
  @$pb.TagNumber(33)
  @$pb.TagNumber(34)
  ServerCommandMsg_Content whichContent() =>
      _ServerCommandMsg_ContentByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  @$pb.TagNumber(14)
  @$pb.TagNumber(15)
  @$pb.TagNumber(16)
  @$pb.TagNumber(17)
  @$pb.TagNumber(18)
  @$pb.TagNumber(19)
  @$pb.TagNumber(20)
  @$pb.TagNumber(21)
  @$pb.TagNumber(22)
  @$pb.TagNumber(23)
  @$pb.TagNumber(24)
  @$pb.TagNumber(25)
  @$pb.TagNumber(26)
  @$pb.TagNumber(27)
  @$pb.TagNumber(28)
  @$pb.TagNumber(29)
  @$pb.TagNumber(31)
  @$pb.TagNumber(32)
  @$pb.TagNumber(33)
  @$pb.TagNumber(34)
  void clearContent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SetManufacturingMode get setManufacturingMode => $_getN(0);
  @$pb.TagNumber(1)
  set setManufacturingMode(SetManufacturingMode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSetManufacturingMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearSetManufacturingMode() => $_clearField(1);
  @$pb.TagNumber(1)
  SetManufacturingMode ensureSetManufacturingMode() => $_ensure(0);

  @$pb.TagNumber(2)
  SetMacAddress get setMacAddress => $_getN(1);
  @$pb.TagNumber(2)
  set setMacAddress(SetMacAddress value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSetMacAddress() => $_has(1);
  @$pb.TagNumber(2)
  void clearSetMacAddress() => $_clearField(2);
  @$pb.TagNumber(2)
  SetMacAddress ensureSetMacAddress() => $_ensure(1);

  @$pb.TagNumber(3)
  SetLed get setLed => $_getN(2);
  @$pb.TagNumber(3)
  set setLed(SetLed value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSetLed() => $_has(2);
  @$pb.TagNumber(3)
  void clearSetLed() => $_clearField(3);
  @$pb.TagNumber(3)
  SetLed ensureSetLed() => $_ensure(2);

  @$pb.TagNumber(4)
  AddWifiCredentials get addWifiCredentials => $_getN(3);
  @$pb.TagNumber(4)
  set addWifiCredentials(AddWifiCredentials value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAddWifiCredentials() => $_has(3);
  @$pb.TagNumber(4)
  void clearAddWifiCredentials() => $_clearField(4);
  @$pb.TagNumber(4)
  AddWifiCredentials ensureAddWifiCredentials() => $_ensure(3);

  @$pb.TagNumber(5)
  SetBLEPair get setBlePair => $_getN(4);
  @$pb.TagNumber(5)
  set setBlePair(SetBLEPair value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasSetBlePair() => $_has(4);
  @$pb.TagNumber(5)
  void clearSetBlePair() => $_clearField(5);
  @$pb.TagNumber(5)
  SetBLEPair ensureSetBlePair() => $_ensure(4);

  @$pb.TagNumber(6)
  SetCurrentTime get setCurrentTime => $_getN(5);
  @$pb.TagNumber(6)
  set setCurrentTime(SetCurrentTime value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasSetCurrentTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearSetCurrentTime() => $_clearField(6);
  @$pb.TagNumber(6)
  SetCurrentTime ensureSetCurrentTime() => $_ensure(5);

  @$pb.TagNumber(7)
  DeleteFlashPage get deleteFlashPage => $_getN(6);
  @$pb.TagNumber(7)
  set deleteFlashPage(DeleteFlashPage value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasDeleteFlashPage() => $_has(6);
  @$pb.TagNumber(7)
  void clearDeleteFlashPage() => $_clearField(7);
  @$pb.TagNumber(7)
  DeleteFlashPage ensureDeleteFlashPage() => $_ensure(6);

  @$pb.TagNumber(8)
  DownloadFlashPages get downloadFlashPages => $_getN(7);
  @$pb.TagNumber(8)
  set downloadFlashPages(DownloadFlashPages value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasDownloadFlashPages() => $_has(7);
  @$pb.TagNumber(8)
  void clearDownloadFlashPages() => $_clearField(8);
  @$pb.TagNumber(8)
  DownloadFlashPages ensureDownloadFlashPages() => $_ensure(7);

  @$pb.TagNumber(9)
  SetIngestToken get setIngestToken => $_getN(8);
  @$pb.TagNumber(9)
  set setIngestToken(SetIngestToken value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasSetIngestToken() => $_has(8);
  @$pb.TagNumber(9)
  void clearSetIngestToken() => $_clearField(9);
  @$pb.TagNumber(9)
  SetIngestToken ensureSetIngestToken() => $_ensure(8);

  @$pb.TagNumber(10)
  FactoryResetPendant get factoryResetPendant => $_getN(9);
  @$pb.TagNumber(10)
  set factoryResetPendant(FactoryResetPendant value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasFactoryResetPendant() => $_has(9);
  @$pb.TagNumber(10)
  void clearFactoryResetPendant() => $_clearField(10);
  @$pb.TagNumber(10)
  FactoryResetPendant ensureFactoryResetPendant() => $_ensure(9);

  @$pb.TagNumber(11)
  ResetDevice get resetDevice => $_getN(10);
  @$pb.TagNumber(11)
  set resetDevice(ResetDevice value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasResetDevice() => $_has(10);
  @$pb.TagNumber(11)
  void clearResetDevice() => $_clearField(11);
  @$pb.TagNumber(11)
  ResetDevice ensureResetDevice() => $_ensure(10);

  @$pb.TagNumber(12)
  AuthenticateSuccessAckMessage get authenticateSuccessAck => $_getN(11);
  @$pb.TagNumber(12)
  set authenticateSuccessAck(AuthenticateSuccessAckMessage value) =>
      $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasAuthenticateSuccessAck() => $_has(11);
  @$pb.TagNumber(12)
  void clearAuthenticateSuccessAck() => $_clearField(12);
  @$pb.TagNumber(12)
  AuthenticateSuccessAckMessage ensureAuthenticateSuccessAck() => $_ensure(11);

  @$pb.TagNumber(13)
  SetDeviceName get setDeviceName => $_getN(12);
  @$pb.TagNumber(13)
  set setDeviceName(SetDeviceName value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasSetDeviceName() => $_has(12);
  @$pb.TagNumber(13)
  void clearSetDeviceName() => $_clearField(13);
  @$pb.TagNumber(13)
  SetDeviceName ensureSetDeviceName() => $_ensure(12);

  @$pb.TagNumber(14)
  GetDeviceInfo get getDeviceInfo => $_getN(13);
  @$pb.TagNumber(14)
  set getDeviceInfo(GetDeviceInfo value) => $_setField(14, value);
  @$pb.TagNumber(14)
  $core.bool hasGetDeviceInfo() => $_has(13);
  @$pb.TagNumber(14)
  void clearGetDeviceInfo() => $_clearField(14);
  @$pb.TagNumber(14)
  GetDeviceInfo ensureGetDeviceInfo() => $_ensure(13);

  @$pb.TagNumber(15)
  UnpairBluetooth get unpairBluetooth => $_getN(14);
  @$pb.TagNumber(15)
  set unpairBluetooth(UnpairBluetooth value) => $_setField(15, value);
  @$pb.TagNumber(15)
  $core.bool hasUnpairBluetooth() => $_has(14);
  @$pb.TagNumber(15)
  void clearUnpairBluetooth() => $_clearField(15);
  @$pb.TagNumber(15)
  UnpairBluetooth ensureUnpairBluetooth() => $_ensure(14);

  @$pb.TagNumber(16)
  SetDebugFeatures get setDebugFeatures => $_getN(15);
  @$pb.TagNumber(16)
  set setDebugFeatures(SetDebugFeatures value) => $_setField(16, value);
  @$pb.TagNumber(16)
  $core.bool hasSetDebugFeatures() => $_has(15);
  @$pb.TagNumber(16)
  void clearSetDebugFeatures() => $_clearField(16);
  @$pb.TagNumber(16)
  SetDebugFeatures ensureSetDebugFeatures() => $_ensure(15);

  @$pb.TagNumber(17)
  StartRecording get startRecording => $_getN(16);
  @$pb.TagNumber(17)
  set startRecording(StartRecording value) => $_setField(17, value);
  @$pb.TagNumber(17)
  $core.bool hasStartRecording() => $_has(16);
  @$pb.TagNumber(17)
  void clearStartRecording() => $_clearField(17);
  @$pb.TagNumber(17)
  StartRecording ensureStartRecording() => $_ensure(16);

  @$pb.TagNumber(18)
  StopRecording get stopRecording => $_getN(17);
  @$pb.TagNumber(18)
  set stopRecording(StopRecording value) => $_setField(18, value);
  @$pb.TagNumber(18)
  $core.bool hasStopRecording() => $_has(17);
  @$pb.TagNumber(18)
  void clearStopRecording() => $_clearField(18);
  @$pb.TagNumber(18)
  StopRecording ensureStopRecording() => $_ensure(17);

  @$pb.TagNumber(19)
  ConnectToWifi get connectToWifi => $_getN(18);
  @$pb.TagNumber(19)
  set connectToWifi(ConnectToWifi value) => $_setField(19, value);
  @$pb.TagNumber(19)
  $core.bool hasConnectToWifi() => $_has(18);
  @$pb.TagNumber(19)
  void clearConnectToWifi() => $_clearField(19);
  @$pb.TagNumber(19)
  ConnectToWifi ensureConnectToWifi() => $_ensure(18);

  @$pb.TagNumber(20)
  ConnectToBackend get connectToBackend => $_getN(19);
  @$pb.TagNumber(20)
  set connectToBackend(ConnectToBackend value) => $_setField(20, value);
  @$pb.TagNumber(20)
  $core.bool hasConnectToBackend() => $_has(19);
  @$pb.TagNumber(20)
  void clearConnectToBackend() => $_clearField(20);
  @$pb.TagNumber(20)
  ConnectToBackend ensureConnectToBackend() => $_ensure(19);

  @$pb.TagNumber(21)
  GetDeviceStatus get getDeviceStatus => $_getN(20);
  @$pb.TagNumber(21)
  set getDeviceStatus(GetDeviceStatus value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasGetDeviceStatus() => $_has(20);
  @$pb.TagNumber(21)
  void clearGetDeviceStatus() => $_clearField(21);
  @$pb.TagNumber(21)
  GetDeviceStatus ensureGetDeviceStatus() => $_ensure(20);

  @$pb.TagNumber(22)
  SetServerInfo get setServerInfo => $_getN(21);
  @$pb.TagNumber(22)
  set setServerInfo(SetServerInfo value) => $_setField(22, value);
  @$pb.TagNumber(22)
  $core.bool hasSetServerInfo() => $_has(21);
  @$pb.TagNumber(22)
  void clearSetServerInfo() => $_clearField(22);
  @$pb.TagNumber(22)
  SetServerInfo ensureSetServerInfo() => $_ensure(21);

  @$pb.TagNumber(23)
  DisconnectWifi get disconnectWifi => $_getN(22);
  @$pb.TagNumber(23)
  set disconnectWifi(DisconnectWifi value) => $_setField(23, value);
  @$pb.TagNumber(23)
  $core.bool hasDisconnectWifi() => $_has(22);
  @$pb.TagNumber(23)
  void clearDisconnectWifi() => $_clearField(23);
  @$pb.TagNumber(23)
  DisconnectWifi ensureDisconnectWifi() => $_ensure(22);

  @$pb.TagNumber(24)
  SetVADThreshold get setVadThreshold => $_getN(23);
  @$pb.TagNumber(24)
  set setVadThreshold(SetVADThreshold value) => $_setField(24, value);
  @$pb.TagNumber(24)
  $core.bool hasSetVadThreshold() => $_has(23);
  @$pb.TagNumber(24)
  void clearSetVadThreshold() => $_clearField(24);
  @$pb.TagNumber(24)
  SetVADThreshold ensureSetVadThreshold() => $_ensure(23);

  @$pb.TagNumber(25)
  ClearPendantStorage get clearPendantStorage => $_getN(24);
  @$pb.TagNumber(25)
  set clearPendantStorage(ClearPendantStorage value) => $_setField(25, value);
  @$pb.TagNumber(25)
  $core.bool hasClearPendantStorage() => $_has(24);
  @$pb.TagNumber(25)
  void clearClearPendantStorage() => $_clearField(25);
  @$pb.TagNumber(25)
  ClearPendantStorage ensureClearPendantStorage() => $_ensure(24);

  @$pb.TagNumber(26)
  SetLEDBrightness get setLedBrightness => $_getN(25);
  @$pb.TagNumber(26)
  set setLedBrightness(SetLEDBrightness value) => $_setField(26, value);
  @$pb.TagNumber(26)
  $core.bool hasSetLedBrightness() => $_has(25);
  @$pb.TagNumber(26)
  void clearSetLedBrightness() => $_clearField(26);
  @$pb.TagNumber(26)
  SetLEDBrightness ensureSetLedBrightness() => $_ensure(25);

  @$pb.TagNumber(27)
  SetDeviceOnShippingMode get setDeviceOnShippingMode => $_getN(26);
  @$pb.TagNumber(27)
  set setDeviceOnShippingMode(SetDeviceOnShippingMode value) =>
      $_setField(27, value);
  @$pb.TagNumber(27)
  $core.bool hasSetDeviceOnShippingMode() => $_has(26);
  @$pb.TagNumber(27)
  void clearSetDeviceOnShippingMode() => $_clearField(27);
  @$pb.TagNumber(27)
  SetDeviceOnShippingMode ensureSetDeviceOnShippingMode() => $_ensure(26);

  @$pb.TagNumber(28)
  SetServerPublicKey get setAudioEncryptionServerPublicKey => $_getN(27);
  @$pb.TagNumber(28)
  set setAudioEncryptionServerPublicKey(SetServerPublicKey value) =>
      $_setField(28, value);
  @$pb.TagNumber(28)
  $core.bool hasSetAudioEncryptionServerPublicKey() => $_has(27);
  @$pb.TagNumber(28)
  void clearSetAudioEncryptionServerPublicKey() => $_clearField(28);
  @$pb.TagNumber(28)
  SetServerPublicKey ensureSetAudioEncryptionServerPublicKey() => $_ensure(27);

  @$pb.TagNumber(29)
  PrepareForFirmwareUpdate get prepareForFirmwareUpdate => $_getN(28);
  @$pb.TagNumber(29)
  set prepareForFirmwareUpdate(PrepareForFirmwareUpdate value) =>
      $_setField(29, value);
  @$pb.TagNumber(29)
  $core.bool hasPrepareForFirmwareUpdate() => $_has(28);
  @$pb.TagNumber(29)
  void clearPrepareForFirmwareUpdate() => $_clearField(29);
  @$pb.TagNumber(29)
  PrepareForFirmwareUpdate ensurePrepareForFirmwareUpdate() => $_ensure(28);

  @$pb.TagNumber(30)
  RequestData get requestData => $_getN(29);
  @$pb.TagNumber(30)
  set requestData(RequestData value) => $_setField(30, value);
  @$pb.TagNumber(30)
  $core.bool hasRequestData() => $_has(29);
  @$pb.TagNumber(30)
  void clearRequestData() => $_clearField(30);
  @$pb.TagNumber(30)
  RequestData ensureRequestData() => $_ensure(29);

  @$pb.TagNumber(31)
  SyncFirmwareUpdateState get syncFirmwareUpdateState => $_getN(30);
  @$pb.TagNumber(31)
  set syncFirmwareUpdateState(SyncFirmwareUpdateState value) =>
      $_setField(31, value);
  @$pb.TagNumber(31)
  $core.bool hasSyncFirmwareUpdateState() => $_has(30);
  @$pb.TagNumber(31)
  void clearSyncFirmwareUpdateState() => $_clearField(31);
  @$pb.TagNumber(31)
  SyncFirmwareUpdateState ensureSyncFirmwareUpdateState() => $_ensure(30);

  @$pb.TagNumber(32)
  PushOpusFrames get pushOpusFrames => $_getN(31);
  @$pb.TagNumber(32)
  set pushOpusFrames(PushOpusFrames value) => $_setField(32, value);
  @$pb.TagNumber(32)
  $core.bool hasPushOpusFrames() => $_has(31);
  @$pb.TagNumber(32)
  void clearPushOpusFrames() => $_clearField(32);
  @$pb.TagNumber(32)
  PushOpusFrames ensurePushOpusFrames() => $_ensure(31);

  @$pb.TagNumber(33)
  RealTimeAudioAck get realTimeAudioAck => $_getN(32);
  @$pb.TagNumber(33)
  set realTimeAudioAck(RealTimeAudioAck value) => $_setField(33, value);
  @$pb.TagNumber(33)
  $core.bool hasRealTimeAudioAck() => $_has(32);
  @$pb.TagNumber(33)
  void clearRealTimeAudioAck() => $_clearField(33);
  @$pb.TagNumber(33)
  RealTimeAudioAck ensureRealTimeAudioAck() => $_ensure(32);

  @$pb.TagNumber(34)
  RealTimeAudioData get realTimeAudioData => $_getN(33);
  @$pb.TagNumber(34)
  set realTimeAudioData(RealTimeAudioData value) => $_setField(34, value);
  @$pb.TagNumber(34)
  $core.bool hasRealTimeAudioData() => $_has(33);
  @$pb.TagNumber(34)
  void clearRealTimeAudioData() => $_clearField(34);
  @$pb.TagNumber(34)
  RealTimeAudioData ensureRealTimeAudioData() => $_ensure(33);
}

class SetManufacturingMode extends $pb.GeneratedMessage {
  factory SetManufacturingMode() => SetManufacturingMode._();

  SetManufacturingMode._();

  factory SetManufacturingMode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetManufacturingMode()..mergeFromBuffer(data, registry);
  factory SetManufacturingMode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetManufacturingMode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetManufacturingMode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetManufacturingMode.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetManufacturingMode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetManufacturingMode copyWith(void Function(SetManufacturingMode) updates) =>
      super.copyWith((message) => updates(message as SetManufacturingMode))
          as SetManufacturingMode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetManufacturingMode() / SetManufacturingMode.new instead')
  static SetManufacturingMode create() => SetManufacturingMode._();
  static $pb.GeneratedMessage $_createMessage() => SetManufacturingMode._();
  @$core.override
  SetManufacturingMode createEmptyInstance() => SetManufacturingMode._();
  @$core.pragma('dart2js:noInline')
  static SetManufacturingMode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetManufacturingMode>(
          SetManufacturingMode.$_createMessage);
  static SetManufacturingMode? _defaultInstance;
}

class SetMacAddress extends $pb.GeneratedMessage {
  factory SetMacAddress({
    $core.List<$core.int>? macAddress,
  }) {
    final result = SetMacAddress._();
    if (macAddress != null) result.macAddress = macAddress;
    return result;
  }

  SetMacAddress._();

  factory SetMacAddress.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMacAddress()..mergeFromBuffer(data, registry);
  factory SetMacAddress.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetMacAddress()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetMacAddress',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetMacAddress.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'macAddress', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMacAddress clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetMacAddress copyWith(void Function(SetMacAddress) updates) =>
      super.copyWith((message) => updates(message as SetMacAddress))
          as SetMacAddress;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetMacAddress() / SetMacAddress.new instead')
  static SetMacAddress create() => SetMacAddress._();
  static $pb.GeneratedMessage $_createMessage() => SetMacAddress._();
  @$core.override
  SetMacAddress createEmptyInstance() => SetMacAddress._();
  @$core.pragma('dart2js:noInline')
  static SetMacAddress getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetMacAddress>(
          SetMacAddress.$_createMessage);
  static SetMacAddress? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get macAddress => $_getN(0);
  @$pb.TagNumber(1)
  set macAddress($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMacAddress() => $_has(0);
  @$pb.TagNumber(1)
  void clearMacAddress() => $_clearField(1);
}

class SetLed extends $pb.GeneratedMessage {
  factory SetLed({
    $core.int? state,
  }) {
    final result = SetLed._();
    if (state != null) result.state = state;
    return result;
  }

  SetLed._();

  factory SetLed.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLed()..mergeFromBuffer(data, registry);
  factory SetLed.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLed()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetLed',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetLed.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'state')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLed clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLed copyWith(void Function(SetLed) updates) =>
      super.copyWith((message) => updates(message as SetLed)) as SetLed;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetLed() / SetLed.new instead')
  static SetLed create() => SetLed._();
  static $pb.GeneratedMessage $_createMessage() => SetLed._();
  @$core.override
  SetLed createEmptyInstance() => SetLed._();
  @$core.pragma('dart2js:noInline')
  static SetLed getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetLed>(SetLed.$_createMessage);
  static SetLed? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get state => $_getIZ(0);
  @$pb.TagNumber(1)
  set state($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);
}

class AddWifiCredentials extends $pb.GeneratedMessage {
  factory AddWifiCredentials({
    $core.String? ssid,
    $core.String? password,
  }) {
    final result = AddWifiCredentials._();
    if (ssid != null) result.ssid = ssid;
    if (password != null) result.password = password;
    return result;
  }

  AddWifiCredentials._();

  factory AddWifiCredentials.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWifiCredentials()..mergeFromBuffer(data, registry);
  factory AddWifiCredentials.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AddWifiCredentials()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddWifiCredentials',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: AddWifiCredentials.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ssid')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWifiCredentials clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddWifiCredentials copyWith(void Function(AddWifiCredentials) updates) =>
      super.copyWith((message) => updates(message as AddWifiCredentials))
          as AddWifiCredentials;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AddWifiCredentials() / AddWifiCredentials.new instead')
  static AddWifiCredentials create() => AddWifiCredentials._();
  static $pb.GeneratedMessage $_createMessage() => AddWifiCredentials._();
  @$core.override
  AddWifiCredentials createEmptyInstance() => AddWifiCredentials._();
  @$core.pragma('dart2js:noInline')
  static AddWifiCredentials getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddWifiCredentials>(
          AddWifiCredentials.$_createMessage);
  static AddWifiCredentials? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ssid => $_getSZ(0);
  @$pb.TagNumber(1)
  set ssid($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSsid() => $_has(0);
  @$pb.TagNumber(1)
  void clearSsid() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);
}

class SetBLEPair extends $pb.GeneratedMessage {
  factory SetBLEPair({
    $core.bool? enable,
  }) {
    final result = SetBLEPair._();
    if (enable != null) result.enable = enable;
    return result;
  }

  SetBLEPair._();

  factory SetBLEPair.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBLEPair()..mergeFromBuffer(data, registry);
  factory SetBLEPair.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetBLEPair()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetBLEPair',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetBLEPair.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBLEPair clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetBLEPair copyWith(void Function(SetBLEPair) updates) =>
      super.copyWith((message) => updates(message as SetBLEPair)) as SetBLEPair;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetBLEPair() / SetBLEPair.new instead')
  static SetBLEPair create() => SetBLEPair._();
  static $pb.GeneratedMessage $_createMessage() => SetBLEPair._();
  @$core.override
  SetBLEPair createEmptyInstance() => SetBLEPair._();
  @$core.pragma('dart2js:noInline')
  static SetBLEPair getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetBLEPair>(SetBLEPair.$_createMessage);
  static SetBLEPair? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enable => $_getBF(0);
  @$pb.TagNumber(1)
  set enable($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnable() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnable() => $_clearField(1);
}

class SetCurrentTime extends $pb.GeneratedMessage {
  factory SetCurrentTime({
    $fixnum.Int64? timestampMs,
  }) {
    final result = SetCurrentTime._();
    if (timestampMs != null) result.timestampMs = timestampMs;
    return result;
  }

  SetCurrentTime._();

  factory SetCurrentTime.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetCurrentTime()..mergeFromBuffer(data, registry);
  factory SetCurrentTime.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetCurrentTime()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetCurrentTime',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetCurrentTime.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'timestampMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetCurrentTime clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetCurrentTime copyWith(void Function(SetCurrentTime) updates) =>
      super.copyWith((message) => updates(message as SetCurrentTime))
          as SetCurrentTime;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetCurrentTime() / SetCurrentTime.new instead')
  static SetCurrentTime create() => SetCurrentTime._();
  static $pb.GeneratedMessage $_createMessage() => SetCurrentTime._();
  @$core.override
  SetCurrentTime createEmptyInstance() => SetCurrentTime._();
  @$core.pragma('dart2js:noInline')
  static SetCurrentTime getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetCurrentTime>(
          SetCurrentTime.$_createMessage);
  static SetCurrentTime? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get timestampMs => $_getI64(0);
  @$pb.TagNumber(1)
  set timestampMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestampMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestampMs() => $_clearField(1);
}

class DeleteFlashPage extends $pb.GeneratedMessage {
  factory DeleteFlashPage({
    $core.int? pageIndex,
  }) {
    final result = DeleteFlashPage._();
    if (pageIndex != null) result.pageIndex = pageIndex;
    return result;
  }

  DeleteFlashPage._();

  factory DeleteFlashPage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFlashPage()..mergeFromBuffer(data, registry);
  factory DeleteFlashPage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeleteFlashPage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteFlashPage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DeleteFlashPage.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'pageIndex')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFlashPage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteFlashPage copyWith(void Function(DeleteFlashPage) updates) =>
      super.copyWith((message) => updates(message as DeleteFlashPage))
          as DeleteFlashPage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeleteFlashPage() / DeleteFlashPage.new instead')
  static DeleteFlashPage create() => DeleteFlashPage._();
  static $pb.GeneratedMessage $_createMessage() => DeleteFlashPage._();
  @$core.override
  DeleteFlashPage createEmptyInstance() => DeleteFlashPage._();
  @$core.pragma('dart2js:noInline')
  static DeleteFlashPage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeleteFlashPage>(
          DeleteFlashPage.$_createMessage);
  static DeleteFlashPage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get pageIndex => $_getIZ(0);
  @$pb.TagNumber(1)
  set pageIndex($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPageIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearPageIndex() => $_clearField(1);
}

class DownloadFlashPages extends $pb.GeneratedMessage {
  factory DownloadFlashPages({
    $core.bool? batchModeEnabled,
    $core.bool? realTimeModeEnabled,
  }) {
    final result = DownloadFlashPages._();
    if (batchModeEnabled != null) result.batchModeEnabled = batchModeEnabled;
    if (realTimeModeEnabled != null)
      result.realTimeModeEnabled = realTimeModeEnabled;
    return result;
  }

  DownloadFlashPages._();

  factory DownloadFlashPages.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadFlashPages()..mergeFromBuffer(data, registry);
  factory DownloadFlashPages.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DownloadFlashPages()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DownloadFlashPages',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DownloadFlashPages.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'batchModeEnabled')
    ..aOB(2, _omitFieldNames ? '' : 'realTimeModeEnabled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadFlashPages clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DownloadFlashPages copyWith(void Function(DownloadFlashPages) updates) =>
      super.copyWith((message) => updates(message as DownloadFlashPages))
          as DownloadFlashPages;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DownloadFlashPages() / DownloadFlashPages.new instead')
  static DownloadFlashPages create() => DownloadFlashPages._();
  static $pb.GeneratedMessage $_createMessage() => DownloadFlashPages._();
  @$core.override
  DownloadFlashPages createEmptyInstance() => DownloadFlashPages._();
  @$core.pragma('dart2js:noInline')
  static DownloadFlashPages getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DownloadFlashPages>(
          DownloadFlashPages.$_createMessage);
  static DownloadFlashPages? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get batchModeEnabled => $_getBF(0);
  @$pb.TagNumber(1)
  set batchModeEnabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBatchModeEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearBatchModeEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get realTimeModeEnabled => $_getBF(1);
  @$pb.TagNumber(2)
  set realTimeModeEnabled($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRealTimeModeEnabled() => $_has(1);
  @$pb.TagNumber(2)
  void clearRealTimeModeEnabled() => $_clearField(2);
}

class SetIngestToken extends $pb.GeneratedMessage {
  factory SetIngestToken({
    $core.String? token,
  }) {
    final result = SetIngestToken._();
    if (token != null) result.token = token;
    return result;
  }

  SetIngestToken._();

  factory SetIngestToken.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetIngestToken()..mergeFromBuffer(data, registry);
  factory SetIngestToken.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetIngestToken()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetIngestToken',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetIngestToken.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetIngestToken clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetIngestToken copyWith(void Function(SetIngestToken) updates) =>
      super.copyWith((message) => updates(message as SetIngestToken))
          as SetIngestToken;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetIngestToken() / SetIngestToken.new instead')
  static SetIngestToken create() => SetIngestToken._();
  static $pb.GeneratedMessage $_createMessage() => SetIngestToken._();
  @$core.override
  SetIngestToken createEmptyInstance() => SetIngestToken._();
  @$core.pragma('dart2js:noInline')
  static SetIngestToken getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetIngestToken>(
          SetIngestToken.$_createMessage);
  static SetIngestToken? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);
}

class FactoryResetPendant extends $pb.GeneratedMessage {
  factory FactoryResetPendant() => FactoryResetPendant._();

  FactoryResetPendant._();

  factory FactoryResetPendant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryResetPendant()..mergeFromBuffer(data, registry);
  factory FactoryResetPendant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FactoryResetPendant()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FactoryResetPendant',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: FactoryResetPendant.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryResetPendant clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FactoryResetPendant copyWith(void Function(FactoryResetPendant) updates) =>
      super.copyWith((message) => updates(message as FactoryResetPendant))
          as FactoryResetPendant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use FactoryResetPendant() / FactoryResetPendant.new instead')
  static FactoryResetPendant create() => FactoryResetPendant._();
  static $pb.GeneratedMessage $_createMessage() => FactoryResetPendant._();
  @$core.override
  FactoryResetPendant createEmptyInstance() => FactoryResetPendant._();
  @$core.pragma('dart2js:noInline')
  static FactoryResetPendant getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FactoryResetPendant>(
          FactoryResetPendant.$_createMessage);
  static FactoryResetPendant? _defaultInstance;
}

class ResetDevice extends $pb.GeneratedMessage {
  factory ResetDevice() => ResetDevice._();

  ResetDevice._();

  factory ResetDevice.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetDevice()..mergeFromBuffer(data, registry);
  factory ResetDevice.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResetDevice()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResetDevice',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ResetDevice.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetDevice clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResetDevice copyWith(void Function(ResetDevice) updates) =>
      super.copyWith((message) => updates(message as ResetDevice))
          as ResetDevice;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResetDevice() / ResetDevice.new instead')
  static ResetDevice create() => ResetDevice._();
  static $pb.GeneratedMessage $_createMessage() => ResetDevice._();
  @$core.override
  ResetDevice createEmptyInstance() => ResetDevice._();
  @$core.pragma('dart2js:noInline')
  static ResetDevice getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResetDevice>(
          ResetDevice.$_createMessage);
  static ResetDevice? _defaultInstance;
}

class AuthenticateSuccessAckMessage extends $pb.GeneratedMessage {
  factory AuthenticateSuccessAckMessage() => AuthenticateSuccessAckMessage._();

  AuthenticateSuccessAckMessage._();

  factory AuthenticateSuccessAckMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthenticateSuccessAckMessage()..mergeFromBuffer(data, registry);
  factory AuthenticateSuccessAckMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthenticateSuccessAckMessage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthenticateSuccessAckMessage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: AuthenticateSuccessAckMessage.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthenticateSuccessAckMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthenticateSuccessAckMessage copyWith(
          void Function(AuthenticateSuccessAckMessage) updates) =>
      super.copyWith(
              (message) => updates(message as AuthenticateSuccessAckMessage))
          as AuthenticateSuccessAckMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthenticateSuccessAckMessage() / AuthenticateSuccessAckMessage.new instead')
  static AuthenticateSuccessAckMessage create() =>
      AuthenticateSuccessAckMessage._();
  static $pb.GeneratedMessage $_createMessage() =>
      AuthenticateSuccessAckMessage._();
  @$core.override
  AuthenticateSuccessAckMessage createEmptyInstance() =>
      AuthenticateSuccessAckMessage._();
  @$core.pragma('dart2js:noInline')
  static AuthenticateSuccessAckMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthenticateSuccessAckMessage>(
          AuthenticateSuccessAckMessage.$_createMessage);
  static AuthenticateSuccessAckMessage? _defaultInstance;
}

class SetDeviceName extends $pb.GeneratedMessage {
  factory SetDeviceName({
    $core.String? name,
  }) {
    final result = SetDeviceName._();
    if (name != null) result.name = name;
    return result;
  }

  SetDeviceName._();

  factory SetDeviceName.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceName()..mergeFromBuffer(data, registry);
  factory SetDeviceName.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceName()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDeviceName',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetDeviceName.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceName clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceName copyWith(void Function(SetDeviceName) updates) =>
      super.copyWith((message) => updates(message as SetDeviceName))
          as SetDeviceName;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetDeviceName() / SetDeviceName.new instead')
  static SetDeviceName create() => SetDeviceName._();
  static $pb.GeneratedMessage $_createMessage() => SetDeviceName._();
  @$core.override
  SetDeviceName createEmptyInstance() => SetDeviceName._();
  @$core.pragma('dart2js:noInline')
  static SetDeviceName getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetDeviceName>(
          SetDeviceName.$_createMessage);
  static SetDeviceName? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class GetDeviceInfo extends $pb.GeneratedMessage {
  factory GetDeviceInfo() => GetDeviceInfo._();

  GetDeviceInfo._();

  factory GetDeviceInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDeviceInfo()..mergeFromBuffer(data, registry);
  factory GetDeviceInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDeviceInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDeviceInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: GetDeviceInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDeviceInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDeviceInfo copyWith(void Function(GetDeviceInfo) updates) =>
      super.copyWith((message) => updates(message as GetDeviceInfo))
          as GetDeviceInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetDeviceInfo() / GetDeviceInfo.new instead')
  static GetDeviceInfo create() => GetDeviceInfo._();
  static $pb.GeneratedMessage $_createMessage() => GetDeviceInfo._();
  @$core.override
  GetDeviceInfo createEmptyInstance() => GetDeviceInfo._();
  @$core.pragma('dart2js:noInline')
  static GetDeviceInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDeviceInfo>(
          GetDeviceInfo.$_createMessage);
  static GetDeviceInfo? _defaultInstance;
}

class UnpairBluetooth extends $pb.GeneratedMessage {
  factory UnpairBluetooth() => UnpairBluetooth._();

  UnpairBluetooth._();

  factory UnpairBluetooth.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairBluetooth()..mergeFromBuffer(data, registry);
  factory UnpairBluetooth.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairBluetooth()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnpairBluetooth',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: UnpairBluetooth.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairBluetooth clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairBluetooth copyWith(void Function(UnpairBluetooth) updates) =>
      super.copyWith((message) => updates(message as UnpairBluetooth))
          as UnpairBluetooth;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UnpairBluetooth() / UnpairBluetooth.new instead')
  static UnpairBluetooth create() => UnpairBluetooth._();
  static $pb.GeneratedMessage $_createMessage() => UnpairBluetooth._();
  @$core.override
  UnpairBluetooth createEmptyInstance() => UnpairBluetooth._();
  @$core.pragma('dart2js:noInline')
  static UnpairBluetooth getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UnpairBluetooth>(
          UnpairBluetooth.$_createMessage);
  static UnpairBluetooth? _defaultInstance;
}

class SetDebugFeatures extends $pb.GeneratedMessage {
  factory SetDebugFeatures({
    $core.bool? enable,
  }) {
    final result = SetDebugFeatures._();
    if (enable != null) result.enable = enable;
    return result;
  }

  SetDebugFeatures._();

  factory SetDebugFeatures.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDebugFeatures()..mergeFromBuffer(data, registry);
  factory SetDebugFeatures.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDebugFeatures()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDebugFeatures',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetDebugFeatures.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDebugFeatures clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDebugFeatures copyWith(void Function(SetDebugFeatures) updates) =>
      super.copyWith((message) => updates(message as SetDebugFeatures))
          as SetDebugFeatures;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetDebugFeatures() / SetDebugFeatures.new instead')
  static SetDebugFeatures create() => SetDebugFeatures._();
  static $pb.GeneratedMessage $_createMessage() => SetDebugFeatures._();
  @$core.override
  SetDebugFeatures createEmptyInstance() => SetDebugFeatures._();
  @$core.pragma('dart2js:noInline')
  static SetDebugFeatures getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetDebugFeatures>(
          SetDebugFeatures.$_createMessage);
  static SetDebugFeatures? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enable => $_getBF(0);
  @$pb.TagNumber(1)
  set enable($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnable() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnable() => $_clearField(1);
}

class StartRecording extends $pb.GeneratedMessage {
  factory StartRecording() => StartRecording._();

  StartRecording._();

  factory StartRecording.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecording()..mergeFromBuffer(data, registry);
  factory StartRecording.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartRecording()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartRecording',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: StartRecording.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecording clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartRecording copyWith(void Function(StartRecording) updates) =>
      super.copyWith((message) => updates(message as StartRecording))
          as StartRecording;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StartRecording() / StartRecording.new instead')
  static StartRecording create() => StartRecording._();
  static $pb.GeneratedMessage $_createMessage() => StartRecording._();
  @$core.override
  StartRecording createEmptyInstance() => StartRecording._();
  @$core.pragma('dart2js:noInline')
  static StartRecording getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StartRecording>(
          StartRecording.$_createMessage);
  static StartRecording? _defaultInstance;
}

class StopRecording extends $pb.GeneratedMessage {
  factory StopRecording() => StopRecording._();

  StopRecording._();

  factory StopRecording.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopRecording()..mergeFromBuffer(data, registry);
  factory StopRecording.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopRecording()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StopRecording',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: StopRecording.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopRecording clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopRecording copyWith(void Function(StopRecording) updates) =>
      super.copyWith((message) => updates(message as StopRecording))
          as StopRecording;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StopRecording() / StopRecording.new instead')
  static StopRecording create() => StopRecording._();
  static $pb.GeneratedMessage $_createMessage() => StopRecording._();
  @$core.override
  StopRecording createEmptyInstance() => StopRecording._();
  @$core.pragma('dart2js:noInline')
  static StopRecording getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StopRecording>(
          StopRecording.$_createMessage);
  static StopRecording? _defaultInstance;
}

class ConnectToWifi extends $pb.GeneratedMessage {
  factory ConnectToWifi({
    $core.String? ssid,
  }) {
    final result = ConnectToWifi._();
    if (ssid != null) result.ssid = ssid;
    return result;
  }

  ConnectToWifi._();

  factory ConnectToWifi.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectToWifi()..mergeFromBuffer(data, registry);
  factory ConnectToWifi.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectToWifi()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectToWifi',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ConnectToWifi.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'ssid')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectToWifi clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectToWifi copyWith(void Function(ConnectToWifi) updates) =>
      super.copyWith((message) => updates(message as ConnectToWifi))
          as ConnectToWifi;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectToWifi() / ConnectToWifi.new instead')
  static ConnectToWifi create() => ConnectToWifi._();
  static $pb.GeneratedMessage $_createMessage() => ConnectToWifi._();
  @$core.override
  ConnectToWifi createEmptyInstance() => ConnectToWifi._();
  @$core.pragma('dart2js:noInline')
  static ConnectToWifi getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConnectToWifi>(
          ConnectToWifi.$_createMessage);
  static ConnectToWifi? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ssid => $_getSZ(0);
  @$pb.TagNumber(1)
  set ssid($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSsid() => $_has(0);
  @$pb.TagNumber(1)
  void clearSsid() => $_clearField(1);
}

class ConnectToBackend extends $pb.GeneratedMessage {
  factory ConnectToBackend() => ConnectToBackend._();

  ConnectToBackend._();

  factory ConnectToBackend.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectToBackend()..mergeFromBuffer(data, registry);
  factory ConnectToBackend.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectToBackend()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectToBackend',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ConnectToBackend.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectToBackend clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectToBackend copyWith(void Function(ConnectToBackend) updates) =>
      super.copyWith((message) => updates(message as ConnectToBackend))
          as ConnectToBackend;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectToBackend() / ConnectToBackend.new instead')
  static ConnectToBackend create() => ConnectToBackend._();
  static $pb.GeneratedMessage $_createMessage() => ConnectToBackend._();
  @$core.override
  ConnectToBackend createEmptyInstance() => ConnectToBackend._();
  @$core.pragma('dart2js:noInline')
  static ConnectToBackend getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConnectToBackend>(
          ConnectToBackend.$_createMessage);
  static ConnectToBackend? _defaultInstance;
}

class GetDeviceStatus extends $pb.GeneratedMessage {
  factory GetDeviceStatus() => GetDeviceStatus._();

  GetDeviceStatus._();

  factory GetDeviceStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDeviceStatus()..mergeFromBuffer(data, registry);
  factory GetDeviceStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDeviceStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDeviceStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: GetDeviceStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDeviceStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDeviceStatus copyWith(void Function(GetDeviceStatus) updates) =>
      super.copyWith((message) => updates(message as GetDeviceStatus))
          as GetDeviceStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetDeviceStatus() / GetDeviceStatus.new instead')
  static GetDeviceStatus create() => GetDeviceStatus._();
  static $pb.GeneratedMessage $_createMessage() => GetDeviceStatus._();
  @$core.override
  GetDeviceStatus createEmptyInstance() => GetDeviceStatus._();
  @$core.pragma('dart2js:noInline')
  static GetDeviceStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetDeviceStatus>(
          GetDeviceStatus.$_createMessage);
  static GetDeviceStatus? _defaultInstance;
}

class SetServerInfo extends $pb.GeneratedMessage {
  factory SetServerInfo({
    $core.String? serverUrl,
  }) {
    final result = SetServerInfo._();
    if (serverUrl != null) result.serverUrl = serverUrl;
    return result;
  }

  SetServerInfo._();

  factory SetServerInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetServerInfo()..mergeFromBuffer(data, registry);
  factory SetServerInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetServerInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetServerInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetServerInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'serverUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetServerInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetServerInfo copyWith(void Function(SetServerInfo) updates) =>
      super.copyWith((message) => updates(message as SetServerInfo))
          as SetServerInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetServerInfo() / SetServerInfo.new instead')
  static SetServerInfo create() => SetServerInfo._();
  static $pb.GeneratedMessage $_createMessage() => SetServerInfo._();
  @$core.override
  SetServerInfo createEmptyInstance() => SetServerInfo._();
  @$core.pragma('dart2js:noInline')
  static SetServerInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetServerInfo>(
          SetServerInfo.$_createMessage);
  static SetServerInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get serverUrl => $_getSZ(0);
  @$pb.TagNumber(1)
  set serverUrl($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasServerUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerUrl() => $_clearField(1);
}

class DisconnectWifi extends $pb.GeneratedMessage {
  factory DisconnectWifi() => DisconnectWifi._();

  DisconnectWifi._();

  factory DisconnectWifi.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectWifi()..mergeFromBuffer(data, registry);
  factory DisconnectWifi.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DisconnectWifi()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DisconnectWifi',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DisconnectWifi.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectWifi clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DisconnectWifi copyWith(void Function(DisconnectWifi) updates) =>
      super.copyWith((message) => updates(message as DisconnectWifi))
          as DisconnectWifi;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DisconnectWifi() / DisconnectWifi.new instead')
  static DisconnectWifi create() => DisconnectWifi._();
  static $pb.GeneratedMessage $_createMessage() => DisconnectWifi._();
  @$core.override
  DisconnectWifi createEmptyInstance() => DisconnectWifi._();
  @$core.pragma('dart2js:noInline')
  static DisconnectWifi getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DisconnectWifi>(
          DisconnectWifi.$_createMessage);
  static DisconnectWifi? _defaultInstance;
}

class SetVADThreshold extends $pb.GeneratedMessage {
  factory SetVADThreshold({
    $core.double? threshold,
  }) {
    final result = SetVADThreshold._();
    if (threshold != null) result.threshold = threshold;
    return result;
  }

  SetVADThreshold._();

  factory SetVADThreshold.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVADThreshold()..mergeFromBuffer(data, registry);
  factory SetVADThreshold.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetVADThreshold()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetVADThreshold',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetVADThreshold.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'threshold', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVADThreshold clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetVADThreshold copyWith(void Function(SetVADThreshold) updates) =>
      super.copyWith((message) => updates(message as SetVADThreshold))
          as SetVADThreshold;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetVADThreshold() / SetVADThreshold.new instead')
  static SetVADThreshold create() => SetVADThreshold._();
  static $pb.GeneratedMessage $_createMessage() => SetVADThreshold._();
  @$core.override
  SetVADThreshold createEmptyInstance() => SetVADThreshold._();
  @$core.pragma('dart2js:noInline')
  static SetVADThreshold getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetVADThreshold>(
          SetVADThreshold.$_createMessage);
  static SetVADThreshold? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get threshold => $_getN(0);
  @$pb.TagNumber(1)
  set threshold($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasThreshold() => $_has(0);
  @$pb.TagNumber(1)
  void clearThreshold() => $_clearField(1);
}

class ClearPendantStorage extends $pb.GeneratedMessage {
  factory ClearPendantStorage() => ClearPendantStorage._();

  ClearPendantStorage._();

  factory ClearPendantStorage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClearPendantStorage()..mergeFromBuffer(data, registry);
  factory ClearPendantStorage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClearPendantStorage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClearPendantStorage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ClearPendantStorage.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClearPendantStorage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClearPendantStorage copyWith(void Function(ClearPendantStorage) updates) =>
      super.copyWith((message) => updates(message as ClearPendantStorage))
          as ClearPendantStorage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ClearPendantStorage() / ClearPendantStorage.new instead')
  static ClearPendantStorage create() => ClearPendantStorage._();
  static $pb.GeneratedMessage $_createMessage() => ClearPendantStorage._();
  @$core.override
  ClearPendantStorage createEmptyInstance() => ClearPendantStorage._();
  @$core.pragma('dart2js:noInline')
  static ClearPendantStorage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClearPendantStorage>(
          ClearPendantStorage.$_createMessage);
  static ClearPendantStorage? _defaultInstance;
}

class SetLEDBrightness extends $pb.GeneratedMessage {
  factory SetLEDBrightness({
    $core.int? brightness,
  }) {
    final result = SetLEDBrightness._();
    if (brightness != null) result.brightness = brightness;
    return result;
  }

  SetLEDBrightness._();

  factory SetLEDBrightness.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLEDBrightness()..mergeFromBuffer(data, registry);
  factory SetLEDBrightness.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLEDBrightness()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetLEDBrightness',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetLEDBrightness.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'brightness')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLEDBrightness clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLEDBrightness copyWith(void Function(SetLEDBrightness) updates) =>
      super.copyWith((message) => updates(message as SetLEDBrightness))
          as SetLEDBrightness;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetLEDBrightness() / SetLEDBrightness.new instead')
  static SetLEDBrightness create() => SetLEDBrightness._();
  static $pb.GeneratedMessage $_createMessage() => SetLEDBrightness._();
  @$core.override
  SetLEDBrightness createEmptyInstance() => SetLEDBrightness._();
  @$core.pragma('dart2js:noInline')
  static SetLEDBrightness getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetLEDBrightness>(
          SetLEDBrightness.$_createMessage);
  static SetLEDBrightness? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get brightness => $_getIZ(0);
  @$pb.TagNumber(1)
  set brightness($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBrightness() => $_has(0);
  @$pb.TagNumber(1)
  void clearBrightness() => $_clearField(1);
}

class SetDeviceOnShippingMode extends $pb.GeneratedMessage {
  factory SetDeviceOnShippingMode() => SetDeviceOnShippingMode._();

  SetDeviceOnShippingMode._();

  factory SetDeviceOnShippingMode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceOnShippingMode()..mergeFromBuffer(data, registry);
  factory SetDeviceOnShippingMode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetDeviceOnShippingMode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetDeviceOnShippingMode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetDeviceOnShippingMode.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceOnShippingMode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetDeviceOnShippingMode copyWith(
          void Function(SetDeviceOnShippingMode) updates) =>
      super.copyWith((message) => updates(message as SetDeviceOnShippingMode))
          as SetDeviceOnShippingMode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetDeviceOnShippingMode() / SetDeviceOnShippingMode.new instead')
  static SetDeviceOnShippingMode create() => SetDeviceOnShippingMode._();
  static $pb.GeneratedMessage $_createMessage() => SetDeviceOnShippingMode._();
  @$core.override
  SetDeviceOnShippingMode createEmptyInstance() => SetDeviceOnShippingMode._();
  @$core.pragma('dart2js:noInline')
  static SetDeviceOnShippingMode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetDeviceOnShippingMode>(
          SetDeviceOnShippingMode.$_createMessage);
  static SetDeviceOnShippingMode? _defaultInstance;
}

class SetServerPublicKey extends $pb.GeneratedMessage {
  factory SetServerPublicKey({
    $core.List<$core.int>? publicKey,
  }) {
    final result = SetServerPublicKey._();
    if (publicKey != null) result.publicKey = publicKey;
    return result;
  }

  SetServerPublicKey._();

  factory SetServerPublicKey.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetServerPublicKey()..mergeFromBuffer(data, registry);
  factory SetServerPublicKey.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetServerPublicKey()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetServerPublicKey',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetServerPublicKey.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetServerPublicKey clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetServerPublicKey copyWith(void Function(SetServerPublicKey) updates) =>
      super.copyWith((message) => updates(message as SetServerPublicKey))
          as SetServerPublicKey;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetServerPublicKey() / SetServerPublicKey.new instead')
  static SetServerPublicKey create() => SetServerPublicKey._();
  static $pb.GeneratedMessage $_createMessage() => SetServerPublicKey._();
  @$core.override
  SetServerPublicKey createEmptyInstance() => SetServerPublicKey._();
  @$core.pragma('dart2js:noInline')
  static SetServerPublicKey getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetServerPublicKey>(
          SetServerPublicKey.$_createMessage);
  static SetServerPublicKey? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get publicKey => $_getN(0);
  @$pb.TagNumber(1)
  set publicKey($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPublicKey() => $_has(0);
  @$pb.TagNumber(1)
  void clearPublicKey() => $_clearField(1);
}

class PrepareForFirmwareUpdate extends $pb.GeneratedMessage {
  factory PrepareForFirmwareUpdate() => PrepareForFirmwareUpdate._();

  PrepareForFirmwareUpdate._();

  factory PrepareForFirmwareUpdate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PrepareForFirmwareUpdate()..mergeFromBuffer(data, registry);
  factory PrepareForFirmwareUpdate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PrepareForFirmwareUpdate()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PrepareForFirmwareUpdate',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: PrepareForFirmwareUpdate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PrepareForFirmwareUpdate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PrepareForFirmwareUpdate copyWith(
          void Function(PrepareForFirmwareUpdate) updates) =>
      super.copyWith((message) => updates(message as PrepareForFirmwareUpdate))
          as PrepareForFirmwareUpdate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PrepareForFirmwareUpdate() / PrepareForFirmwareUpdate.new instead')
  static PrepareForFirmwareUpdate create() => PrepareForFirmwareUpdate._();
  static $pb.GeneratedMessage $_createMessage() => PrepareForFirmwareUpdate._();
  @$core.override
  PrepareForFirmwareUpdate createEmptyInstance() =>
      PrepareForFirmwareUpdate._();
  @$core.pragma('dart2js:noInline')
  static PrepareForFirmwareUpdate getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PrepareForFirmwareUpdate>(
          PrepareForFirmwareUpdate.$_createMessage);
  static PrepareForFirmwareUpdate? _defaultInstance;
}

class SyncFirmwareUpdateState extends $pb.GeneratedMessage {
  factory SyncFirmwareUpdateState() => SyncFirmwareUpdateState._();

  SyncFirmwareUpdateState._();

  factory SyncFirmwareUpdateState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncFirmwareUpdateState()..mergeFromBuffer(data, registry);
  factory SyncFirmwareUpdateState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncFirmwareUpdateState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncFirmwareUpdateState',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SyncFirmwareUpdateState.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncFirmwareUpdateState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncFirmwareUpdateState copyWith(
          void Function(SyncFirmwareUpdateState) updates) =>
      super.copyWith((message) => updates(message as SyncFirmwareUpdateState))
          as SyncFirmwareUpdateState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SyncFirmwareUpdateState() / SyncFirmwareUpdateState.new instead')
  static SyncFirmwareUpdateState create() => SyncFirmwareUpdateState._();
  static $pb.GeneratedMessage $_createMessage() => SyncFirmwareUpdateState._();
  @$core.override
  SyncFirmwareUpdateState createEmptyInstance() => SyncFirmwareUpdateState._();
  @$core.pragma('dart2js:noInline')
  static SyncFirmwareUpdateState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncFirmwareUpdateState>(
          SyncFirmwareUpdateState.$_createMessage);
  static SyncFirmwareUpdateState? _defaultInstance;
}

class PushOpusFrames extends $pb.GeneratedMessage {
  factory PushOpusFrames({
    $core.List<$core.int>? frames,
  }) {
    final result = PushOpusFrames._();
    if (frames != null) result.frames = frames;
    return result;
  }

  PushOpusFrames._();

  factory PushOpusFrames.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushOpusFrames()..mergeFromBuffer(data, registry);
  factory PushOpusFrames.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PushOpusFrames()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PushOpusFrames',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: PushOpusFrames.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'frames', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushOpusFrames clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PushOpusFrames copyWith(void Function(PushOpusFrames) updates) =>
      super.copyWith((message) => updates(message as PushOpusFrames))
          as PushOpusFrames;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PushOpusFrames() / PushOpusFrames.new instead')
  static PushOpusFrames create() => PushOpusFrames._();
  static $pb.GeneratedMessage $_createMessage() => PushOpusFrames._();
  @$core.override
  PushOpusFrames createEmptyInstance() => PushOpusFrames._();
  @$core.pragma('dart2js:noInline')
  static PushOpusFrames getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PushOpusFrames>(
          PushOpusFrames.$_createMessage);
  static PushOpusFrames? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get frames => $_getN(0);
  @$pb.TagNumber(1)
  set frames($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFrames() => $_has(0);
  @$pb.TagNumber(1)
  void clearFrames() => $_clearField(1);
}

class RealTimeAudioAck extends $pb.GeneratedMessage {
  factory RealTimeAudioAck({
    $fixnum.Int64? seq,
  }) {
    final result = RealTimeAudioAck._();
    if (seq != null) result.seq = seq;
    return result;
  }

  RealTimeAudioAck._();

  factory RealTimeAudioAck.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioAck()..mergeFromBuffer(data, registry);
  factory RealTimeAudioAck.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioAck()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RealTimeAudioAck',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RealTimeAudioAck.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'seq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioAck clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioAck copyWith(void Function(RealTimeAudioAck) updates) =>
      super.copyWith((message) => updates(message as RealTimeAudioAck))
          as RealTimeAudioAck;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RealTimeAudioAck() / RealTimeAudioAck.new instead')
  static RealTimeAudioAck create() => RealTimeAudioAck._();
  static $pb.GeneratedMessage $_createMessage() => RealTimeAudioAck._();
  @$core.override
  RealTimeAudioAck createEmptyInstance() => RealTimeAudioAck._();
  @$core.pragma('dart2js:noInline')
  static RealTimeAudioAck getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RealTimeAudioAck>(
          RealTimeAudioAck.$_createMessage);
  static RealTimeAudioAck? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get seq => $_getI64(0);
  @$pb.TagNumber(1)
  set seq($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSeq() => $_has(0);
  @$pb.TagNumber(1)
  void clearSeq() => $_clearField(1);
}

class RealTimeAudioData extends $pb.GeneratedMessage {
  factory RealTimeAudioData({
    $core.List<$core.int>? data,
    $fixnum.Int64? seq,
  }) {
    final result = RealTimeAudioData._();
    if (data != null) result.data = data;
    if (seq != null) result.seq = seq;
    return result;
  }

  RealTimeAudioData._();

  factory RealTimeAudioData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioData()..mergeFromBuffer(data, registry);
  factory RealTimeAudioData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RealTimeAudioData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RealTimeAudioData.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aInt64(2, _omitFieldNames ? '' : 'seq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioData copyWith(void Function(RealTimeAudioData) updates) =>
      super.copyWith((message) => updates(message as RealTimeAudioData))
          as RealTimeAudioData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RealTimeAudioData() / RealTimeAudioData.new instead')
  static RealTimeAudioData create() => RealTimeAudioData._();
  static $pb.GeneratedMessage $_createMessage() => RealTimeAudioData._();
  @$core.override
  RealTimeAudioData createEmptyInstance() => RealTimeAudioData._();
  @$core.pragma('dart2js:noInline')
  static RealTimeAudioData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RealTimeAudioData>(
          RealTimeAudioData.$_createMessage);
  static RealTimeAudioData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get seq => $_getI64(1);
  @$pb.TagNumber(2)
  set seq($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSeq() => $_has(1);
  @$pb.TagNumber(2)
  void clearSeq() => $_clearField(2);
}

class RequestData extends $pb.GeneratedMessage {
  factory RequestData({
    $core.int? requestId,
  }) {
    final result = RequestData._();
    if (requestId != null) result.requestId = requestId;
    return result;
  }

  RequestData._();

  factory RequestData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestData()..mergeFromBuffer(data, registry);
  factory RequestData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RequestData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RequestData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RequestData.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'requestId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RequestData copyWith(void Function(RequestData) updates) =>
      super.copyWith((message) => updates(message as RequestData))
          as RequestData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RequestData() / RequestData.new instead')
  static RequestData create() => RequestData._();
  static $pb.GeneratedMessage $_createMessage() => RequestData._();
  @$core.override
  RequestData createEmptyInstance() => RequestData._();
  @$core.pragma('dart2js:noInline')
  static RequestData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RequestData>(
          RequestData.$_createMessage);
  static RequestData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get requestId => $_getIZ(0);
  @$pb.TagNumber(1)
  set requestId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);
}

enum PendantAllMsg_Content {
  deviceInfo,
  storageBuffer,
  setCurrentTimeResponse,
  authenticateIngest,
  deviceStatus,
  batteryStatus,
  buttonStatus,
  realTimeAudioData,
  realTimeAudioAck,
  notSet
}

class PendantAllMsg extends $pb.GeneratedMessage {
  factory PendantAllMsg({
    DeviceInfoMsg? deviceInfo,
    StorageBufferMsg? storageBuffer,
    SetCurrentTimeResponse? setCurrentTimeResponse,
    AuthenticateIngestMessage? authenticateIngest,
    DeviceStatus? deviceStatus,
    ResponseData? responseData,
    BatteryStatus? batteryStatus,
    ButtonStatus? buttonStatus,
    RealTimeAudioDataResponse? realTimeAudioData,
    RealTimeAudioAckResponse? realTimeAudioAck,
  }) {
    final result = PendantAllMsg._();
    if (deviceInfo != null) result.deviceInfo = deviceInfo;
    if (storageBuffer != null) result.storageBuffer = storageBuffer;
    if (setCurrentTimeResponse != null)
      result.setCurrentTimeResponse = setCurrentTimeResponse;
    if (authenticateIngest != null)
      result.authenticateIngest = authenticateIngest;
    if (deviceStatus != null) result.deviceStatus = deviceStatus;
    if (responseData != null) result.responseData = responseData;
    if (batteryStatus != null) result.batteryStatus = batteryStatus;
    if (buttonStatus != null) result.buttonStatus = buttonStatus;
    if (realTimeAudioData != null) result.realTimeAudioData = realTimeAudioData;
    if (realTimeAudioAck != null) result.realTimeAudioAck = realTimeAudioAck;
    return result;
  }

  PendantAllMsg._();

  factory PendantAllMsg.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendantAllMsg()..mergeFromBuffer(data, registry);
  factory PendantAllMsg.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendantAllMsg()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, PendantAllMsg_Content>
      _PendantAllMsg_ContentByTag = {
    1: PendantAllMsg_Content.deviceInfo,
    2: PendantAllMsg_Content.storageBuffer,
    3: PendantAllMsg_Content.setCurrentTimeResponse,
    4: PendantAllMsg_Content.authenticateIngest,
    5: PendantAllMsg_Content.deviceStatus,
    7: PendantAllMsg_Content.batteryStatus,
    8: PendantAllMsg_Content.buttonStatus,
    9: PendantAllMsg_Content.realTimeAudioData,
    10: PendantAllMsg_Content.realTimeAudioAck,
    0: PendantAllMsg_Content.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PendantAllMsg',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: PendantAllMsg.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 7, 8, 9, 10])
    ..aOM<DeviceInfoMsg>(1, _omitFieldNames ? '' : 'deviceInfo',
        subBuilder: DeviceInfoMsg.$_createMessage)
    ..aOM<StorageBufferMsg>(2, _omitFieldNames ? '' : 'storageBuffer',
        subBuilder: StorageBufferMsg.$_createMessage)
    ..aOM<SetCurrentTimeResponse>(
        3, _omitFieldNames ? '' : 'setCurrentTimeResponse',
        subBuilder: SetCurrentTimeResponse.$_createMessage)
    ..aOM<AuthenticateIngestMessage>(
        4, _omitFieldNames ? '' : 'authenticateIngest',
        subBuilder: AuthenticateIngestMessage.$_createMessage)
    ..aOM<DeviceStatus>(5, _omitFieldNames ? '' : 'deviceStatus',
        subBuilder: DeviceStatus.$_createMessage)
    ..aOM<ResponseData>(6, _omitFieldNames ? '' : 'responseData',
        subBuilder: ResponseData.$_createMessage)
    ..aOM<BatteryStatus>(7, _omitFieldNames ? '' : 'batteryStatus',
        subBuilder: BatteryStatus.$_createMessage)
    ..aOM<ButtonStatus>(8, _omitFieldNames ? '' : 'buttonStatus',
        subBuilder: ButtonStatus.$_createMessage)
    ..aOM<RealTimeAudioDataResponse>(
        9, _omitFieldNames ? '' : 'realTimeAudioData',
        subBuilder: RealTimeAudioDataResponse.$_createMessage)
    ..aOM<RealTimeAudioAckResponse>(
        10, _omitFieldNames ? '' : 'realTimeAudioAck',
        subBuilder: RealTimeAudioAckResponse.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendantAllMsg clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendantAllMsg copyWith(void Function(PendantAllMsg) updates) =>
      super.copyWith((message) => updates(message as PendantAllMsg))
          as PendantAllMsg;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PendantAllMsg() / PendantAllMsg.new instead')
  static PendantAllMsg create() => PendantAllMsg._();
  static $pb.GeneratedMessage $_createMessage() => PendantAllMsg._();
  @$core.override
  PendantAllMsg createEmptyInstance() => PendantAllMsg._();
  @$core.pragma('dart2js:noInline')
  static PendantAllMsg getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PendantAllMsg>(
          PendantAllMsg.$_createMessage);
  static PendantAllMsg? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  PendantAllMsg_Content whichContent() =>
      _PendantAllMsg_ContentByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  void clearContent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  DeviceInfoMsg get deviceInfo => $_getN(0);
  @$pb.TagNumber(1)
  set deviceInfo(DeviceInfoMsg value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasDeviceInfo() => $_has(0);
  @$pb.TagNumber(1)
  void clearDeviceInfo() => $_clearField(1);
  @$pb.TagNumber(1)
  DeviceInfoMsg ensureDeviceInfo() => $_ensure(0);

  @$pb.TagNumber(2)
  StorageBufferMsg get storageBuffer => $_getN(1);
  @$pb.TagNumber(2)
  set storageBuffer(StorageBufferMsg value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStorageBuffer() => $_has(1);
  @$pb.TagNumber(2)
  void clearStorageBuffer() => $_clearField(2);
  @$pb.TagNumber(2)
  StorageBufferMsg ensureStorageBuffer() => $_ensure(1);

  @$pb.TagNumber(3)
  SetCurrentTimeResponse get setCurrentTimeResponse => $_getN(2);
  @$pb.TagNumber(3)
  set setCurrentTimeResponse(SetCurrentTimeResponse value) =>
      $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSetCurrentTimeResponse() => $_has(2);
  @$pb.TagNumber(3)
  void clearSetCurrentTimeResponse() => $_clearField(3);
  @$pb.TagNumber(3)
  SetCurrentTimeResponse ensureSetCurrentTimeResponse() => $_ensure(2);

  @$pb.TagNumber(4)
  AuthenticateIngestMessage get authenticateIngest => $_getN(3);
  @$pb.TagNumber(4)
  set authenticateIngest(AuthenticateIngestMessage value) =>
      $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasAuthenticateIngest() => $_has(3);
  @$pb.TagNumber(4)
  void clearAuthenticateIngest() => $_clearField(4);
  @$pb.TagNumber(4)
  AuthenticateIngestMessage ensureAuthenticateIngest() => $_ensure(3);

  @$pb.TagNumber(5)
  DeviceStatus get deviceStatus => $_getN(4);
  @$pb.TagNumber(5)
  set deviceStatus(DeviceStatus value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDeviceStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearDeviceStatus() => $_clearField(5);
  @$pb.TagNumber(5)
  DeviceStatus ensureDeviceStatus() => $_ensure(4);

  @$pb.TagNumber(6)
  ResponseData get responseData => $_getN(5);
  @$pb.TagNumber(6)
  set responseData(ResponseData value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasResponseData() => $_has(5);
  @$pb.TagNumber(6)
  void clearResponseData() => $_clearField(6);
  @$pb.TagNumber(6)
  ResponseData ensureResponseData() => $_ensure(5);

  @$pb.TagNumber(7)
  BatteryStatus get batteryStatus => $_getN(6);
  @$pb.TagNumber(7)
  set batteryStatus(BatteryStatus value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasBatteryStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearBatteryStatus() => $_clearField(7);
  @$pb.TagNumber(7)
  BatteryStatus ensureBatteryStatus() => $_ensure(6);

  @$pb.TagNumber(8)
  ButtonStatus get buttonStatus => $_getN(7);
  @$pb.TagNumber(8)
  set buttonStatus(ButtonStatus value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasButtonStatus() => $_has(7);
  @$pb.TagNumber(8)
  void clearButtonStatus() => $_clearField(8);
  @$pb.TagNumber(8)
  ButtonStatus ensureButtonStatus() => $_ensure(7);

  @$pb.TagNumber(9)
  RealTimeAudioDataResponse get realTimeAudioData => $_getN(8);
  @$pb.TagNumber(9)
  set realTimeAudioData(RealTimeAudioDataResponse value) =>
      $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasRealTimeAudioData() => $_has(8);
  @$pb.TagNumber(9)
  void clearRealTimeAudioData() => $_clearField(9);
  @$pb.TagNumber(9)
  RealTimeAudioDataResponse ensureRealTimeAudioData() => $_ensure(8);

  @$pb.TagNumber(10)
  RealTimeAudioAckResponse get realTimeAudioAck => $_getN(9);
  @$pb.TagNumber(10)
  set realTimeAudioAck(RealTimeAudioAckResponse value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasRealTimeAudioAck() => $_has(9);
  @$pb.TagNumber(10)
  void clearRealTimeAudioAck() => $_clearField(10);
  @$pb.TagNumber(10)
  RealTimeAudioAckResponse ensureRealTimeAudioAck() => $_ensure(9);
}

/// Field layout corrected 2026-09-27 against a real device response (firmware
/// 1.1.20) - it does NOT match the field numbers pendant-cli's PROTOCOL.md
/// documents for this message (that schema was reverse-engineered from a
/// different Android app version and doesn't line up with this hardware's
/// actual firmware). Field 3 is confirmed correct (decoded and matched a
/// human-readable version string). Field 9 is a reasonable guess (right
/// length for a MAC address). Everything else in the real response is
/// unconfirmed and intentionally left undeclared here - undeclared fields are
/// simply ignored during parsing, which is safer than guessing wrong types.
class DeviceInfoMsg extends $pb.GeneratedMessage {
  factory DeviceInfoMsg({
    $core.String? firmwareVersion,
    $core.List<$core.int>? macAddress,
  }) {
    final result = DeviceInfoMsg._();
    if (firmwareVersion != null) result.firmwareVersion = firmwareVersion;
    if (macAddress != null) result.macAddress = macAddress;
    return result;
  }

  DeviceInfoMsg._();

  factory DeviceInfoMsg.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceInfoMsg()..mergeFromBuffer(data, registry);
  factory DeviceInfoMsg.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceInfoMsg()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceInfoMsg',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DeviceInfoMsg.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'firmwareVersion')
    ..a<$core.List<$core.int>>(
        9, _omitFieldNames ? '' : 'macAddress', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceInfoMsg clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceInfoMsg copyWith(void Function(DeviceInfoMsg) updates) =>
      super.copyWith((message) => updates(message as DeviceInfoMsg))
          as DeviceInfoMsg;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeviceInfoMsg() / DeviceInfoMsg.new instead')
  static DeviceInfoMsg create() => DeviceInfoMsg._();
  static $pb.GeneratedMessage $_createMessage() => DeviceInfoMsg._();
  @$core.override
  DeviceInfoMsg createEmptyInstance() => DeviceInfoMsg._();
  @$core.pragma('dart2js:noInline')
  static DeviceInfoMsg getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeviceInfoMsg>(
          DeviceInfoMsg.$_createMessage);
  static DeviceInfoMsg? _defaultInstance;

  @$pb.TagNumber(3)
  $core.String get firmwareVersion => $_getSZ(0);
  @$pb.TagNumber(3)
  set firmwareVersion($core.String value) => $_setString(0, value);
  @$pb.TagNumber(3)
  $core.bool hasFirmwareVersion() => $_has(0);
  @$pb.TagNumber(3)
  void clearFirmwareVersion() => $_clearField(3);

  @$pb.TagNumber(9)
  $core.List<$core.int> get macAddress => $_getN(1);
  @$pb.TagNumber(9)
  set macAddress($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(9)
  $core.bool hasMacAddress() => $_has(1);
  @$pb.TagNumber(9)
  void clearMacAddress() => $_clearField(9);
}

class StorageBufferMsg extends $pb.GeneratedMessage {
  factory StorageBufferMsg({
    IngestType? ingestType,
    $core.int? session,
    $core.int? run,
    $fixnum.Int64? seq,
    $core.int? index,
    $core.List<$core.int>? flashPage,
    FlashPageError? flashPageError,
  }) {
    final result = StorageBufferMsg._();
    if (ingestType != null) result.ingestType = ingestType;
    if (session != null) result.session = session;
    if (run != null) result.run = run;
    if (seq != null) result.seq = seq;
    if (index != null) result.index = index;
    if (flashPage != null) result.flashPage = flashPage;
    if (flashPageError != null) result.flashPageError = flashPageError;
    return result;
  }

  StorageBufferMsg._();

  factory StorageBufferMsg.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageBufferMsg()..mergeFromBuffer(data, registry);
  factory StorageBufferMsg.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageBufferMsg()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageBufferMsg',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: StorageBufferMsg.$_createMessage)
    ..aE<IngestType>(1, _omitFieldNames ? '' : 'ingestType',
        enumValues: IngestType.values)
    ..aI(2, _omitFieldNames ? '' : 'session')
    ..aI(3, _omitFieldNames ? '' : 'run')
    ..aInt64(4, _omitFieldNames ? '' : 'seq')
    ..aI(5, _omitFieldNames ? '' : 'index')
    ..a<$core.List<$core.int>>(
        6, _omitFieldNames ? '' : 'flashPage', $pb.PbFieldType.OY)
    ..aE<FlashPageError>(7, _omitFieldNames ? '' : 'flashPageError',
        enumValues: FlashPageError.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageBufferMsg clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageBufferMsg copyWith(void Function(StorageBufferMsg) updates) =>
      super.copyWith((message) => updates(message as StorageBufferMsg))
          as StorageBufferMsg;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StorageBufferMsg() / StorageBufferMsg.new instead')
  static StorageBufferMsg create() => StorageBufferMsg._();
  static $pb.GeneratedMessage $_createMessage() => StorageBufferMsg._();
  @$core.override
  StorageBufferMsg createEmptyInstance() => StorageBufferMsg._();
  @$core.pragma('dart2js:noInline')
  static StorageBufferMsg getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StorageBufferMsg>(
          StorageBufferMsg.$_createMessage);
  static StorageBufferMsg? _defaultInstance;

  @$pb.TagNumber(1)
  IngestType get ingestType => $_getN(0);
  @$pb.TagNumber(1)
  set ingestType(IngestType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIngestType() => $_has(0);
  @$pb.TagNumber(1)
  void clearIngestType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get session => $_getIZ(1);
  @$pb.TagNumber(2)
  set session($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSession() => $_has(1);
  @$pb.TagNumber(2)
  void clearSession() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get run => $_getIZ(2);
  @$pb.TagNumber(3)
  set run($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRun() => $_has(2);
  @$pb.TagNumber(3)
  void clearRun() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get seq => $_getI64(3);
  @$pb.TagNumber(4)
  set seq($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSeq() => $_has(3);
  @$pb.TagNumber(4)
  void clearSeq() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get index => $_getIZ(4);
  @$pb.TagNumber(5)
  set index($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIndex() => $_has(4);
  @$pb.TagNumber(5)
  void clearIndex() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.List<$core.int> get flashPage => $_getN(5);
  @$pb.TagNumber(6)
  set flashPage($core.List<$core.int> value) => $_setBytes(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFlashPage() => $_has(5);
  @$pb.TagNumber(6)
  void clearFlashPage() => $_clearField(6);

  @$pb.TagNumber(7)
  FlashPageError get flashPageError => $_getN(6);
  @$pb.TagNumber(7)
  set flashPageError(FlashPageError value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasFlashPageError() => $_has(6);
  @$pb.TagNumber(7)
  void clearFlashPageError() => $_clearField(7);
}

class SetCurrentTimeResponse extends $pb.GeneratedMessage {
  factory SetCurrentTimeResponse({
    $core.bool? success,
  }) {
    final result = SetCurrentTimeResponse._();
    if (success != null) result.success = success;
    return result;
  }

  SetCurrentTimeResponse._();

  factory SetCurrentTimeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetCurrentTimeResponse()..mergeFromBuffer(data, registry);
  factory SetCurrentTimeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetCurrentTimeResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetCurrentTimeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: SetCurrentTimeResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetCurrentTimeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetCurrentTimeResponse copyWith(
          void Function(SetCurrentTimeResponse) updates) =>
      super.copyWith((message) => updates(message as SetCurrentTimeResponse))
          as SetCurrentTimeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SetCurrentTimeResponse() / SetCurrentTimeResponse.new instead')
  static SetCurrentTimeResponse create() => SetCurrentTimeResponse._();
  static $pb.GeneratedMessage $_createMessage() => SetCurrentTimeResponse._();
  @$core.override
  SetCurrentTimeResponse createEmptyInstance() => SetCurrentTimeResponse._();
  @$core.pragma('dart2js:noInline')
  static SetCurrentTimeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetCurrentTimeResponse>(
          SetCurrentTimeResponse.$_createMessage);
  static SetCurrentTimeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);
}

class AuthenticateIngestMessage extends $pb.GeneratedMessage {
  factory AuthenticateIngestMessage({
    $core.bool? authenticated,
    $core.String? challenge,
  }) {
    final result = AuthenticateIngestMessage._();
    if (authenticated != null) result.authenticated = authenticated;
    if (challenge != null) result.challenge = challenge;
    return result;
  }

  AuthenticateIngestMessage._();

  factory AuthenticateIngestMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthenticateIngestMessage()..mergeFromBuffer(data, registry);
  factory AuthenticateIngestMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthenticateIngestMessage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthenticateIngestMessage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: AuthenticateIngestMessage.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'authenticated')
    ..aOS(2, _omitFieldNames ? '' : 'challenge')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthenticateIngestMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthenticateIngestMessage copyWith(
          void Function(AuthenticateIngestMessage) updates) =>
      super.copyWith((message) => updates(message as AuthenticateIngestMessage))
          as AuthenticateIngestMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use AuthenticateIngestMessage() / AuthenticateIngestMessage.new instead')
  static AuthenticateIngestMessage create() => AuthenticateIngestMessage._();
  static $pb.GeneratedMessage $_createMessage() =>
      AuthenticateIngestMessage._();
  @$core.override
  AuthenticateIngestMessage createEmptyInstance() =>
      AuthenticateIngestMessage._();
  @$core.pragma('dart2js:noInline')
  static AuthenticateIngestMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthenticateIngestMessage>(
          AuthenticateIngestMessage.$_createMessage);
  static AuthenticateIngestMessage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get authenticated => $_getBF(0);
  @$pb.TagNumber(1)
  set authenticated($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAuthenticated() => $_has(0);
  @$pb.TagNumber(1)
  void clearAuthenticated() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get challenge => $_getSZ(1);
  @$pb.TagNumber(2)
  set challenge($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChallenge() => $_has(1);
  @$pb.TagNumber(2)
  void clearChallenge() => $_clearField(2);
}

class StorageState extends $pb.GeneratedMessage {
  factory StorageState({
    $core.int? oldestFlashPage,
    $core.int? newestFlashPage,
    $core.int? currentStorageSession,
    $core.int? freeCapturePages,
    $core.int? totalCapturePages,
  }) {
    final result = StorageState._();
    if (oldestFlashPage != null) result.oldestFlashPage = oldestFlashPage;
    if (newestFlashPage != null) result.newestFlashPage = newestFlashPage;
    if (currentStorageSession != null)
      result.currentStorageSession = currentStorageSession;
    if (freeCapturePages != null) result.freeCapturePages = freeCapturePages;
    if (totalCapturePages != null) result.totalCapturePages = totalCapturePages;
    return result;
  }

  StorageState._();

  factory StorageState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageState()..mergeFromBuffer(data, registry);
  factory StorageState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageState',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: StorageState.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'oldestFlashPage')
    ..aI(2, _omitFieldNames ? '' : 'newestFlashPage')
    ..aI(3, _omitFieldNames ? '' : 'currentStorageSession')
    ..aI(4, _omitFieldNames ? '' : 'freeCapturePages')
    ..aI(5, _omitFieldNames ? '' : 'totalCapturePages')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageState copyWith(void Function(StorageState) updates) =>
      super.copyWith((message) => updates(message as StorageState))
          as StorageState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StorageState() / StorageState.new instead')
  static StorageState create() => StorageState._();
  static $pb.GeneratedMessage $_createMessage() => StorageState._();
  @$core.override
  StorageState createEmptyInstance() => StorageState._();
  @$core.pragma('dart2js:noInline')
  static StorageState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StorageState>(
          StorageState.$_createMessage);
  static StorageState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get oldestFlashPage => $_getIZ(0);
  @$pb.TagNumber(1)
  set oldestFlashPage($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOldestFlashPage() => $_has(0);
  @$pb.TagNumber(1)
  void clearOldestFlashPage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get newestFlashPage => $_getIZ(1);
  @$pb.TagNumber(2)
  set newestFlashPage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewestFlashPage() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewestFlashPage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get currentStorageSession => $_getIZ(2);
  @$pb.TagNumber(3)
  set currentStorageSession($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCurrentStorageSession() => $_has(2);
  @$pb.TagNumber(3)
  void clearCurrentStorageSession() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get freeCapturePages => $_getIZ(3);
  @$pb.TagNumber(4)
  set freeCapturePages($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasFreeCapturePages() => $_has(3);
  @$pb.TagNumber(4)
  void clearFreeCapturePages() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get totalCapturePages => $_getIZ(4);
  @$pb.TagNumber(5)
  set totalCapturePages($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotalCapturePages() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotalCapturePages() => $_clearField(5);
}

class DeviceRecordingStatus extends $pb.GeneratedMessage {
  factory DeviceRecordingStatus({
    RecordingState? recordingState,
    $core.int? recordingSource,
    $core.int? vadLevel,
  }) {
    final result = DeviceRecordingStatus._();
    if (recordingState != null) result.recordingState = recordingState;
    if (recordingSource != null) result.recordingSource = recordingSource;
    if (vadLevel != null) result.vadLevel = vadLevel;
    return result;
  }

  DeviceRecordingStatus._();

  factory DeviceRecordingStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceRecordingStatus()..mergeFromBuffer(data, registry);
  factory DeviceRecordingStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceRecordingStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceRecordingStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DeviceRecordingStatus.$_createMessage)
    ..aE<RecordingState>(1, _omitFieldNames ? '' : 'recordingState',
        enumValues: RecordingState.values)
    ..aI(2, _omitFieldNames ? '' : 'recordingSource')
    ..aI(3, _omitFieldNames ? '' : 'vadLevel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceRecordingStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceRecordingStatus copyWith(
          void Function(DeviceRecordingStatus) updates) =>
      super.copyWith((message) => updates(message as DeviceRecordingStatus))
          as DeviceRecordingStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DeviceRecordingStatus() / DeviceRecordingStatus.new instead')
  static DeviceRecordingStatus create() => DeviceRecordingStatus._();
  static $pb.GeneratedMessage $_createMessage() => DeviceRecordingStatus._();
  @$core.override
  DeviceRecordingStatus createEmptyInstance() => DeviceRecordingStatus._();
  @$core.pragma('dart2js:noInline')
  static DeviceRecordingStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeviceRecordingStatus>(
          DeviceRecordingStatus.$_createMessage);
  static DeviceRecordingStatus? _defaultInstance;

  @$pb.TagNumber(1)
  RecordingState get recordingState => $_getN(0);
  @$pb.TagNumber(1)
  set recordingState(RecordingState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRecordingState() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecordingState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get recordingSource => $_getIZ(1);
  @$pb.TagNumber(2)
  set recordingSource($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecordingSource() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecordingSource() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get vadLevel => $_getIZ(2);
  @$pb.TagNumber(3)
  set vadLevel($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVadLevel() => $_has(2);
  @$pb.TagNumber(3)
  void clearVadLevel() => $_clearField(3);
}

class DeviceStatus extends $pb.GeneratedMessage {
  factory DeviceStatus({
    WifiStatus? wifiStatus,
    SetServerInfo? serverInfo,
    SetVADThreshold? vadThreshold,
    $core.int? ledBrightness,
    StorageState? storageState,
    SyncMode? syncMode,
    DeviceRecordingStatus? recordingStatus,
    $core.bool? hasAllFields,
    BatteryStatus? batteryStatus,
  }) {
    final result = DeviceStatus._();
    if (wifiStatus != null) result.wifiStatus = wifiStatus;
    if (serverInfo != null) result.serverInfo = serverInfo;
    if (vadThreshold != null) result.vadThreshold = vadThreshold;
    if (ledBrightness != null) result.ledBrightness = ledBrightness;
    if (storageState != null) result.storageState = storageState;
    if (syncMode != null) result.syncMode = syncMode;
    if (recordingStatus != null) result.recordingStatus = recordingStatus;
    if (hasAllFields != null) result.hasAllFields = hasAllFields;
    if (batteryStatus != null) result.batteryStatus = batteryStatus;
    return result;
  }

  DeviceStatus._();

  factory DeviceStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceStatus()..mergeFromBuffer(data, registry);
  factory DeviceStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DeviceStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeviceStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: DeviceStatus.$_createMessage)
    ..aOM<WifiStatus>(1, _omitFieldNames ? '' : 'wifiStatus',
        subBuilder: WifiStatus.$_createMessage)
    ..aOM<SetServerInfo>(2, _omitFieldNames ? '' : 'serverInfo',
        subBuilder: SetServerInfo.$_createMessage)
    ..aOM<SetVADThreshold>(3, _omitFieldNames ? '' : 'vadThreshold',
        subBuilder: SetVADThreshold.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'ledBrightness')
    ..aOM<StorageState>(5, _omitFieldNames ? '' : 'storageState',
        subBuilder: StorageState.$_createMessage)
    ..aE<SyncMode>(6, _omitFieldNames ? '' : 'syncMode',
        enumValues: SyncMode.values)
    ..aOM<DeviceRecordingStatus>(7, _omitFieldNames ? '' : 'recordingStatus',
        subBuilder: DeviceRecordingStatus.$_createMessage)
    ..aOB(8, _omitFieldNames ? '' : 'hasAllFields')
    ..aOM<BatteryStatus>(9, _omitFieldNames ? '' : 'batteryStatus',
        subBuilder: BatteryStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeviceStatus copyWith(void Function(DeviceStatus) updates) =>
      super.copyWith((message) => updates(message as DeviceStatus))
          as DeviceStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DeviceStatus() / DeviceStatus.new instead')
  static DeviceStatus create() => DeviceStatus._();
  static $pb.GeneratedMessage $_createMessage() => DeviceStatus._();
  @$core.override
  DeviceStatus createEmptyInstance() => DeviceStatus._();
  @$core.pragma('dart2js:noInline')
  static DeviceStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DeviceStatus>(
          DeviceStatus.$_createMessage);
  static DeviceStatus? _defaultInstance;

  @$pb.TagNumber(1)
  WifiStatus get wifiStatus => $_getN(0);
  @$pb.TagNumber(1)
  set wifiStatus(WifiStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasWifiStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearWifiStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  WifiStatus ensureWifiStatus() => $_ensure(0);

  @$pb.TagNumber(2)
  SetServerInfo get serverInfo => $_getN(1);
  @$pb.TagNumber(2)
  set serverInfo(SetServerInfo value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasServerInfo() => $_has(1);
  @$pb.TagNumber(2)
  void clearServerInfo() => $_clearField(2);
  @$pb.TagNumber(2)
  SetServerInfo ensureServerInfo() => $_ensure(1);

  @$pb.TagNumber(3)
  SetVADThreshold get vadThreshold => $_getN(2);
  @$pb.TagNumber(3)
  set vadThreshold(SetVADThreshold value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasVadThreshold() => $_has(2);
  @$pb.TagNumber(3)
  void clearVadThreshold() => $_clearField(3);
  @$pb.TagNumber(3)
  SetVADThreshold ensureVadThreshold() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.int get ledBrightness => $_getIZ(3);
  @$pb.TagNumber(4)
  set ledBrightness($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLedBrightness() => $_has(3);
  @$pb.TagNumber(4)
  void clearLedBrightness() => $_clearField(4);

  @$pb.TagNumber(5)
  StorageState get storageState => $_getN(4);
  @$pb.TagNumber(5)
  set storageState(StorageState value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasStorageState() => $_has(4);
  @$pb.TagNumber(5)
  void clearStorageState() => $_clearField(5);
  @$pb.TagNumber(5)
  StorageState ensureStorageState() => $_ensure(4);

  @$pb.TagNumber(6)
  SyncMode get syncMode => $_getN(5);
  @$pb.TagNumber(6)
  set syncMode(SyncMode value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasSyncMode() => $_has(5);
  @$pb.TagNumber(6)
  void clearSyncMode() => $_clearField(6);

  @$pb.TagNumber(7)
  DeviceRecordingStatus get recordingStatus => $_getN(6);
  @$pb.TagNumber(7)
  set recordingStatus(DeviceRecordingStatus value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasRecordingStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearRecordingStatus() => $_clearField(7);
  @$pb.TagNumber(7)
  DeviceRecordingStatus ensureRecordingStatus() => $_ensure(6);

  @$pb.TagNumber(8)
  $core.bool get hasAllFields => $_getBF(7);
  @$pb.TagNumber(8)
  set hasAllFields($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasHasAllFields() => $_has(7);
  @$pb.TagNumber(8)
  void clearHasAllFields() => $_clearField(8);

  @$pb.TagNumber(9)
  BatteryStatus get batteryStatus => $_getN(8);
  @$pb.TagNumber(9)
  set batteryStatus(BatteryStatus value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasBatteryStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearBatteryStatus() => $_clearField(9);
  @$pb.TagNumber(9)
  BatteryStatus ensureBatteryStatus() => $_ensure(8);
}

class BatteryStatus extends $pb.GeneratedMessage {
  factory BatteryStatus({
    BatteryState? state,
    $core.int? voltage,
    $core.int? current,
    $core.int? temperature,
    $core.int? soc,
    $core.int? capacity,
    $core.bool? overOperatingTemperature,
    $core.bool? underOperatingTemperature,
    UsbState? usbState,
  }) {
    final result = BatteryStatus._();
    if (state != null) result.state = state;
    if (voltage != null) result.voltage = voltage;
    if (current != null) result.current = current;
    if (temperature != null) result.temperature = temperature;
    if (soc != null) result.soc = soc;
    if (capacity != null) result.capacity = capacity;
    if (overOperatingTemperature != null)
      result.overOperatingTemperature = overOperatingTemperature;
    if (underOperatingTemperature != null)
      result.underOperatingTemperature = underOperatingTemperature;
    if (usbState != null) result.usbState = usbState;
    return result;
  }

  BatteryStatus._();

  factory BatteryStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BatteryStatus()..mergeFromBuffer(data, registry);
  factory BatteryStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BatteryStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BatteryStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: BatteryStatus.$_createMessage)
    ..aE<BatteryState>(1, _omitFieldNames ? '' : 'state',
        enumValues: BatteryState.values)
    ..aI(2, _omitFieldNames ? '' : 'voltage')
    ..aI(3, _omitFieldNames ? '' : 'current')
    ..aI(4, _omitFieldNames ? '' : 'temperature')
    ..aI(5, _omitFieldNames ? '' : 'soc')
    ..aI(6, _omitFieldNames ? '' : 'capacity')
    ..aOB(7, _omitFieldNames ? '' : 'overOperatingTemperature')
    ..aOB(8, _omitFieldNames ? '' : 'underOperatingTemperature')
    ..aE<UsbState>(9, _omitFieldNames ? '' : 'usbState',
        enumValues: UsbState.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BatteryStatus copyWith(void Function(BatteryStatus) updates) =>
      super.copyWith((message) => updates(message as BatteryStatus))
          as BatteryStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BatteryStatus() / BatteryStatus.new instead')
  static BatteryStatus create() => BatteryStatus._();
  static $pb.GeneratedMessage $_createMessage() => BatteryStatus._();
  @$core.override
  BatteryStatus createEmptyInstance() => BatteryStatus._();
  @$core.pragma('dart2js:noInline')
  static BatteryStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BatteryStatus>(
          BatteryStatus.$_createMessage);
  static BatteryStatus? _defaultInstance;

  @$pb.TagNumber(1)
  BatteryState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(BatteryState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get voltage => $_getIZ(1);
  @$pb.TagNumber(2)
  set voltage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVoltage() => $_has(1);
  @$pb.TagNumber(2)
  void clearVoltage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get current => $_getIZ(2);
  @$pb.TagNumber(3)
  set current($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCurrent() => $_has(2);
  @$pb.TagNumber(3)
  void clearCurrent() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get temperature => $_getIZ(3);
  @$pb.TagNumber(4)
  set temperature($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTemperature() => $_has(3);
  @$pb.TagNumber(4)
  void clearTemperature() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get soc => $_getIZ(4);
  @$pb.TagNumber(5)
  set soc($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSoc() => $_has(4);
  @$pb.TagNumber(5)
  void clearSoc() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get capacity => $_getIZ(5);
  @$pb.TagNumber(6)
  set capacity($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCapacity() => $_has(5);
  @$pb.TagNumber(6)
  void clearCapacity() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get overOperatingTemperature => $_getBF(6);
  @$pb.TagNumber(7)
  set overOperatingTemperature($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasOverOperatingTemperature() => $_has(6);
  @$pb.TagNumber(7)
  void clearOverOperatingTemperature() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get underOperatingTemperature => $_getBF(7);
  @$pb.TagNumber(8)
  set underOperatingTemperature($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasUnderOperatingTemperature() => $_has(7);
  @$pb.TagNumber(8)
  void clearUnderOperatingTemperature() => $_clearField(8);

  @$pb.TagNumber(9)
  UsbState get usbState => $_getN(8);
  @$pb.TagNumber(9)
  set usbState(UsbState value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasUsbState() => $_has(8);
  @$pb.TagNumber(9)
  void clearUsbState() => $_clearField(9);
}

class ButtonStatus extends $pb.GeneratedMessage {
  factory ButtonStatus({
    $core.bool? pressed,
  }) {
    final result = ButtonStatus._();
    if (pressed != null) result.pressed = pressed;
    return result;
  }

  ButtonStatus._();

  factory ButtonStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ButtonStatus()..mergeFromBuffer(data, registry);
  factory ButtonStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ButtonStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ButtonStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ButtonStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'pressed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ButtonStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ButtonStatus copyWith(void Function(ButtonStatus) updates) =>
      super.copyWith((message) => updates(message as ButtonStatus))
          as ButtonStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ButtonStatus() / ButtonStatus.new instead')
  static ButtonStatus create() => ButtonStatus._();
  static $pb.GeneratedMessage $_createMessage() => ButtonStatus._();
  @$core.override
  ButtonStatus createEmptyInstance() => ButtonStatus._();
  @$core.pragma('dart2js:noInline')
  static ButtonStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ButtonStatus>(
          ButtonStatus.$_createMessage);
  static ButtonStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get pressed => $_getBF(0);
  @$pb.TagNumber(1)
  set pressed($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPressed() => $_has(0);
  @$pb.TagNumber(1)
  void clearPressed() => $_clearField(1);
}

class RealTimeAudioDataResponse extends $pb.GeneratedMessage {
  factory RealTimeAudioDataResponse({
    $core.List<$core.int>? data,
    $fixnum.Int64? seq,
  }) {
    final result = RealTimeAudioDataResponse._();
    if (data != null) result.data = data;
    if (seq != null) result.seq = seq;
    return result;
  }

  RealTimeAudioDataResponse._();

  factory RealTimeAudioDataResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioDataResponse()..mergeFromBuffer(data, registry);
  factory RealTimeAudioDataResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioDataResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RealTimeAudioDataResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RealTimeAudioDataResponse.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aInt64(2, _omitFieldNames ? '' : 'seq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioDataResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioDataResponse copyWith(
          void Function(RealTimeAudioDataResponse) updates) =>
      super.copyWith((message) => updates(message as RealTimeAudioDataResponse))
          as RealTimeAudioDataResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RealTimeAudioDataResponse() / RealTimeAudioDataResponse.new instead')
  static RealTimeAudioDataResponse create() => RealTimeAudioDataResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      RealTimeAudioDataResponse._();
  @$core.override
  RealTimeAudioDataResponse createEmptyInstance() =>
      RealTimeAudioDataResponse._();
  @$core.pragma('dart2js:noInline')
  static RealTimeAudioDataResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RealTimeAudioDataResponse>(
          RealTimeAudioDataResponse.$_createMessage);
  static RealTimeAudioDataResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get seq => $_getI64(1);
  @$pb.TagNumber(2)
  set seq($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSeq() => $_has(1);
  @$pb.TagNumber(2)
  void clearSeq() => $_clearField(2);
}

class RealTimeAudioAckResponse extends $pb.GeneratedMessage {
  factory RealTimeAudioAckResponse({
    $fixnum.Int64? seq,
  }) {
    final result = RealTimeAudioAckResponse._();
    if (seq != null) result.seq = seq;
    return result;
  }

  RealTimeAudioAckResponse._();

  factory RealTimeAudioAckResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioAckResponse()..mergeFromBuffer(data, registry);
  factory RealTimeAudioAckResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RealTimeAudioAckResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RealTimeAudioAckResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RealTimeAudioAckResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'seq')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioAckResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RealTimeAudioAckResponse copyWith(
          void Function(RealTimeAudioAckResponse) updates) =>
      super.copyWith((message) => updates(message as RealTimeAudioAckResponse))
          as RealTimeAudioAckResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RealTimeAudioAckResponse() / RealTimeAudioAckResponse.new instead')
  static RealTimeAudioAckResponse create() => RealTimeAudioAckResponse._();
  static $pb.GeneratedMessage $_createMessage() => RealTimeAudioAckResponse._();
  @$core.override
  RealTimeAudioAckResponse createEmptyInstance() =>
      RealTimeAudioAckResponse._();
  @$core.pragma('dart2js:noInline')
  static RealTimeAudioAckResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RealTimeAudioAckResponse>(
          RealTimeAudioAckResponse.$_createMessage);
  static RealTimeAudioAckResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get seq => $_getI64(0);
  @$pb.TagNumber(1)
  set seq($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSeq() => $_has(0);
  @$pb.TagNumber(1)
  void clearSeq() => $_clearField(1);
}

class ResponseData extends $pb.GeneratedMessage {
  factory ResponseData({
    $core.int? requestId,
    $core.bool? success,
  }) {
    final result = ResponseData._();
    if (requestId != null) result.requestId = requestId;
    if (success != null) result.success = success;
    return result;
  }

  ResponseData._();

  factory ResponseData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResponseData()..mergeFromBuffer(data, registry);
  factory ResponseData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ResponseData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ResponseData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ResponseData.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'requestId')
    ..aOB(2, _omitFieldNames ? '' : 'success')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ResponseData copyWith(void Function(ResponseData) updates) =>
      super.copyWith((message) => updates(message as ResponseData))
          as ResponseData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ResponseData() / ResponseData.new instead')
  static ResponseData create() => ResponseData._();
  static $pb.GeneratedMessage $_createMessage() => ResponseData._();
  @$core.override
  ResponseData createEmptyInstance() => ResponseData._();
  @$core.pragma('dart2js:noInline')
  static ResponseData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ResponseData>(
          ResponseData.$_createMessage);
  static ResponseData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get requestId => $_getIZ(0);
  @$pb.TagNumber(1)
  set requestId($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRequestId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRequestId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get success => $_getBF(1);
  @$pb.TagNumber(2)
  set success($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSuccess() => $_has(1);
  @$pb.TagNumber(2)
  void clearSuccess() => $_clearField(2);
}

class FlashPage extends $pb.GeneratedMessage {
  factory FlashPage({
    $fixnum.Int64? absoluteTimestampMs,
    $fixnum.Int64? bootUptimeMs,
    $core.Iterable<Chunk>? chunks,
  }) {
    final result = FlashPage._();
    if (absoluteTimestampMs != null)
      result.absoluteTimestampMs = absoluteTimestampMs;
    if (bootUptimeMs != null) result.bootUptimeMs = bootUptimeMs;
    if (chunks != null) result.chunks.addAll(chunks);
    return result;
  }

  FlashPage._();

  factory FlashPage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FlashPage()..mergeFromBuffer(data, registry);
  factory FlashPage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FlashPage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FlashPage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: FlashPage.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'absoluteTimestampMs')
    ..aInt64(2, _omitFieldNames ? '' : 'bootUptimeMs')
    ..pPM<Chunk>(3, _omitFieldNames ? '' : 'chunks',
        subBuilder: Chunk.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FlashPage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FlashPage copyWith(void Function(FlashPage) updates) =>
      super.copyWith((message) => updates(message as FlashPage)) as FlashPage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FlashPage() / FlashPage.new instead')
  static FlashPage create() => FlashPage._();
  static $pb.GeneratedMessage $_createMessage() => FlashPage._();
  @$core.override
  FlashPage createEmptyInstance() => FlashPage._();
  @$core.pragma('dart2js:noInline')
  static FlashPage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FlashPage>(FlashPage.$_createMessage);
  static FlashPage? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get absoluteTimestampMs => $_getI64(0);
  @$pb.TagNumber(1)
  set absoluteTimestampMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAbsoluteTimestampMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearAbsoluteTimestampMs() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get bootUptimeMs => $_getI64(1);
  @$pb.TagNumber(2)
  set bootUptimeMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBootUptimeMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearBootUptimeMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Chunk> get chunks => $_getList(2);
}

/// Chunk is NOT a oneof - all fields are independent and can coexist.
class Chunk extends $pb.GeneratedMessage {
  factory Chunk({
    $core.int? timeOffsetMs,
    PendantAudioData? audioData,
    ButtonStatus? buttonStatus,
    WifiStatus? wifiStatus,
    BleStatus? bleStatus,
    BatteryStatus? batteryStatus,
    UsbStatus? usbStatus,
    ImuData? imuData,
    RecordingStatus? recordingStatus,
    LogOutput? logOutput,
    RuntimeStatus? runtimeStatus,
    StorageStatus? storageStatus,
    CpuStatus? cpuStatus,
  }) {
    final result = Chunk._();
    if (timeOffsetMs != null) result.timeOffsetMs = timeOffsetMs;
    if (audioData != null) result.audioData = audioData;
    if (buttonStatus != null) result.buttonStatus = buttonStatus;
    if (wifiStatus != null) result.wifiStatus = wifiStatus;
    if (bleStatus != null) result.bleStatus = bleStatus;
    if (batteryStatus != null) result.batteryStatus = batteryStatus;
    if (usbStatus != null) result.usbStatus = usbStatus;
    if (imuData != null) result.imuData = imuData;
    if (recordingStatus != null) result.recordingStatus = recordingStatus;
    if (logOutput != null) result.logOutput = logOutput;
    if (runtimeStatus != null) result.runtimeStatus = runtimeStatus;
    if (storageStatus != null) result.storageStatus = storageStatus;
    if (cpuStatus != null) result.cpuStatus = cpuStatus;
    return result;
  }

  Chunk._();

  factory Chunk.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Chunk()..mergeFromBuffer(data, registry);
  factory Chunk.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Chunk()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Chunk',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: Chunk.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'timeOffsetMs')
    ..aOM<PendantAudioData>(2, _omitFieldNames ? '' : 'audioData',
        subBuilder: PendantAudioData.$_createMessage)
    ..aOM<ButtonStatus>(3, _omitFieldNames ? '' : 'buttonStatus',
        subBuilder: ButtonStatus.$_createMessage)
    ..aOM<WifiStatus>(4, _omitFieldNames ? '' : 'wifiStatus',
        subBuilder: WifiStatus.$_createMessage)
    ..aOM<BleStatus>(5, _omitFieldNames ? '' : 'bleStatus',
        subBuilder: BleStatus.$_createMessage)
    ..aOM<BatteryStatus>(6, _omitFieldNames ? '' : 'batteryStatus',
        subBuilder: BatteryStatus.$_createMessage)
    ..aOM<UsbStatus>(7, _omitFieldNames ? '' : 'usbStatus',
        subBuilder: UsbStatus.$_createMessage)
    ..aOM<ImuData>(8, _omitFieldNames ? '' : 'imuData',
        subBuilder: ImuData.$_createMessage)
    ..aOM<RecordingStatus>(9, _omitFieldNames ? '' : 'recordingStatus',
        subBuilder: RecordingStatus.$_createMessage)
    ..aOM<LogOutput>(10, _omitFieldNames ? '' : 'logOutput',
        subBuilder: LogOutput.$_createMessage)
    ..aOM<RuntimeStatus>(11, _omitFieldNames ? '' : 'runtimeStatus',
        subBuilder: RuntimeStatus.$_createMessage)
    ..aOM<StorageStatus>(12, _omitFieldNames ? '' : 'storageStatus',
        subBuilder: StorageStatus.$_createMessage)
    ..aOM<CpuStatus>(13, _omitFieldNames ? '' : 'cpuStatus',
        subBuilder: CpuStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Chunk clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Chunk copyWith(void Function(Chunk) updates) =>
      super.copyWith((message) => updates(message as Chunk)) as Chunk;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Chunk() / Chunk.new instead')
  static Chunk create() => Chunk._();
  static $pb.GeneratedMessage $_createMessage() => Chunk._();
  @$core.override
  Chunk createEmptyInstance() => Chunk._();
  @$core.pragma('dart2js:noInline')
  static Chunk getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Chunk>(Chunk.$_createMessage);
  static Chunk? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get timeOffsetMs => $_getIZ(0);
  @$pb.TagNumber(1)
  set timeOffsetMs($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimeOffsetMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimeOffsetMs() => $_clearField(1);

  @$pb.TagNumber(2)
  PendantAudioData get audioData => $_getN(1);
  @$pb.TagNumber(2)
  set audioData(PendantAudioData value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasAudioData() => $_has(1);
  @$pb.TagNumber(2)
  void clearAudioData() => $_clearField(2);
  @$pb.TagNumber(2)
  PendantAudioData ensureAudioData() => $_ensure(1);

  @$pb.TagNumber(3)
  ButtonStatus get buttonStatus => $_getN(2);
  @$pb.TagNumber(3)
  set buttonStatus(ButtonStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasButtonStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearButtonStatus() => $_clearField(3);
  @$pb.TagNumber(3)
  ButtonStatus ensureButtonStatus() => $_ensure(2);

  @$pb.TagNumber(4)
  WifiStatus get wifiStatus => $_getN(3);
  @$pb.TagNumber(4)
  set wifiStatus(WifiStatus value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasWifiStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearWifiStatus() => $_clearField(4);
  @$pb.TagNumber(4)
  WifiStatus ensureWifiStatus() => $_ensure(3);

  @$pb.TagNumber(5)
  BleStatus get bleStatus => $_getN(4);
  @$pb.TagNumber(5)
  set bleStatus(BleStatus value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasBleStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearBleStatus() => $_clearField(5);
  @$pb.TagNumber(5)
  BleStatus ensureBleStatus() => $_ensure(4);

  @$pb.TagNumber(6)
  BatteryStatus get batteryStatus => $_getN(5);
  @$pb.TagNumber(6)
  set batteryStatus(BatteryStatus value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasBatteryStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearBatteryStatus() => $_clearField(6);
  @$pb.TagNumber(6)
  BatteryStatus ensureBatteryStatus() => $_ensure(5);

  @$pb.TagNumber(7)
  UsbStatus get usbStatus => $_getN(6);
  @$pb.TagNumber(7)
  set usbStatus(UsbStatus value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasUsbStatus() => $_has(6);
  @$pb.TagNumber(7)
  void clearUsbStatus() => $_clearField(7);
  @$pb.TagNumber(7)
  UsbStatus ensureUsbStatus() => $_ensure(6);

  @$pb.TagNumber(8)
  ImuData get imuData => $_getN(7);
  @$pb.TagNumber(8)
  set imuData(ImuData value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasImuData() => $_has(7);
  @$pb.TagNumber(8)
  void clearImuData() => $_clearField(8);
  @$pb.TagNumber(8)
  ImuData ensureImuData() => $_ensure(7);

  @$pb.TagNumber(9)
  RecordingStatus get recordingStatus => $_getN(8);
  @$pb.TagNumber(9)
  set recordingStatus(RecordingStatus value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasRecordingStatus() => $_has(8);
  @$pb.TagNumber(9)
  void clearRecordingStatus() => $_clearField(9);
  @$pb.TagNumber(9)
  RecordingStatus ensureRecordingStatus() => $_ensure(8);

  @$pb.TagNumber(10)
  LogOutput get logOutput => $_getN(9);
  @$pb.TagNumber(10)
  set logOutput(LogOutput value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasLogOutput() => $_has(9);
  @$pb.TagNumber(10)
  void clearLogOutput() => $_clearField(10);
  @$pb.TagNumber(10)
  LogOutput ensureLogOutput() => $_ensure(9);

  @$pb.TagNumber(11)
  RuntimeStatus get runtimeStatus => $_getN(10);
  @$pb.TagNumber(11)
  set runtimeStatus(RuntimeStatus value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasRuntimeStatus() => $_has(10);
  @$pb.TagNumber(11)
  void clearRuntimeStatus() => $_clearField(11);
  @$pb.TagNumber(11)
  RuntimeStatus ensureRuntimeStatus() => $_ensure(10);

  @$pb.TagNumber(12)
  StorageStatus get storageStatus => $_getN(11);
  @$pb.TagNumber(12)
  set storageStatus(StorageStatus value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasStorageStatus() => $_has(11);
  @$pb.TagNumber(12)
  void clearStorageStatus() => $_clearField(12);
  @$pb.TagNumber(12)
  StorageStatus ensureStorageStatus() => $_ensure(11);

  @$pb.TagNumber(13)
  CpuStatus get cpuStatus => $_getN(12);
  @$pb.TagNumber(13)
  set cpuStatus(CpuStatus value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasCpuStatus() => $_has(12);
  @$pb.TagNumber(13)
  void clearCpuStatus() => $_clearField(13);
  @$pb.TagNumber(13)
  CpuStatus ensureCpuStatus() => $_ensure(12);
}

class WifiStatus extends $pb.GeneratedMessage {
  factory WifiStatus({
    $core.bool? connected,
    $core.String? ssid,
    $core.int? rssi,
  }) {
    final result = WifiStatus._();
    if (connected != null) result.connected = connected;
    if (ssid != null) result.ssid = ssid;
    if (rssi != null) result.rssi = rssi;
    return result;
  }

  WifiStatus._();

  factory WifiStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WifiStatus()..mergeFromBuffer(data, registry);
  factory WifiStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WifiStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WifiStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: WifiStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'connected')
    ..aOS(2, _omitFieldNames ? '' : 'ssid')
    ..aI(3, _omitFieldNames ? '' : 'rssi')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WifiStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WifiStatus copyWith(void Function(WifiStatus) updates) =>
      super.copyWith((message) => updates(message as WifiStatus)) as WifiStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WifiStatus() / WifiStatus.new instead')
  static WifiStatus create() => WifiStatus._();
  static $pb.GeneratedMessage $_createMessage() => WifiStatus._();
  @$core.override
  WifiStatus createEmptyInstance() => WifiStatus._();
  @$core.pragma('dart2js:noInline')
  static WifiStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WifiStatus>(WifiStatus.$_createMessage);
  static WifiStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get connected => $_getBF(0);
  @$pb.TagNumber(1)
  set connected($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConnected() => $_has(0);
  @$pb.TagNumber(1)
  void clearConnected() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get ssid => $_getSZ(1);
  @$pb.TagNumber(2)
  set ssid($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSsid() => $_has(1);
  @$pb.TagNumber(2)
  void clearSsid() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get rssi => $_getIZ(2);
  @$pb.TagNumber(3)
  set rssi($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRssi() => $_has(2);
  @$pb.TagNumber(3)
  void clearRssi() => $_clearField(3);
}

class BleStatus extends $pb.GeneratedMessage {
  factory BleStatus({
    $core.bool? connected,
    $core.int? mtu,
  }) {
    final result = BleStatus._();
    if (connected != null) result.connected = connected;
    if (mtu != null) result.mtu = mtu;
    return result;
  }

  BleStatus._();

  factory BleStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BleStatus()..mergeFromBuffer(data, registry);
  factory BleStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BleStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BleStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: BleStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'connected')
    ..aI(2, _omitFieldNames ? '' : 'mtu')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BleStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BleStatus copyWith(void Function(BleStatus) updates) =>
      super.copyWith((message) => updates(message as BleStatus)) as BleStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BleStatus() / BleStatus.new instead')
  static BleStatus create() => BleStatus._();
  static $pb.GeneratedMessage $_createMessage() => BleStatus._();
  @$core.override
  BleStatus createEmptyInstance() => BleStatus._();
  @$core.pragma('dart2js:noInline')
  static BleStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BleStatus>(BleStatus.$_createMessage);
  static BleStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get connected => $_getBF(0);
  @$pb.TagNumber(1)
  set connected($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConnected() => $_has(0);
  @$pb.TagNumber(1)
  void clearConnected() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get mtu => $_getIZ(1);
  @$pb.TagNumber(2)
  set mtu($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMtu() => $_has(1);
  @$pb.TagNumber(2)
  void clearMtu() => $_clearField(2);
}

class UsbStatus extends $pb.GeneratedMessage {
  factory UsbStatus({
    $core.bool? connected,
  }) {
    final result = UsbStatus._();
    if (connected != null) result.connected = connected;
    return result;
  }

  UsbStatus._();

  factory UsbStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsbStatus()..mergeFromBuffer(data, registry);
  factory UsbStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UsbStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UsbStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: UsbStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'connected')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsbStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UsbStatus copyWith(void Function(UsbStatus) updates) =>
      super.copyWith((message) => updates(message as UsbStatus)) as UsbStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UsbStatus() / UsbStatus.new instead')
  static UsbStatus create() => UsbStatus._();
  static $pb.GeneratedMessage $_createMessage() => UsbStatus._();
  @$core.override
  UsbStatus createEmptyInstance() => UsbStatus._();
  @$core.pragma('dart2js:noInline')
  static UsbStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UsbStatus>(UsbStatus.$_createMessage);
  static UsbStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get connected => $_getBF(0);
  @$pb.TagNumber(1)
  set connected($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConnected() => $_has(0);
  @$pb.TagNumber(1)
  void clearConnected() => $_clearField(1);
}

class RecordingStatus extends $pb.GeneratedMessage {
  factory RecordingStatus({
    $core.bool? isRecording,
  }) {
    final result = RecordingStatus._();
    if (isRecording != null) result.isRecording = isRecording;
    return result;
  }

  RecordingStatus._();

  factory RecordingStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordingStatus()..mergeFromBuffer(data, registry);
  factory RecordingStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RecordingStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecordingStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RecordingStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'isRecording')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordingStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecordingStatus copyWith(void Function(RecordingStatus) updates) =>
      super.copyWith((message) => updates(message as RecordingStatus))
          as RecordingStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RecordingStatus() / RecordingStatus.new instead')
  static RecordingStatus create() => RecordingStatus._();
  static $pb.GeneratedMessage $_createMessage() => RecordingStatus._();
  @$core.override
  RecordingStatus createEmptyInstance() => RecordingStatus._();
  @$core.pragma('dart2js:noInline')
  static RecordingStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RecordingStatus>(
          RecordingStatus.$_createMessage);
  static RecordingStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get isRecording => $_getBF(0);
  @$pb.TagNumber(1)
  set isRecording($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIsRecording() => $_has(0);
  @$pb.TagNumber(1)
  void clearIsRecording() => $_clearField(1);
}

class StorageStatus extends $pb.GeneratedMessage {
  factory StorageStatus({
    $core.int? usedPercent,
    $fixnum.Int64? usedBytes,
    $fixnum.Int64? totalBytes,
  }) {
    final result = StorageStatus._();
    if (usedPercent != null) result.usedPercent = usedPercent;
    if (usedBytes != null) result.usedBytes = usedBytes;
    if (totalBytes != null) result.totalBytes = totalBytes;
    return result;
  }

  StorageStatus._();

  factory StorageStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageStatus()..mergeFromBuffer(data, registry);
  factory StorageStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StorageStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StorageStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: StorageStatus.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'usedPercent')
    ..aInt64(2, _omitFieldNames ? '' : 'usedBytes')
    ..aInt64(3, _omitFieldNames ? '' : 'totalBytes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StorageStatus copyWith(void Function(StorageStatus) updates) =>
      super.copyWith((message) => updates(message as StorageStatus))
          as StorageStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StorageStatus() / StorageStatus.new instead')
  static StorageStatus create() => StorageStatus._();
  static $pb.GeneratedMessage $_createMessage() => StorageStatus._();
  @$core.override
  StorageStatus createEmptyInstance() => StorageStatus._();
  @$core.pragma('dart2js:noInline')
  static StorageStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StorageStatus>(
          StorageStatus.$_createMessage);
  static StorageStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get usedPercent => $_getIZ(0);
  @$pb.TagNumber(1)
  set usedPercent($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsedPercent() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsedPercent() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get usedBytes => $_getI64(1);
  @$pb.TagNumber(2)
  set usedBytes($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsedBytes() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsedBytes() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get totalBytes => $_getI64(2);
  @$pb.TagNumber(3)
  set totalBytes($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalBytes() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalBytes() => $_clearField(3);
}

class CpuStatus extends $pb.GeneratedMessage {
  factory CpuStatus({
    $core.int? usagePercent,
    $core.int? temperature,
  }) {
    final result = CpuStatus._();
    if (usagePercent != null) result.usagePercent = usagePercent;
    if (temperature != null) result.temperature = temperature;
    return result;
  }

  CpuStatus._();

  factory CpuStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CpuStatus()..mergeFromBuffer(data, registry);
  factory CpuStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CpuStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CpuStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: CpuStatus.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'usagePercent')
    ..aI(2, _omitFieldNames ? '' : 'temperature')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CpuStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CpuStatus copyWith(void Function(CpuStatus) updates) =>
      super.copyWith((message) => updates(message as CpuStatus)) as CpuStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CpuStatus() / CpuStatus.new instead')
  static CpuStatus create() => CpuStatus._();
  static $pb.GeneratedMessage $_createMessage() => CpuStatus._();
  @$core.override
  CpuStatus createEmptyInstance() => CpuStatus._();
  @$core.pragma('dart2js:noInline')
  static CpuStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CpuStatus>(CpuStatus.$_createMessage);
  static CpuStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get usagePercent => $_getIZ(0);
  @$pb.TagNumber(1)
  set usagePercent($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsagePercent() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsagePercent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get temperature => $_getIZ(1);
  @$pb.TagNumber(2)
  set temperature($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTemperature() => $_has(1);
  @$pb.TagNumber(2)
  void clearTemperature() => $_clearField(2);
}

class PendantAudioData extends $pb.GeneratedMessage {
  factory PendantAudioData({
    $core.List<$core.int>? pcmOmniMicData,
    $core.List<$core.int>? pcmDirectionalMicData,
    $core.List<$core.int>? pcmBeamformingData,
    $core.List<$core.int>? codecBeamformingData,
    $core.List<$core.int>? codecManualBeamformingData,
    $core.List<$core.int>? reserved1,
    $core.List<$core.int>? pcmManualBeamformingData,
    $core.bool? didStartRecording,
    $core.bool? didStopRecording,
    CodecType? codecType,
    $core.int? numFrames,
    $core.int? degreeOfArrival,
    EncryptedBytes? encryptedCodecBeamformingData,
  }) {
    final result = PendantAudioData._();
    if (pcmOmniMicData != null) result.pcmOmniMicData = pcmOmniMicData;
    if (pcmDirectionalMicData != null)
      result.pcmDirectionalMicData = pcmDirectionalMicData;
    if (pcmBeamformingData != null)
      result.pcmBeamformingData = pcmBeamformingData;
    if (codecBeamformingData != null)
      result.codecBeamformingData = codecBeamformingData;
    if (codecManualBeamformingData != null)
      result.codecManualBeamformingData = codecManualBeamformingData;
    if (reserved1 != null) result.reserved1 = reserved1;
    if (pcmManualBeamformingData != null)
      result.pcmManualBeamformingData = pcmManualBeamformingData;
    if (didStartRecording != null) result.didStartRecording = didStartRecording;
    if (didStopRecording != null) result.didStopRecording = didStopRecording;
    if (codecType != null) result.codecType = codecType;
    if (numFrames != null) result.numFrames = numFrames;
    if (degreeOfArrival != null) result.degreeOfArrival = degreeOfArrival;
    if (encryptedCodecBeamformingData != null)
      result.encryptedCodecBeamformingData = encryptedCodecBeamformingData;
    return result;
  }

  PendantAudioData._();

  factory PendantAudioData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendantAudioData()..mergeFromBuffer(data, registry);
  factory PendantAudioData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PendantAudioData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PendantAudioData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: PendantAudioData.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'pcmOmniMicData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'pcmDirectionalMicData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'pcmBeamformingData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'codecBeamformingData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(5,
        _omitFieldNames ? '' : 'codecManualBeamformingData', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        6, _omitFieldNames ? '' : 'reserved1', $pb.PbFieldType.OY,
        protoName: 'reserved_1')
    ..a<$core.List<$core.int>>(7,
        _omitFieldNames ? '' : 'pcmManualBeamformingData', $pb.PbFieldType.OY)
    ..aOB(8, _omitFieldNames ? '' : 'didStartRecording')
    ..aOB(9, _omitFieldNames ? '' : 'didStopRecording')
    ..aE<CodecType>(10, _omitFieldNames ? '' : 'codecType',
        enumValues: CodecType.values)
    ..aI(11, _omitFieldNames ? '' : 'numFrames')
    ..aI(12, _omitFieldNames ? '' : 'degreeOfArrival')
    ..aOM<EncryptedBytes>(
        13, _omitFieldNames ? '' : 'encryptedCodecBeamformingData',
        subBuilder: EncryptedBytes.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendantAudioData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PendantAudioData copyWith(void Function(PendantAudioData) updates) =>
      super.copyWith((message) => updates(message as PendantAudioData))
          as PendantAudioData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PendantAudioData() / PendantAudioData.new instead')
  static PendantAudioData create() => PendantAudioData._();
  static $pb.GeneratedMessage $_createMessage() => PendantAudioData._();
  @$core.override
  PendantAudioData createEmptyInstance() => PendantAudioData._();
  @$core.pragma('dart2js:noInline')
  static PendantAudioData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PendantAudioData>(
          PendantAudioData.$_createMessage);
  static PendantAudioData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get pcmOmniMicData => $_getN(0);
  @$pb.TagNumber(1)
  set pcmOmniMicData($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPcmOmniMicData() => $_has(0);
  @$pb.TagNumber(1)
  void clearPcmOmniMicData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get pcmDirectionalMicData => $_getN(1);
  @$pb.TagNumber(2)
  set pcmDirectionalMicData($core.List<$core.int> value) =>
      $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPcmDirectionalMicData() => $_has(1);
  @$pb.TagNumber(2)
  void clearPcmDirectionalMicData() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get pcmBeamformingData => $_getN(2);
  @$pb.TagNumber(3)
  set pcmBeamformingData($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPcmBeamformingData() => $_has(2);
  @$pb.TagNumber(3)
  void clearPcmBeamformingData() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.List<$core.int> get codecBeamformingData => $_getN(3);
  @$pb.TagNumber(4)
  set codecBeamformingData($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCodecBeamformingData() => $_has(3);
  @$pb.TagNumber(4)
  void clearCodecBeamformingData() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.List<$core.int> get codecManualBeamformingData => $_getN(4);
  @$pb.TagNumber(5)
  set codecManualBeamformingData($core.List<$core.int> value) =>
      $_setBytes(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCodecManualBeamformingData() => $_has(4);
  @$pb.TagNumber(5)
  void clearCodecManualBeamformingData() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.List<$core.int> get reserved1 => $_getN(5);
  @$pb.TagNumber(6)
  set reserved1($core.List<$core.int> value) => $_setBytes(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReserved1() => $_has(5);
  @$pb.TagNumber(6)
  void clearReserved1() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.List<$core.int> get pcmManualBeamformingData => $_getN(6);
  @$pb.TagNumber(7)
  set pcmManualBeamformingData($core.List<$core.int> value) =>
      $_setBytes(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPcmManualBeamformingData() => $_has(6);
  @$pb.TagNumber(7)
  void clearPcmManualBeamformingData() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get didStartRecording => $_getBF(7);
  @$pb.TagNumber(8)
  set didStartRecording($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDidStartRecording() => $_has(7);
  @$pb.TagNumber(8)
  void clearDidStartRecording() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get didStopRecording => $_getBF(8);
  @$pb.TagNumber(9)
  set didStopRecording($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDidStopRecording() => $_has(8);
  @$pb.TagNumber(9)
  void clearDidStopRecording() => $_clearField(9);

  @$pb.TagNumber(10)
  CodecType get codecType => $_getN(9);
  @$pb.TagNumber(10)
  set codecType(CodecType value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasCodecType() => $_has(9);
  @$pb.TagNumber(10)
  void clearCodecType() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get numFrames => $_getIZ(10);
  @$pb.TagNumber(11)
  set numFrames($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasNumFrames() => $_has(10);
  @$pb.TagNumber(11)
  void clearNumFrames() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get degreeOfArrival => $_getIZ(11);
  @$pb.TagNumber(12)
  set degreeOfArrival($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasDegreeOfArrival() => $_has(11);
  @$pb.TagNumber(12)
  void clearDegreeOfArrival() => $_clearField(12);

  @$pb.TagNumber(13)
  EncryptedBytes get encryptedCodecBeamformingData => $_getN(12);
  @$pb.TagNumber(13)
  set encryptedCodecBeamformingData(EncryptedBytes value) =>
      $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasEncryptedCodecBeamformingData() => $_has(12);
  @$pb.TagNumber(13)
  void clearEncryptedCodecBeamformingData() => $_clearField(13);
  @$pb.TagNumber(13)
  EncryptedBytes ensureEncryptedCodecBeamformingData() => $_ensure(12);
}

class EncryptedBytes extends $pb.GeneratedMessage {
  factory EncryptedBytes({
    $core.List<$core.int>? ciphertext,
    $core.List<$core.int>? nonce,
    $core.List<$core.int>? tag,
  }) {
    final result = EncryptedBytes._();
    if (ciphertext != null) result.ciphertext = ciphertext;
    if (nonce != null) result.nonce = nonce;
    if (tag != null) result.tag = tag;
    return result;
  }

  EncryptedBytes._();

  factory EncryptedBytes.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EncryptedBytes()..mergeFromBuffer(data, registry);
  factory EncryptedBytes.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EncryptedBytes()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EncryptedBytes',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: EncryptedBytes.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'ciphertext', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'nonce', $pb.PbFieldType.OY)
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'tag', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EncryptedBytes clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EncryptedBytes copyWith(void Function(EncryptedBytes) updates) =>
      super.copyWith((message) => updates(message as EncryptedBytes))
          as EncryptedBytes;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EncryptedBytes() / EncryptedBytes.new instead')
  static EncryptedBytes create() => EncryptedBytes._();
  static $pb.GeneratedMessage $_createMessage() => EncryptedBytes._();
  @$core.override
  EncryptedBytes createEmptyInstance() => EncryptedBytes._();
  @$core.pragma('dart2js:noInline')
  static EncryptedBytes getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EncryptedBytes>(
          EncryptedBytes.$_createMessage);
  static EncryptedBytes? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get ciphertext => $_getN(0);
  @$pb.TagNumber(1)
  set ciphertext($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCiphertext() => $_has(0);
  @$pb.TagNumber(1)
  void clearCiphertext() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get nonce => $_getN(1);
  @$pb.TagNumber(2)
  set nonce($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNonce() => $_has(1);
  @$pb.TagNumber(2)
  void clearNonce() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get tag => $_getN(2);
  @$pb.TagNumber(3)
  set tag($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTag() => $_has(2);
  @$pb.TagNumber(3)
  void clearTag() => $_clearField(3);
}

class RuntimeStatus extends $pb.GeneratedMessage {
  factory RuntimeStatus({
    $core.int? cpuUsage,
    $core.int? memoryUsage,
  }) {
    final result = RuntimeStatus._();
    if (cpuUsage != null) result.cpuUsage = cpuUsage;
    if (memoryUsage != null) result.memoryUsage = memoryUsage;
    return result;
  }

  RuntimeStatus._();

  factory RuntimeStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuntimeStatus()..mergeFromBuffer(data, registry);
  factory RuntimeStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RuntimeStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RuntimeStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: RuntimeStatus.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'cpuUsage')
    ..aI(2, _omitFieldNames ? '' : 'memoryUsage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuntimeStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RuntimeStatus copyWith(void Function(RuntimeStatus) updates) =>
      super.copyWith((message) => updates(message as RuntimeStatus))
          as RuntimeStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RuntimeStatus() / RuntimeStatus.new instead')
  static RuntimeStatus create() => RuntimeStatus._();
  static $pb.GeneratedMessage $_createMessage() => RuntimeStatus._();
  @$core.override
  RuntimeStatus createEmptyInstance() => RuntimeStatus._();
  @$core.pragma('dart2js:noInline')
  static RuntimeStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RuntimeStatus>(
          RuntimeStatus.$_createMessage);
  static RuntimeStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get cpuUsage => $_getIZ(0);
  @$pb.TagNumber(1)
  set cpuUsage($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCpuUsage() => $_has(0);
  @$pb.TagNumber(1)
  void clearCpuUsage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get memoryUsage => $_getIZ(1);
  @$pb.TagNumber(2)
  set memoryUsage($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMemoryUsage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMemoryUsage() => $_clearField(2);
}

class LogOutput extends $pb.GeneratedMessage {
  factory LogOutput({
    $core.String? message,
    $core.int? level,
  }) {
    final result = LogOutput._();
    if (message != null) result.message = message;
    if (level != null) result.level = level;
    return result;
  }

  LogOutput._();

  factory LogOutput.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogOutput()..mergeFromBuffer(data, registry);
  factory LogOutput.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LogOutput()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LogOutput',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: LogOutput.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'message')
    ..aI(2, _omitFieldNames ? '' : 'level')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogOutput clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LogOutput copyWith(void Function(LogOutput) updates) =>
      super.copyWith((message) => updates(message as LogOutput)) as LogOutput;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LogOutput() / LogOutput.new instead')
  static LogOutput create() => LogOutput._();
  static $pb.GeneratedMessage $_createMessage() => LogOutput._();
  @$core.override
  LogOutput createEmptyInstance() => LogOutput._();
  @$core.pragma('dart2js:noInline')
  static LogOutput getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LogOutput>(LogOutput.$_createMessage);
  static LogOutput? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get message => $_getSZ(0);
  @$pb.TagNumber(1)
  set message($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get level => $_getIZ(1);
  @$pb.TagNumber(2)
  set level($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLevel() => $_has(1);
  @$pb.TagNumber(2)
  void clearLevel() => $_clearField(2);
}

class ImuData extends $pb.GeneratedMessage {
  factory ImuData({
    $core.Iterable<ImuReading>? readings,
  }) {
    final result = ImuData._();
    if (readings != null) result.readings.addAll(readings);
    return result;
  }

  ImuData._();

  factory ImuData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImuData()..mergeFromBuffer(data, registry);
  factory ImuData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImuData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImuData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ImuData.$_createMessage)
    ..pPM<ImuReading>(1, _omitFieldNames ? '' : 'readings',
        subBuilder: ImuReading.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImuData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImuData copyWith(void Function(ImuData) updates) =>
      super.copyWith((message) => updates(message as ImuData)) as ImuData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImuData() / ImuData.new instead')
  static ImuData create() => ImuData._();
  static $pb.GeneratedMessage $_createMessage() => ImuData._();
  @$core.override
  ImuData createEmptyInstance() => ImuData._();
  @$core.pragma('dart2js:noInline')
  static ImuData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImuData>(ImuData.$_createMessage);
  static ImuData? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ImuReading> get readings => $_getList(0);
}

class ImuReading extends $pb.GeneratedMessage {
  factory ImuReading({
    $core.double? accelX,
    $core.double? accelY,
    $core.double? accelZ,
    $core.double? gyroX,
    $core.double? gyroY,
    $core.double? gyroZ,
  }) {
    final result = ImuReading._();
    if (accelX != null) result.accelX = accelX;
    if (accelY != null) result.accelY = accelY;
    if (accelZ != null) result.accelZ = accelZ;
    if (gyroX != null) result.gyroX = gyroX;
    if (gyroY != null) result.gyroY = gyroY;
    if (gyroZ != null) result.gyroZ = gyroZ;
    return result;
  }

  ImuReading._();

  factory ImuReading.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImuReading()..mergeFromBuffer(data, registry);
  factory ImuReading.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ImuReading()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ImuReading',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'pendant'),
      createEmptyInstance: ImuReading.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'accelX', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'accelY', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'accelZ', fieldType: $pb.PbFieldType.OF)
    ..aD(4, _omitFieldNames ? '' : 'gyroX', fieldType: $pb.PbFieldType.OF)
    ..aD(5, _omitFieldNames ? '' : 'gyroY', fieldType: $pb.PbFieldType.OF)
    ..aD(6, _omitFieldNames ? '' : 'gyroZ', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImuReading clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ImuReading copyWith(void Function(ImuReading) updates) =>
      super.copyWith((message) => updates(message as ImuReading)) as ImuReading;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ImuReading() / ImuReading.new instead')
  static ImuReading create() => ImuReading._();
  static $pb.GeneratedMessage $_createMessage() => ImuReading._();
  @$core.override
  ImuReading createEmptyInstance() => ImuReading._();
  @$core.pragma('dart2js:noInline')
  static ImuReading getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ImuReading>(ImuReading.$_createMessage);
  static ImuReading? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get accelX => $_getN(0);
  @$pb.TagNumber(1)
  set accelX($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAccelX() => $_has(0);
  @$pb.TagNumber(1)
  void clearAccelX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get accelY => $_getN(1);
  @$pb.TagNumber(2)
  set accelY($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAccelY() => $_has(1);
  @$pb.TagNumber(2)
  void clearAccelY() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get accelZ => $_getN(2);
  @$pb.TagNumber(3)
  set accelZ($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAccelZ() => $_has(2);
  @$pb.TagNumber(3)
  void clearAccelZ() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get gyroX => $_getN(3);
  @$pb.TagNumber(4)
  set gyroX($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGyroX() => $_has(3);
  @$pb.TagNumber(4)
  void clearGyroX() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get gyroY => $_getN(4);
  @$pb.TagNumber(5)
  set gyroY($core.double value) => $_setFloat(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGyroY() => $_has(4);
  @$pb.TagNumber(5)
  void clearGyroY() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get gyroZ => $_getN(5);
  @$pb.TagNumber(6)
  set gyroZ($core.double value) => $_setFloat(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGyroZ() => $_has(5);
  @$pb.TagNumber(6)
  void clearGyroZ() => $_clearField(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
