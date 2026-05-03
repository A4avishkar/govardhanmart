import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../shared/models/carousel_model.dart';
import '../../core/services/carousel_service.dart';
import '../../core/services/storage_service.dart';

class BannerController extends GetxController {
  final RxList<CarouselModel> banners = <CarouselModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    banners.bindStream(CarouselService.to.getBanners());
  }

  Future<void> addBanner() async {
    final file = await StorageService.to.pickImage(ImageSource.gallery);
    if (file == null) return;

    try {
      isLoading.value = true;
      final imageUrl = await StorageService.to.uploadProductImage(file);
      final newBanner = CarouselModel(id: '', imageUrl: imageUrl);
      await CarouselService.to.addBanner(newBanner);
      Get.snackbar('Success', 'Banner added successfully', backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to add banner: $e', backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteBanner(String id) async {
    try {
      await CarouselService.to.deleteBanner(id);
      Get.snackbar('Success', 'Banner deleted', backgroundColor: Colors.orange, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete: $e', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}

class BannerManagementScreen extends StatelessWidget {
  const BannerManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BannerController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Banner Management'),
      ),
      body: Obx(() {
        if (controller.banners.isEmpty) {
          return const Center(child: Text('No banners found. Add some!', style: TextStyle(color: Colors.grey)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.banners.length,
          itemBuilder: (context, index) {
            final banner = controller.banners[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Stack(
                children: [
                  Image.network(banner.imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => controller.deleteBanner(banner.id),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.addBanner,
        label: const Text('Add Banner'),
        icon: const Icon(Icons.add_photo_alternate),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
    );
  }
}
