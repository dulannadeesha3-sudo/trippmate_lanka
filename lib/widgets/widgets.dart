import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/providers.dart';

/// Money formatter: 12500 -> "LKR 12,500"
String lkr(num v) => 'LKR ${NumberFormat('#,##0').format(v)}';

/// CUSTOM COMPONENT 1: budget ring chart
class BudgetRing extends StatelessWidget {
  const BudgetRing(
      {super.key, required this.spent, required this.budget, this.size = 140});
  final double spent, budget, size;

  @override
  Widget build(BuildContext context) {
    final ratio = budget <= 0 ? 0.0 : spent / budget;
    final over = ratio > 1;
    final scheme = Theme.of(context).colorScheme;
    final color = over ? Colors.red : scheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
            ratio.clamp(0, 1).toDouble(), color, scheme.primaryContainer),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${(ratio * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: color)),
              Text(over ? 'over budget' : 'used',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.bg);
  final double value;
  final Color color, bg;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(10);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * pi, false, p..color = bg);
    if (value > 0) {
      canvas.drawArc(rect, -pi / 2, 2 * pi * value, false, p..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.value != value || o.color != color || o.bg != bg;
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

/// Pill used on gradient headers
class InfoPill extends StatelessWidget {
  const InfoPill(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => _Pill(text);
}

/// CUSTOM COMPONENT 2: gradient trip card with status chip
class TripCard extends StatelessWidget {
  const TripCard(
      {super.key,
      required this.trip,
      required this.onTap,
      required this.onDelete});
  final Trip trip;
  final VoidCallback onTap, onDelete;

  static const _palettes = <List<Color>>[
    [Color(0xFF00897B), Color(0xFF4DD0E1)],
    [Color(0xFF5E35B1), Color(0xFF9575CD)],
    [Color(0xFFEF6C00), Color(0xFFFFB74D)],
    [Color(0xFF1565C0), Color(0xFF64B5F6)],
    [Color(0xFFC2185B), Color(0xFFF48FB1)],
  ];

  List<Color> get _colors {
    final s = trip.destination.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palettes[s % _palettes.length];
  }

  String get _status {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (today.isBefore(trip.start)) {
      final d = trip.start.difference(today).inDays;
      return d <= 1 ? 'Tomorrow' : 'In $d days';
    }
    if (today.isAfter(trip.end)) return 'Completed';
    return 'Ongoing';
  }

  @override
  Widget build(BuildContext context) {
    final f = DateFormat('MMM d');
    final days = trip.end.difference(trip.start).inDays + 1;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: _colors.first.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: _colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 6, 16),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Pill(_status),
                      const SizedBox(height: 12),
                      Text(trip.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.location_on,
                            size: 16, color: Colors.white70),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(trip.destination,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70)),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                            '${f.format(trip.start)} – ${f.format(trip.end)}  •  $days day(s)',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13)),
                      ]),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete trip',
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: onDelete,
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// CUSTOM COMPONENT 3: offline banner
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: online
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              color: Colors.orange.shade700,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text('Offline – changes will sync when you reconnect',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Friendly empty-state placeholder
class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.subtitle});
  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: scheme.primaryContainer,
            child: Icon(icon, size: 40, color: scheme.primary),
          ),
          const SizedBox(height: 18),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
        ]),
      ),
    );
  }
}

/// Red background shown while swiping to delete
class DeleteBackground extends StatelessWidget {
  const DeleteBackground({super.key});
  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      );
}

Future<bool> confirmDialog(
    BuildContext context, String title, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel')),
        FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete')),
      ],
    ),
  );
  return ok == true;
}

/// Reusable validated form dialog
Future<Map<String, String>?> showFormDialog(
    BuildContext context, String title, Map<String, String> initial,
    {Set<String> numeric = const {}}) {
  final key = GlobalKey<FormState>();
  final ctrls = {
    for (final e in initial.entries)
      e.key: TextEditingController(text: e.value)
  };
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Form(
        key: key,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final e in ctrls.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: TextFormField(
                controller: e.value,
                decoration: InputDecoration(labelText: e.key),
                keyboardType:
                    numeric.contains(e.key) ? TextInputType.number : null,
                validator: (v) {
                  if (e.key.toLowerCase() == 'note') return null;
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (numeric.contains(e.key)) {
                    final n = double.tryParse(v);
                    if (n == null || n <= 0) return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
            ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) {
              Navigator.pop(context, {
                for (final e in ctrls.entries) e.key: e.value.text.trim()
              });
            }
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
