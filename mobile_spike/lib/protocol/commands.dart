import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';

import '../gen/pendant.pb.dart';
import 'envelope.dart';

/// SAFETY (CLAUDE.md Section 4 / mobile/CLAUDE.md): these are the ONLY
/// commands this app may ever send to the Pendant. Same list as
/// `ALLOWED_COMMANDS` in pendant/protocol.py. Do not add reset, erase,
/// rekey, firmware or pairing commands, ever.
const Set<String> allowedCommands = {
  'get_device_info',
  'get_device_status',
  'set_current_time',
  'download_flash_pages',
};

/// Builds wire-ready command messages. Refuses anything outside
/// [allowedCommands] with an [ArgumentError].
class CommandBuilder {
  int _messageIndex = 0;

  /// Builds an enveloped command.
  ///
  /// [timestampMs] only applies to `set_current_time` (defaults to now).
  /// `download_flash_pages` is ALWAYS batch mode, never real-time: there is
  /// deliberately no parameter to change that.
  Uint8List create(String cmdType, {int? timestampMs}) {
    if (!allowedCommands.contains(cmdType)) {
      throw ArgumentError(
        'Refusing to build command "$cmdType": not in the allowed, read-safe '
        'command set ${allowedCommands.toList()..sort()}. '
        'See CLAUDE.md Hard Safety Rules.',
      );
    }

    final cmd = ServerCommandMsg()
      ..requestData = RequestData(requestId: _messageIndex + 1);

    switch (cmdType) {
      case 'get_device_info':
        cmd.getDeviceInfo = GetDeviceInfo();
      case 'get_device_status':
        cmd.getDeviceStatus = GetDeviceStatus();
      case 'set_current_time':
        cmd.setCurrentTime = SetCurrentTime(
          timestampMs: Int64(timestampMs ?? DateTime.now().millisecondsSinceEpoch),
        );
      case 'download_flash_pages':
        // real_time_mode_enabled is left unset (false) on purpose: there is
        // no way to ask for real-time mode, and unset matches the Mac tool's
        // bytes exactly.
        cmd.downloadFlashPages = DownloadFlashPages(batchModeEnabled: true);
      default:
        // Unreachable while allowedCommands and this switch stay in sync.
        throw StateError('allowedCommands and CommandBuilder are out of sync');
    }

    final wire = buildEnvelope(index: _messageIndex, payload: cmd.writeToBuffer());
    _messageIndex++;
    return wire;
  }
}
