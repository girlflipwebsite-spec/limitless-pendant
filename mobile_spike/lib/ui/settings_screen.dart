import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../app/spike_controller.dart';
import 'common.dart';

/// Account and a few simple switches.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});
  final SpikeController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((i) {
      if (mounted) setState(() => _version = 'Version ${i.version} (${i.buildNumber})');
    });
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
            'Recordings already in your Rememo account stay there. Recordings waiting on this phone will upload after you sign in again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok == true) await widget.controller.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final s = c.settings;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const Text('Settings', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Account', style: TextStyle(color: kMuted, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(s.email.isEmpty ? 'Signed in' : s.email, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(s.serverUrl, style: const TextStyle(color: kMuted, fontSize: 12)),
                ])),
                const SizedBox(height: 10),
                card(
                  Column(children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto sync'),
                      subtitle: const Text('Download new recordings from the Pendant by itself'),
                      value: s.autoSync,
                      activeThumbColor: kAccent,
                      onChanged: (v) {
                        s.autoSync = v;
                        c.saveSettings();
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('How often'),
                      trailing: DropdownButton<int>(
                        value: const [5, 10, 15, 30, 60].contains(s.syncEveryMin) ? s.syncEveryMin : 15,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (final m in const [5, 10, 15, 30, 60])
                            DropdownMenuItem(value: m, child: Text('Every $m min')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          s.syncEveryMin = v;
                          c.saveSettings();
                        },
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Only upload recent recordings'),
                      subtitle: const Text('Older ones stay on the Pendant'),
                      trailing: DropdownButton<int>(
                        value: const [1, 3, 7, 30, 0].contains(s.maxAgeDays) ? s.maxAgeDays : 7,
                        underline: const SizedBox.shrink(),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('Last day')),
                          DropdownMenuItem(value: 3, child: Text('Last 3 days')),
                          DropdownMenuItem(value: 7, child: Text('Last week')),
                          DropdownMenuItem(value: 30, child: Text('Last month')),
                          DropdownMenuItem(value: 0, child: Text('Everything')),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          s.maxAgeDays = v;
                          c.saveSettings();
                        },
                      ),
                    ),
                  ]),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                ),
                const SizedBox(height: 10),
                card(const Text(
                  'Your audio and transcripts are private to your account. They travel to your Rememo server and nowhere else.',
                  style: TextStyle(color: kMuted, fontSize: 13),
                )),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    foregroundColor: kBad,
                    side: const BorderSide(color: kBad),
                  ),
                  onPressed: _signOut,
                  child: const Text('Sign out'),
                ),
                const SizedBox(height: 12),
                Center(child: Text(_version, style: const TextStyle(color: kMuted, fontSize: 12))),
              ],
            ),
          ),
        );
      },
    );
  }
}
