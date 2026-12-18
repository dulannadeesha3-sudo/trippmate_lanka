import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class TripFormScreen extends ConsumerStatefulWidget {
  const TripFormScreen({super.key, this.trip});
  final Trip? trip;
  @override
  ConsumerState<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends ConsumerState<TripFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.trip?.title);
  late final _dest = TextEditingController(text: widget.trip?.destination);
  late final _budget =
      TextEditingController(text: widget.trip?.budget.toStringAsFixed(0));
  late DateTimeRange? _range = widget.trip == null
      ? null
      : DateTimeRange(start: widget.trip!.start, end: widget.trip!.end);

  Future<void> _pickDates() async {
    final r = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
        initialDateRange: _range);
    if (r != null) setState(() => _range = r);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_range == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select travel dates')));
      return;
    }
    ref.read(repoProvider).saveTrip(Trip(
        id: widget.trip?.id ?? '',
        title: _title.text.trim(),
        destination: _dest.text.trim(),
        start: _range!.start,
        end: _range!.end,
        budget: double.parse(_budget.text)));
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _title.dispose();
    _dest.dispose();
    _budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = DateFormat('MMM d, y');
    final editing = widget.trip != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Trip' : 'New Trip')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                      labelText: 'Trip title',
                      prefixIcon: Icon(Icons.luggage_outlined)),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _dest,
                  decoration: const InputDecoration(
                      labelText: 'Destination (e.g. Ella)',
                      prefixIcon: Icon(Icons.location_on_outlined)),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Budget (LKR)',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    return (n == null || n <= 0) ? 'Enter a valid budget' : null;
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(_range == null
                        ? 'Select dates'
                        : '${f.format(_range!.start)} → ${f.format(_range!.end)}'),
                    onPressed: _pickDates,
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(editing ? 'Save changes' : 'Create trip'),
          ),
        ]),
      ),
    );
  }
}
