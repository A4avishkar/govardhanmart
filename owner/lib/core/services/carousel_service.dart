import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../../shared/models/carousel_model.dart';

class CarouselService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CarouselService get to => Get.find();

  Stream<List<CarouselModel>> getBanners() {
    return _firestore
        .collection(AppConstants.carouselsCollection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CarouselModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<void> addBanner(CarouselModel banner) async {
    await _firestore
        .collection(AppConstants.carouselsCollection)
        .add(banner.toJson());
  }

  Future<void> deleteBanner(String id) async {
    await _firestore
        .collection(AppConstants.carouselsCollection)
        .doc(id)
        .delete();
  }
}
