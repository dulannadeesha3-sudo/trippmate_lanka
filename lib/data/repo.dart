import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

/// Data-access layer: UI eka Firestore ekata direct touch karanne na.
class Repo {
  Repo(this.uid);
  final String uid;
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _trips =>
      _db.collection('users').doc(uid).collection('trips');
  CollectionReference<Map<String, dynamic>> _sub(String tripId, String name) =>
      _trips.doc(tripId).collection(name);

  // NOTE: offline thiyenakota Firestore write futures server ack eka enakam
  // complete wenne na. Ekata UI eke await karanne na (fire-and-forget).
  Stream<List<Trip>> trips() => _trips
      .orderBy('start')
      .snapshots()
      .map((s) => s.docs.map(Trip.fromDoc).toList());

  void saveTrip(Trip t) {
    if (t.id.isEmpty) {
      _trips.add(t.toMap());
    } else {
      _trips.doc(t.id).set(t.toMap());
    }
  }

  void deleteTrip(String id) => _trips.doc(id).delete();

  Stream<List<T>> items<T>(String tripId, String name, T Function(Doc) from) =>
      _sub(tripId, name).snapshots().map((s) => s.docs.map(from).toList());

  void saveItem(String tripId, String name, String id, Map<String, dynamic> data) {
    if (id.isEmpty) {
      _sub(tripId, name).add(data);
    } else {
      _sub(tripId, name).doc(id).set(data);
    }
  }

  void deleteItem(String tripId, String name, String id) =>
      _sub(tripId, name).doc(id).delete();
}