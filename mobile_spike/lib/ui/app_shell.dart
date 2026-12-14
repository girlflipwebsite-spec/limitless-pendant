import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../api/cloud_api.dart';
import '../app/spike_controller.dart';
import 'common.dart';
import 'conversation_screen.dart';
import 'days_screen.dart';
import 'pendant_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';

/// Today / Days / Pendant / Settings.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final SpikeController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  Future<File> _audioFor(Conversation c) async {
    final api = widget.controller.api;
    if (api == null) throw CloudException('Please sign in first.');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/rememo-${c.id}.wav');
    if (await file.exists() && await file.length() > 44) return file;
    return api.downloadAudio(c.id, file);
  }

  void _open(Conversation c) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ConversationScreen(conversation: c, fetchAudio: _audioFor),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayScreen(controller: widget.controller, onOpen: _open),
      DaysScreen(controller: widget.controller, onOpen: _open),
      PendantScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        indicatorColor: kAccentLight,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Days'),
          NavigationDestination(icon: Icon(Icons.bluetooth), label: 'Pendant'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
