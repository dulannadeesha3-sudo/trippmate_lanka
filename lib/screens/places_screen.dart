import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

class PlacesScreen extends ConsumerWidget {
  const PlacesScreen({super.key, required this.tripId});
  final String tripId;

  Future<void> _edit(BuildContext c, WidgetRef ref, [Place? p]) async {
    final r = await showFormDialog(c, p == null ? 'Add place' : 'Edit place',
        {'Name': p?.name ?? '', 'Note': p?.note ?? ''});
    if (r != null) {
      ref.read(repoProvider).saveItem(tripId, 'places', p?.id ?? '',
          Place(name: r['Name']!, note: r['Note']!).toMap());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider(tripId));
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Places & Itinerary')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add place'),
      ),
      body: Column(children: [
        const OfflineBanner(),
        Expanded(
          child: places.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (l) => l.isEmpty
                ? const EmptyState(
                    icon: Icons.map_outlined,
                    title: 'No places yet',
                    subtitle: 'Add the places you want to visit on this trip.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: l.length,
                    itemBuilder: (context, i) {
                      final p = l[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(p.id),
                          direction: DismissDirection.endToStart,
                          background: const DeleteBackground(),
                          onDismissed: (_) => ref
                              .read(repoProvider)
                              .deleteItem(tripId, 'places', p.id),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              onTap: () => _edit(context, ref, p),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Text('${i + 1}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: scheme.primary)),
                              ),
                              title: Text(p.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle:
                                  p.note.isEmpty ? null : Text(p.note),
                              trailing:
                                  const Icon(Icons.edit_outlined, size: 20),
                            ),
                          ),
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
