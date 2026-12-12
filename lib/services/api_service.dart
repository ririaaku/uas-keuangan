import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/firebase_config.dart';
import '../models/transaction_model.dart';
import 'auth_service.dart';

class ApiService {
  static final List<TransactionModel> demoData = [];

  static CollectionReference<Map<String, dynamic>> get _collection {
    final uid = AuthService.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return FirebaseFirestore.instance.collection('transactions');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  // GET: menampilkan semua transaksi
  static Future<List<TransactionModel>> getData() async {
    if (!useFirebase) {
      return List.from(demoData);
    }

    final snapshot = await _collection.orderBy('date', descending: true).get();

    return snapshot.docs
        .map((doc) => TransactionModel.fromFirestore(doc))
        .toList();
  }

  // POST: menambah transaksi
  static Future<void> tambah(TransactionModel item) async {
    if (!useFirebase) {
      demoData.insert(0, item);
      return;
    }

    await _collection.add(item.toFirestore(isNew: true));
  }

  // PATCH: mengedit transaksi
  static Future<void> edit(TransactionModel item) async {
    if (!useFirebase) {
      final index = demoData.indexWhere(
        (data) => data.id == item.id,
      );

      if (index != -1) {
        demoData[index] = item;
      }
      return;
    }

    await _collection.doc(item.id).update(item.toFirestore());
  }

  // DELETE: menghapus transaksi
  static Future<void> hapus(String id) async {
    if (!useFirebase) {
      demoData.removeWhere((item) => item.id == id);
      return;
    }

    await _collection.doc(id).delete();
  }
}
