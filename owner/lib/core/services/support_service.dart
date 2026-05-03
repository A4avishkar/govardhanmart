import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';

class SupportTicket {
  final String id;
  final String userId;
  final String userName;
  final String category;
  final String message;
  final DateTime createdAt;
  final String status;

  SupportTicket({
    required this.id,
    required this.userId,
    required this.userName,
    required this.category,
    required this.message,
    required this.createdAt,
    required this.status,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json, String docId) {
    return SupportTicket(
      id: docId,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Unknown User',
      category: json['category'] ?? 'General',
      message: json['message'] ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: json['status'] ?? 'Open',
    );
  }
}

class SupportService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static SupportService get to => Get.find();

  Stream<List<SupportTicket>> getTickets() {
    return _firestore
        .collection(AppConstants.supportCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SupportTicket.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateTicketStatus(String id, String status) async {
    await _firestore
        .collection(AppConstants.supportCollection)
        .doc(id)
        .update({'status': status});
  }
}
