import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final name = email.contains('@') ? email.split('@').first : 'traveller';

    return Scaffold(
      appBar: AppBar(title: const Text('TripMate Lanka'), actions: [
        IconButton(
          tooltip: 'Logout',
          icon: const Icon(Icons.logout),
          onPressed: () => FirebaseAuth.instance.signOut(),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New Trip'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TripFormScreen())),
      ),
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: trips.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    icon: Icons.flight_takeoff,
                    title: 'No trips yet',
                    subtitle: 'Tap "New Trip" to plan your first adventure.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: list.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16, top: 4),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hello, $name 👋',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text('${list.length} trip(s) planned',
                                    style:
                                        const TextStyle(color: Colors.black54)),
                              ]),
                        );
                      }
                      final t = list[i - 1];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TripCard(
                          trip: t,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => TripDetailScreen(trip: t))),
                          onDelete: () async {
                            final ok = await confirmDialog(
                                context,
                                'Delete trip?',
                                '"${t.title}" will be removed from your list.');
                            if (ok) ref.read(repoProvider).deleteTrip(t.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      ]),
    );
  }
}
