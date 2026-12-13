import 'package:material_ui/material_ui.dart';

import '../app/spike_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});
  final SpikeController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _url;
  late final TextEditingController _key;
  late final TextEditingController _days;
  late bool _auto;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _url = TextEditingController(text: s.serverUrl);
    _key = TextEditingController(text: s.apiKey);
    _days = TextEditingController(text: '${s.maxAgeDays}');
    _auto = s.autoSync;
  }

  @override
  void dispose() {
    _url.dispose();
    _key.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = widget.controller.settings
      ..serverUrl = _url.text
      ..apiKey = _key.text
      ..maxAgeDays = int.tryParse(_days.text.trim()) ?? 7
      ..autoSync = _auto;
    await widget.controller.saveSettings();
    if (!mounted) return;
    _url.text = s.serverUrl;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Server address',
                hintText: 'http://192.168.1.20:8000',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _key,
              autocorrect: false,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'API key (starts with rm_)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Only upload recordings from the last N days (0 = all)',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sync automatically every 30 min'),
              value: _auto,
              onChanged: (v) => setState(() => _auto = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                onPressed: _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
