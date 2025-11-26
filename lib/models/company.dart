import 'package:cloud_firestore/cloud_firestore.dart';

class Company {
  final String id;
  final int defaultLowStockThreshold;

  Company({
    required this.id,
    required this.defaultLowStockThreshold,
  });

  factory Company.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Company(
      id: doc.id,
      defaultLowStockThreshold: data['defaultLowStockThreshold'] ?? 10,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'defaultLowStockThreshold': defaultLowStockThreshold,
    };
  }
}
