import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api/cloud_api.dart';
import 'common.dart';

/// The conversations of one day, as cards. Loads from the cloud, shows
/// friendly empty and error states, and reloads when [reloadSignal] changes
/// or every minute while the day is today (so "Being written up" turns into text).
class DayConversations extends StatefulWidget {
  const DayConversations({
    super.key,
    required this.day,
    required this.loadDay,
    required this.onOpen,
    this.reloadSignal = 0,
    this.autoRefresh = true,
  });

  final DateTime day;
  final Future<List<Conversation>> Function(DateTime day) loadDay;
  final void Function(Conversation c) onOpen;
  final int reloadSignal;
  final bool autoRefresh;

  @override
  State<DayConversations> createState() => _DayConversationsState();
}

class _DayConversationsState extends State<DayConversations> {
  List<Conversation>? _items;
  String? _error;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.autoRefresh) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (sameDay(widget.day, DateTime.now())) _load(quiet: true);
      });
    }
  }

  @override
  void didUpdateWidget(DayConversations old) {
    super.didUpdateWidget(old);
    if (!sameDay(old.day, widget.day)) {
      _items = null;
      _load();
    } else if (old.reloadSignal != widget.reloadSignal) {
      _load(quiet: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) setState(() => _loading = true);
    final asked = widget.day;
    try {
      final items = await widget.loadDay(asked);
      if (!mounted || !sameDay(asked, widget.day)) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } on CloudException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Something went wrong while loading. Pull down to try again.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _items == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null && _items == null) {
      return card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Can't load your recordings", style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(_error!, style: const TextStyle(color: kMuted)),
        const SizedBox(height: 8),
        TextButton(onPressed: _load, child: const Text('Try again')),
      ]));
    }
    final items = _items ?? const <Conversation>[];
    if (items.isEmpty) {
      final today = sameDay(widget.day, DateTime.now());
      return card(Text(
        today
            ? 'Nothing recorded yet today. New conversations show up here after your Pendant syncs.'
            : 'No recordings on this day.',
        style: const TextStyle(color: kMuted),
      ));
    }
    return Column(children: [
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(_error!, style: const TextStyle(color: kBad, fontSize: 12)),
        ),
      for (final c in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ConversationCard(c, onTap: () => widget.onOpen(c)),
        ),
    ]);
  }
}

class ConversationCard extends StatelessWidget {
  const ConversationCard(this.c, {super.key, required this.onTap});
  final Conversation c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = c.isFailed ? 'Could not be read' : (c.isReady ? 'Ready' : 'Writing it up...');
    return card(
      onTap: onTap,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('${timeLabel(c.start)} · ${durationLabel(c.durationMs)}',
                style: const TextStyle(color: kMuted, fontSize: 13)),
          ),
          StatusChip(label, bad: c.isFailed),
        ]),
        const SizedBox(height: 6),
        Text(
          c.preview,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16, color: c.isReady ? kInk : kMuted),
        ),
      ]),
    );
  }
}
