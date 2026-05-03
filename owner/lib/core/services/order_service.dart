import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../shared/models/order_model.dart';
import '../../core/constants/app_constants.dart';

class OrderService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<OrderModel>> getLiveOrders() {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<void> updateOrder(OrderModel order) async {
    await _firestore
        .collection(AppConstants.ordersCollection)
        .doc(order.id)
        .update(order.toJson());
  }

  Future<void> deleteOrder(String orderId) async {
    await _firestore
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .delete();
  }

  Future<void> deleteOrders(List<String> orderIds) async {
    if (orderIds.isEmpty) return;

    final batch = _firestore.batch();
    final ordersCollection = _firestore.collection(AppConstants.ordersCollection);

    for (final orderId in orderIds) {
      batch.delete(ordersCollection.doc(orderId));
    }

    await batch.commit();
  }

  static OrderService get to => Get.find();
}
