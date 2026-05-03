import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';

class CategoryService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CategoryService get to => Get.find();

  Stream<List<String>> getCategories() {
    return _firestore
        .collection(AppConstants.categoriesCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data()['name'] as String)
            .toList());
  }

  Future<void> addCategory(String name) async {
    final docId = name.toLowerCase().replaceAll(' ', '_');
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(docId)
        .set({
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// One-time helper to initialize categories if empty
  Future<void> seedCategories() async {
    final snapshot = await _firestore.collection(AppConstants.categoriesCollection).get();
    if (snapshot.docs.isEmpty) {
      for (final category in AppConstants.productCategories) {
        await addCategory(category);
      }
    }
  }
}
