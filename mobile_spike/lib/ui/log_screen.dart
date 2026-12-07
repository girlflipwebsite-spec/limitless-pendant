import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../app/spike_controller.dart';

/// The spike's only screen: a scrolling log and four buttons.
class LogScreen extends StatefulWidget {
  const LogScreen({super.key, required this.controller});
  final SpikeController controller;

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.logger.addListener(_onLog);
  }

  @override
  void dispose() {
    widget.controller.logger.removeListener(_onLog);
    _scroll.dispose();
    super.dispose();
  }

  void _onLog() {
    if (!mounted) return;
    setState(() {});
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final logger = c.logger;
    final lines = logger.lines;
    return Scaffold(
      appBar: AppBar(title: const Text('Rememo BLE spike')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(8),
                itemCount: lines.length + 1,
                itemBuilder: (context, i) => Text(
                  i == 0 ? logger.header : lines[i - 1],
                  style: TextStyle(
                    fontFamily: 'Courier',
                    fontSize: 11,
                    fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: ListenableBuilder(
                listenable: c,
                builder: (context, _) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(onPressed: c.onConnect, child: const Text('Connect')),
                    FilledButton(onPressed: c.busy ? null : c.onSync, child: const Text('Sync')),
                    OutlinedButton(
                      onPressed: c.busy ? null : c.onReplay,
                      child: const Text('Replay fixture'),
                    ),
                    OutlinedButton(onPressed: c.onForget, child: const Text('Forget Pendant')),
                    OutlinedButton(onPressed: c.onShareLog, child: const Text('Share Log')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
