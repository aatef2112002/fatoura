import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';

final dbProvider = Provider((ref) => FirebaseFirestore.instance);

CollectionReference<Map<String, dynamic>> invoicesRef(
        FirebaseFirestore db, String uid) =>
    db.collection('fatoura_users').doc(uid).collection('invoices');

final invoicesProvider = StreamProvider<List<Invoice>>((ref) {
  final db = ref.watch(dbProvider);
  return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
    if (user == null) return Stream.value(const <Invoice>[]);
    return invoicesRef(db, user.uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => Invoice.fromMap(d.id, d.data())).toList());
  });
});

class InvoiceRepo {
  InvoiceRepo(this.db);
  final FirebaseFirestore db;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _col => invoicesRef(db, _uid);

  Future<void> add(Invoice inv) => _col.add(inv.toMap());

  Future<void> setPaid(String id, bool paid) =>
      _col.doc(id).update({'paid': paid});

  Future<void> delete(String id) => _col.doc(id).delete();

  Future<String> nextNumber() async {
    final counter =
        db.collection('fatoura_users').doc(_uid).collection('meta').doc('counter');
    return db.runTransaction<String>((tx) async {
      final snap = await tx.get(counter);
      final last = (snap.data()?['value'] as int?) ?? 0;
      final next = last + 1;
      tx.set(counter, {'value': next}, SetOptions(merge: true));
      return 'INV-${next.toString().padLeft(4, '0')}';
    });
  }
}

final invoiceRepoProvider =
    Provider((ref) => InvoiceRepo(ref.watch(dbProvider)));