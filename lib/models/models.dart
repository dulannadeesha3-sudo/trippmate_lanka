import 'package:cloud_firestore/cloud_firestore.dart';

typedef Doc = DocumentSnapshot<Map<String, dynamic>>;

class Trip {
  final String id, title, destination;
  final DateTime start, end;
  final double budget;
  const Trip({this.id = '', required this.title, required this.destination,
      required this.start, required this.end, required this.budget});

  Map<String, dynamic> toMap() => {
        'title': title, 'destination': destination,
        'start': Timestamp.fromDate(start), 'end': Timestamp.fromDate(end),
        'budget': budget,
      };

  factory Trip.fromDoc(Doc d) {
    final m = d.data()!;
    return Trip(
      id: d.id, title: m['title'], destination: m['destination'],
      start: (m['start'] as Timestamp).toDate(),
      end: (m['end'] as Timestamp).toDate(),
      budget: (m['budget'] as num).toDouble(),
    );
  }
}

class Place {
  final String id, name, note;
  const Place({this.id = '', required this.name, this.note = ''});
  Map<String, dynamic> toMap() => {'name': name, 'note': note};
  factory Place.fromDoc(Doc d) =>
      Place(id: d.id, name: d.data()!['name'], note: d.data()!['note'] ?? '');
}

class Expense {
  final String id, title;
  final double amount;
  const Expense({this.id = '', required this.title, required this.amount});
  Map<String, dynamic> toMap() => {'title': title, 'amount': amount};
  factory Expense.fromDoc(Doc d) => Expense(
      id: d.id, title: d.data()!['title'],
      amount: (d.data()!['amount'] as num).toDouble());
}

class PackItem {
  final String id, name;
  final bool packed;
  const PackItem({this.id = '', required this.name, this.packed = false});
  Map<String, dynamic> toMap() => {'name': name, 'packed': packed};
  factory PackItem.fromDoc(Doc d) => PackItem(
      id: d.id, name: d.data()!['name'], packed: d.data()!['packed'] ?? false);
}