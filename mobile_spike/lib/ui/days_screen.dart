import 'package:material_ui/material_ui.dart';

import '../api/cloud_api.dart';
import '../app/spike_controller.dart';
import 'common.dart';
import 'day_conversations.dart';

/// Look back at any earlier day.
class DaysScreen extends StatefulWidget {
  const DaysScreen({super.key, required this.controller, required this.onOpen});
  final SpikeController controller;
  final void Function(Conversation conversation) onOpen;

  @override
  State<DaysScreen> createState() => _DaysScreenState();
}

class _DaysScreenState extends State<DaysScreen> {
  late DateTime _day = _dateOnly(DateTime.now());

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null) setState(() => _day = _dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final strip = [for (var i = 13; i >= 0; i--) _dateOnly(now.subtract(Duration(days: i)))];
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final api = widget.controller.api;
        return Scaffold(
          backgroundColor: kBg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Row(children: [
                  const Expanded(
                    child: Text('Days', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    tooltip: 'Pick a date',
                    onPressed: _pick,
                    icon: const Icon(Icons.calendar_month),
                  ),
                ]),
                Text(dayLabel(_day), style: const TextStyle(color: kMuted)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 64,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    children: [
                      for (final d in strip.reversed)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DayChip(
                            day: d,
                            selected: sameDay(d, _day),
                            onTap: () => setState(() => _day = d),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (api == null)
                  card(const Text('Sign in under Settings to see your recordings.'))
                else
                  DayConversations(
                    day: _day,
                    loadDay: api.day,
                    reloadSignal: widget.controller.dataVersion,
                    onOpen: widget.onOpen,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.onTap});
  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Material(
      color: selected ? kAccent : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? kAccent : kBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(names[day.weekday - 1],
                style: TextStyle(fontSize: 12, color: selected ? Colors.white : kMuted)),
            Text('${day.day}',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700, color: selected ? Colors.white : kInk)),
          ]),
        ),
      ),
    );
  }
}
