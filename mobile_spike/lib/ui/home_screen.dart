import 'package:material_ui/material_ui.dart';

import '../app/spike_controller.dart';
import 'log_screen.dart';
import 'settings_screen.dart';

const _accent = Color(0xFF0F766E);
const _bg = Color(0xFFF6F6F3);
const _border = Color(0xFFE4E4DE);
const _muted = Color(0xFF5B6068);

/// The screen a normal user sees: one big Sync button and plain-language status.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});
  final SpikeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final last = c.lastSyncAt;
        return Scaffold(
          backgroundColor: _bg,
          appBar: AppBar(
            backgroundColor: _bg,
            title: const Text('Rememo', style: TextStyle(fontWeight: FontWeight.w700)),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => SettingsScreen(controller: c))),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Pendant', style: TextStyle(color: _muted, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(c.status, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  if (last != null) ...[
                    const SizedBox(height: 4),
                    Text('Last sync ${_ago(last)}', style: const TextStyle(color: _muted)),
                  ],
                ])),
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: c.busy ? null : c.syncAndUpload,
                    child: Text(c.busy ? 'Working...' : 'Sync Pendant now',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ),
                if (c.busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
                if (c.lastResult.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _card(Text(c.lastResult)),
                ],
                const SizedBox(height: 12),
                _card(Text(
                  c.settings.configured
                      ? '${c.pending.count} recording(s) waiting to upload. '
                          'Sync runs by itself every 30 minutes while the app is open.'
                      : 'Cloud upload is not set up yet. Tap the gear and enter the server address and key.',
                  style: const TextStyle(color: _muted),
                )),
                const SizedBox(height: 12),
                const Text(
                  'Tip: keep the app open (not swiped away) and the Pendant nearby. '
                  'This app never deletes anything from the Pendant.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => LogScreen(controller: c))),
                  child: const Text('Technical log'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      );

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    return '${d.inHours} h ago';
  }
}
