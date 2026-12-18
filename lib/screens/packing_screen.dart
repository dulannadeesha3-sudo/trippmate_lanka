import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

class PackingScreen extends ConsumerWidget {
  const PackingScreen({super.key, required this.tripId});
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(packProvider(tripId));
    final repo = ref.read(repoProvider);
    final scheme = Theme.of(context).colorScheme;
    final items = data.value ?? [];
    final packed = items.where((i) => i.packed).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Packing List')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
        onPressed: () async {
          final r = await showFormDialog(context, 'Add item', {'Item': ''});
          if (r != null) {
            repo.saveItem(tripId, 'packing', '', PackItem(name: r['Item']!).toMap());
          }
        },
      ),
      body: Column(children: [
        const OfflineBanner(),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          packed == items.length
                              ? 'All packed! 🎒'
                              : '$packed of ${items.length} packed',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: packed / items.length,
                          minHeight: 10,
                          backgroundColor: scheme.primaryContainer,
                        ),
                      ),
                    ]),
              ),
            ),
          ),
        Expanded(
          child: data.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (l) => l.isEmpty
                ? const EmptyState(
                    icon: Icons.luggage_outlined,
                    title: 'Nothing to pack yet',
                    subtitle: 'Add the things you do not want to forget.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: l.length,
                    itemBuilder: (context, idx) {
                      final i = l[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(i.id),
                          direction: DismissDirection.endToStart,
                          background: const DeleteBackground(),
                          onDismissed: (_) =>
                              repo.deleteItem(tripId, 'packing', i.id),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: CheckboxListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(i.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: i.packed ? Colors.black45 : null,
                                      decoration: i.packed
                                          ? TextDecoration.lineThrough
                                          : null)),
                              value: i.packed,
                              onChanged: (v) => repo.saveItem(
                                  tripId,
                                  'packing',
                                  i.id,
                                  PackItem(name: i.name, packed: v ?? false)
                                      .toMap()),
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
