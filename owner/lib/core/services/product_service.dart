import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../shared/models/product_model.dart';
import '../../core/constants/app_constants.dart';

class ProductService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection(AppConstants.productsCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromJson({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<void> addProduct(ProductModel product) async {
    await _firestore
        .collection(AppConstants.productsCollection)
        .doc(product.id.isEmpty ? null : product.id)
        .set(product.toJson());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _firestore
        .collection(AppConstants.productsCollection)
        .doc(product.id)
        .update(product.toJson());
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore
        .collection(AppConstants.productsCollection)
        .doc(productId)
        .delete();
  }

  static ProductService get to => Get.find();
}
