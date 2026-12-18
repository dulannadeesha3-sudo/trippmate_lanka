import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key, required this.tripId, this.budget = 0});
  final String tripId;
  final double budget;

  Future<void> _edit(BuildContext c, WidgetRef ref, [Expense? e]) async {
    final amount = e == null
        ? ''
        : (e.amount % 1 == 0 ? e.amount.toStringAsFixed(0) : '${e.amount}');
    final r = await showFormDialog(c, e == null ? 'Add expense' : 'Edit expense',
        {'Title': e?.title ?? '', 'Amount': amount},
        numeric: {'Amount'});
    if (r != null) {
      ref.read(repoProvider).saveItem(
          tripId,
          'expenses',
          e?.id ?? '',
          Expense(title: r['Title']!, amount: double.parse(r['Amount']!))
              .toMap());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(expensesProvider(tripId));
    final total = (data.value ?? []).fold<double>(0, (s, e) => s + e.amount);
    final scheme = Theme.of(context).colorScheme;
    final over = budget > 0 && total > budget;

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: Column(children: [
        const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total spent',
                        style: TextStyle(color: Colors.black54)),
                    Text(lkr(total),
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: over ? Colors.red : scheme.primary)),
                    if (budget > 0) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (total / budget).clamp(0, 1).toDouble(),
                          minHeight: 10,
                          color: over ? Colors.red : scheme.primary,
                          backgroundColor: scheme.primaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                          over
                              ? 'Over budget by ${lkr(total - budget)}'
                              : '${lkr(budget - total)} left of ${lkr(budget)}',
                          style: TextStyle(
                              color: over ? Colors.red : Colors.black54,
                              fontSize: 13)),
                    ],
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
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses yet',
                    subtitle: 'Track what you spend to stay within budget.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: l.length,
                    itemBuilder: (context, i) {
                      final x = l[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(x.id),
                          direction: DismissDirection.endToStart,
                          background: const DeleteBackground(),
                          onDismissed: (_) => ref
                              .read(repoProvider)
                              .deleteItem(tripId, 'expenses', x.id),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              onTap: () => _edit(context, ref, x),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Icon(Icons.receipt_long,
                                    color: scheme.primary),
                              ),
                              title: Text(x.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              trailing: Text(lkr(x.amount),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15)),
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
