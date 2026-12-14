import 'package:material_ui/material_ui.dart';

import '../api/cloud_api.dart';
import '../app/spike_controller.dart';
import 'common.dart';
import 'day_conversations.dart';

/// The first tab: today's conversations and the one big Sync button.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.controller, required this.onOpen});
  final SpikeController controller;
  final void Function(Conversation conversation) onOpen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final last = c.lastSyncAt;
        final today = DateTime.now();
        final api = c.api;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                c.refreshLists();
                await Future<void>.delayed(const Duration(milliseconds: 600));
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Text('Today', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                  Text(
                    last == null ? dayLabel(today) : '${dayLabel(today)} · synced ${agoLabel(last)}',
                    style: const TextStyle(color: kMuted),
                  ),
                  const SizedBox(height: 14),
                  card(Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Pendant', style: TextStyle(color: kMuted, fontSize: 12)),
                        const SizedBox(height: 2),
                        Text(c.status, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    if (c.settings.autoSync) const StatusChip('Auto sync on'),
                  ])),
                  if (c.pending.count > 0) ...[
                    const SizedBox(height: 10),
                    card(Text(
                      '${c.pending.count} recording(s) are saved on this phone and will upload when the server is reachable.',
                      style: const TextStyle(color: kWarnInk),
                    )),
                  ],
                  const SizedBox(height: 14),
                  if (api == null)
                    card(const Text('Sign in under Settings to see your recordings.'))
                  else
                    DayConversations(
                      day: today,
                      loadDay: api.day,
                      reloadSignal: c.dataVersion,
                      onOpen: onOpen,
                    ),
                  const SizedBox(height: 14),
                  if (c.busy) const Padding(padding: EdgeInsets.only(bottom: 12), child: LinearProgressIndicator()),
                  PrimaryButton(
                    label: c.busy ? 'Working...' : 'Sync Pendant now',
                    onPressed: c.busy ? null : c.syncAndUpload,
                  ),
                  if (c.lastResult.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(c.lastResult, style: const TextStyle(color: kMuted)),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
