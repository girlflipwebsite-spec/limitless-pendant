import 'package:material_ui/material_ui.dart';

import '../app/spike_controller.dart';
import 'common.dart';
import 'log_screen.dart';

/// Everything about the device itself, in plain words.
class PendantScreen extends StatelessWidget {
  const PendantScreen({super.key, required this.controller});
  final SpikeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final last = c.lastSyncAt;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const Text('Pendant', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                const Text('Your Pendant · Bluetooth', style: TextStyle(color: kMuted)),
                const SizedBox(height: 14),
                card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.status, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    last == null ? 'Not synced yet since you opened the app.' : 'Last sync ${agoLabel(last)}',
                    style: const TextStyle(color: kMuted),
                  ),
                  if (c.lastResult.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(c.lastResult),
                  ],
                ])),
                const SizedBox(height: 10),
                card(Text(
                  c.pending.count == 0
                      ? 'Nothing is waiting to upload.'
                      : '${c.pending.count} recording(s) saved on this phone, waiting to upload.',
                  style: const TextStyle(color: kMuted),
                )),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: kWarnBg, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'This app only reads from your Pendant. It never erases anything on it. '
                    'Freeing space on the Pendant is done by the Mac app, and only after recordings are safely backed up.',
                    style: TextStyle(color: kWarnInk, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
                if (c.busy) const Padding(padding: EdgeInsets.only(bottom: 12), child: LinearProgressIndicator()),
                PrimaryButton(
                  label: c.busy ? 'Working...' : 'Sync now',
                  onPressed: c.busy ? null : c.syncAndUpload,
                ),
                const SizedBox(height: 10),
                card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Auto sync'),
                    subtitle: Text('Every ${c.settings.syncEveryMin} min while the app is open'),
                    value: c.settings.autoSync,
                    activeThumbColor: kAccent,
                    onChanged: (v) {
                      c.settings.autoSync = v;
                      c.saveSettings();
                    },
                  ),
                ]), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4)),
                const SizedBox(height: 10),
                card(const Text(
                  'Tips: keep this app open (not swiped away) and the Pendant close to the phone. '
                  'If sync cannot find it, tap the Pendant once. Only one device can talk to the Pendant at a time, '
                  'so if the Mac is syncing, the phone waits.',
                  style: TextStyle(color: kMuted, fontSize: 13),
                )),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => LogScreen(controller: c))),
                  child: const Text('For the developer: technical log'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
