import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repo.dart';
import '../models/models.dart';

final authProvider = StreamProvider<User?>(
    (ref) => FirebaseAuth.instance.authStateChanges());

final repoProvider = Provider<Repo>((ref) {
  final user = ref.watch(authProvider).value;
  return Repo(user!.uid);
});

final tripsProvider =
    StreamProvider<List<Trip>>((ref) => ref.watch(repoProvider).trips());

final placesProvider = StreamProvider.family<List<Place>, String>((ref, id) =>
    ref.watch(repoProvider).items(id, 'places', Place.fromDoc));

final expensesProvider = StreamProvider.family<List<Expense>, String>((ref, id) =>
    ref.watch(repoProvider).items(id, 'expenses', Expense.fromDoc));

final packProvider = StreamProvider.family<List<PackItem>, String>((ref, id) =>
    ref.watch(repoProvider).items(id, 'packing', PackItem.fromDoc));

final onlineProvider = StreamProvider<bool>((ref) => Connectivity()
    .onConnectivityChanged
    .map((r) => !r.contains(ConnectivityResult.none)));