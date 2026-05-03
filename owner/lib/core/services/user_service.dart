import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../constants/app_constants.dart';

class UserService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getUsers() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return {
                'id': doc.id,
                'name': (data['name'] ?? '').toString(),
                'email': (data['email'] ?? '').toString(),
                'phone': (data['phone'] ?? '').toString(),
                'role': (data['role'] ?? 'user').toString(),
                'isActive': data['isActive'] is bool ? data['isActive'] as bool : true,
                'createdAt': _parseDate(data['createdAt']),
                'updatedAt': _parseDate(data['updatedAt']),
              };
            }).toList());
  }

  DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}
