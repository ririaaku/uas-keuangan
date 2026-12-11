import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class TransactionModel {
  final String id;
  final String type;
  final double amount;
  final String category;
  final String note;
  final DateTime date;
  final DateTime? createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    this.createdAt,
  });

  bool get isIncome => type == 'income';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'].toString(),
      type: json['type'] ?? 'expense',
      amount: double.tryParse(json['amount'].toString()) ?? 0,
      category: json['category'] ?? 'Lainnya',
      note: json['note'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at']),
    );
  }

  factory TransactionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final rawDate = data['date'];
    final rawCreatedAt = data['created_at'];

    DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt);
    }

    return TransactionModel(
      id: doc.id,
      type: data['type'] ?? 'expense',
      amount: (data['amount'] as num?)?.toDouble() ??
          double.tryParse(data['amount']?.toString() ?? '') ??
          0,
      category: data['category'] ?? 'Lainnya',
      note: data['note'] ?? '',
      date: parsedDate,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      'category': category,
      'note': note,
      'date': DateFormat('yyyy-MM-dd').format(date),
    };
  }

  Map<String, dynamic> toFirestore({bool isNew = false}) {
    return {
      'type': type,
      'amount': amount,
      'category': category,
      'note': note,
      'date': Timestamp.fromDate(date),
      if (isNew) 'created_at': FieldValue.serverTimestamp(),
    };
  }
}
