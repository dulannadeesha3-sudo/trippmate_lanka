import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'expenses_screen.dart';
import 'packing_screen.dart';
import 'places_screen.dart';
import 'trip_form_screen.dart';

class TripDetailScreen extends ConsumerWidget {
  const TripDetailScreen({super.key, required this.trip});
  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the live trip so edits show up immediately.
    final live = ref
            .watch(tripsProvider)
            .value
            ?.where((t) => t.id == trip.id)
            .firstOrNull ??
        trip;
    final expenses = ref.watch(expensesProvider(live.id)).value ?? [];
    final places = ref.watch(placesProvider(live.id)).value ?? [];
    final pack = ref.watch(packProvider(live.id)).value ?? [];
    final spent = expenses.fold<double>(0, (s, e) => s + e.amount);
    final remaining = live.budget - spent;
    final packed = pack.where((p) => p.packed).length;
    final f = DateFormat('MMM d, y');
    final days = live.end.difference(live.start).inDays + 1;

    void go(Widget w) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      appBar: AppBar(title: Text(live.title), actions: [
        IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => go(TripFormScreen(trip: live))),
      ]),
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00796B), Color(0xFF4DB6AC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.location_on, color: Colors.white),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(live.destination,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text('${f.format(live.start)} → ${f.format(live.end)}',
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 12),
                    InfoPill('$days day(s)'),
                  ]),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(children: [
                  BudgetRing(spent: spent, budget: live.budget, size: 120),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Stat('Budget', lkr(live.budget)),
                          const SizedBox(height: 10),
                          _Stat('Spent', lkr(spent)),
                          const SizedBox(height: 10),
                          _Stat(
                              remaining >= 0 ? 'Remaining' : 'Over by',
                              lkr(remaining.abs()),
                              color: remaining >= 0 ? null : Colors.red),
                        ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            _NavTile(
              icon: Icons.place,
              title: 'Places & Itinerary',
              subtitle: '${places.length} place(s)',
              onTap: () => go(PlacesScreen(tripId: live.id)),
            ),
            _NavTile(
              icon: Icons.payments,
              title: 'Expenses',
              subtitle: '${expenses.length} expense(s)',
              onTap: () =>
                  go(ExpensesScreen(tripId: live.id, budget: live.budget)),
            ),
            _NavTile(
              icon: Icons.checklist,
              title: 'Packing List',
              subtitle: '$packed / ${pack.length} packed',
              onTap: () => go(PackingScreen(tripId: live.id)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.color});
  final String label, value;
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(color: Colors.black54, fontSize: 12)),
        Text(value,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w700, color: color)),
      ]);
}

class _NavTile extends StatelessWidget {
  const _NavTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(icon, color: scheme.primary),
          ),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
