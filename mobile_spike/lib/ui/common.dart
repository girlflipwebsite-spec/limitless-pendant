import 'package:material_ui/material_ui.dart';

const kAccent = Color(0xFF0F766E);
const kAccentLight = Color(0xFFE3F1EF);
const kBg = Color(0xFFF6F6F3);
const kBorder = Color(0xFFE4E4DE);
const kMuted = Color(0xFF5B6068);
const kInk = Color(0xFF15171A);
const kWarnBg = Color(0xFFFFF7E0);
const kWarnInk = Color(0xFF8A5A00);
const kBad = Color(0xFFB3261E);

Widget card(Widget child, {VoidCallback? onTap, EdgeInsets padding = const EdgeInsets.all(14)}) {
  return Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: kBorder),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(padding: padding, child: SizedBox(width: double.infinity, child: child)),
    ),
  );
}

/// The big green button used for the main action on a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: kAccent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ),
      );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.bad = false});
  final String label;
  final bool bad;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bad ? const Color(0xFFFCE8E6) : kAccentLight,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: bad ? kBad : kAccent)),
      );
}

/// '2:15 PM'
String timeLabel(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// '5 sec', '2 min', '1 h 5 min'
String durationLabel(int ms) {
  final s = (ms / 1000).round();
  if (s < 60) return '$s sec';
  final m = s ~/ 60;
  if (m < 60) return '$m min';
  final h = m ~/ 60;
  return m % 60 == 0 ? '$h h' : '$h h ${m % 60} min';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// 'Sunday, 14 Dec'
String dayLabel(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String agoLabel(DateTime t, {DateTime? now}) {
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes} min ago';
  if (d.inDays < 1) return '${d.inHours} h ago';
  return '${d.inDays} d ago';
}
