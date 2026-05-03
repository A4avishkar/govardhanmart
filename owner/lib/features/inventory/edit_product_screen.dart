import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../shared/models/product_model.dart';
import '../../core/services/product_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/category_service.dart';

/// One slot: either an existing network URL or a new local file (after manual crop).
class ProductImageSlot {
  ProductImageSlot._({required this.id, this.networkUrl, this.localFile});

  final String id;
  final String? networkUrl;
  final File? localFile;

  bool get isNetwork => networkUrl != null && networkUrl!.isNotEmpty;

  factory ProductImageSlot.network(String url) =>
      ProductImageSlot._(id: const Uuid().v4(), networkUrl: url);

  factory ProductImageSlot.local(File file) =>
      ProductImageSlot._(id: const Uuid().v4(), localFile: file);
}

class EditProductController extends GetxController {
  final ProductModel? product;
  EditProductController({this.product});

  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final originalPriceController = TextEditingController();
  final brandController = TextEditingController();
  final barcodeController = TextEditingController();
  final unitController = TextEditingController();
  final stockController = TextEditingController();

  final RxList<String> categories = <String>[].obs;
  final RxString selectedCategory = ''.obs;
  /// Ordered: index 0 = main [imageUrl], rest map to [additionalImages].
  final RxList<ProductImageSlot> imageSlots = <ProductImageSlot>[].obs;
  final RxBool isLoading = false.obs;

  static const int maxProductImages = 10;

  // New Toggles
  final RxBool isFeatured = false.obs;
  final RxBool isOnSale = false.obs;
  final RxBool isOrganic = false.obs;
  final RxBool isGlutenFree = false.obs;
  final RxBool isVegan = false.obs;

  @override
  void onInit() {
    super.onInit();
    categories.bindStream(CategoryService.to.getCategories());

    if (product != null) {
      nameController.text = product!.name;
      descController.text = product!.description;
      priceController.text = product!.price.toString();
      originalPriceController.text = product!.originalPrice?.toString() ?? '';
      brandController.text = product!.brand;
      barcodeController.text = product!.barcode ?? '';
      selectedCategory.value = product!.category;
      unitController.text = product!.unit;
      stockController.text = product!.stockQuantity.toString();

      if (product!.imageUrl.isNotEmpty) {
        imageSlots.add(ProductImageSlot.network(product!.imageUrl));
      }
      for (final u in product!.additionalImages) {
        if (u.isNotEmpty) {
          imageSlots.add(ProductImageSlot.network(u));
        }
      }

      isFeatured.value = product!.isFeatured;
      isOnSale.value = product!.isOnSale;
      isOrganic.value = product!.isOrganic;
      isGlutenFree.value = product!.isGlutenFree;
      isVegan.value = product!.isVegan;
    }
  }

  void removeImage(int index) {
    if (index < 0 || index >= imageSlots.length) return;
    imageSlots.removeAt(index);
  }

  void moveUp(int index) {
    if (index <= 0) return;
    final item = imageSlots.removeAt(index);
    imageSlots.insert(index - 1, item);
  }

  void moveDown(int index) {
    if (index >= imageSlots.length - 1) return;
    final item = imageSlots.removeAt(index);
    imageSlots.insert(index + 1, item);
  }

  Future<void> pickAndCrop(ImageSource source) async {
    if (imageSlots.length >= maxProductImages) {
      Get.snackbar('Limit', 'Maximum $maxProductImages photos per product',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    try {
      final raw = await StorageService.to.pickImage(source, imageQuality: 100);
      if (raw == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: raw.path,
        aspectRatio: null,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 92,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop image',
            toolbarColor: const Color(0xFF1E1E1E),
            toolbarWidgetColor: Colors.amber,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: 'Crop image',
            aspectRatioLockEnabled: false,
          ),
        ],
      );

      if (cropped != null) {
        imageSlots.add(ProductImageSlot.local(File(cropped.path)));
      }
    } catch (e, st) {
      debugPrint('pickAndCrop error: $e\n$st');
      Get.snackbar('Image crop failed', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white, duration: const Duration(seconds: 5));
    }
  }

  Future<void> addNewCategory() async {
    final newCatController = TextEditingController();
    await Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Add Category', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: newCatController,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Category Name',
            labelStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('CANCEL', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () async {
              if (newCatController.text.isNotEmpty) {
                await CategoryService.to.addCategory(newCatController.text);
                selectedCategory.value = newCatController.text;
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('ADD', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Future<void> saveProduct() async {
    if (nameController.text.isEmpty || priceController.text.isEmpty || selectedCategory.value.isEmpty) {
      Get.snackbar('Error', 'Please fill required fields (Name, Price, Category)',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;

      final List<String> uploadedUrls = [];
      for (final slot in imageSlots) {
        if (slot.isNetwork) {
          uploadedUrls.add(slot.networkUrl!);
        } else if (slot.localFile != null) {
          final url = await StorageService.to.uploadProductImage(slot.localFile!);
          uploadedUrls.add(url);
        }
      }

      final String mainImageUrl = uploadedUrls.isNotEmpty ? uploadedUrls.first : '';
      final List<String> additional =
          uploadedUrls.length > 1 ? uploadedUrls.sublist(1) : [];

      final price = double.parse(priceController.text);
      final originalPrice =
          originalPriceController.text.isNotEmpty ? double.parse(originalPriceController.text) : null;
      double? discountPercentage;

      if (originalPrice != null && originalPrice > price) {
        discountPercentage = ((originalPrice - price) / originalPrice) * 100;
        isOnSale.value = true;
      }

      final newProduct = ProductModel(
        id: product?.id ?? const Uuid().v4(),
        name: nameController.text,
        description: descController.text,
        price: price,
        originalPrice: originalPrice,
        discountPercentage: discountPercentage,
        category: selectedCategory.value,
        subcategory: product?.subcategory ?? '',
        imageUrl: mainImageUrl,
        additionalImages: additional,
        unit: unitController.text,
        stockQuantity: double.parse(stockController.text),
        isAvailable: product?.isAvailable ?? true,
        isFeatured: isFeatured.value,
        isOnSale: isOnSale.value,
        isOrganic: isOrganic.value,
        isGlutenFree: isGlutenFree.value,
        isVegan: isVegan.value,
        brand: brandController.text,
        barcode: barcodeController.text.isEmpty ? null : barcodeController.text,
        createdAt: product?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (product == null) {
        await ProductService.to.addProduct(newProduct);
      } else {
        await ProductService.to.updateProduct(newProduct);
      }

      Get.back();
      Get.snackbar('Success', 'Product saved successfully',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}

class EditProductScreen extends StatelessWidget {
  final ProductModel? product;
  const EditProductScreen({super.key, this.product});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditProductController(product: product));

    return Scaffold(
      appBar: AppBar(
        title: Text(product == null ? 'Add Product' : 'Edit Product'),
        actions: [
          Obx(() => controller.isLoading.value
              ? const Center(
                  child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(color: Colors.amber),
                ))
              : IconButton(icon: const Icon(Icons.check), onPressed: controller.saveProduct)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageSection(controller),
            const SizedBox(height: 32),
            _buildTextField(controller.nameController, 'Product Name *', Icons.shopping_bag),
            _buildTextField(controller.descController, 'Description', Icons.description, maxLines: 3),
            const Text('Category *', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            _buildCategorySelector(controller),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(controller.priceController, 'Current Price (₹) *', Icons.currency_rupee,
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildTextField(controller.originalPriceController, 'Original Price (₹)', Icons.price_change,
                        keyboardType: TextInputType.number)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildTextField(controller.brandController, 'Brand Name', Icons.branding_watermark)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField(controller.unitController, 'Unit (e.g. kg, pkt) *', Icons.scale)),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: _buildTextField(controller.stockController, 'Stock Quantity *', Icons.inventory,
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField(controller.barcodeController, 'Barcode/SKU', Icons.qr_code_scanner)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Product Badges', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildToggleButton(controller.isFeatured, 'Featured', Icons.star),
                _buildToggleButton(controller.isOrganic, 'Organic', Icons.eco),
                _buildToggleButton(controller.isVegan, 'Vegan', Icons.set_meal_outlined),
                _buildToggleButton(controller.isGlutenFree, 'Gluten-Free', Icons.no_food),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton(RxBool value, String label, IconData icon) {
    return Obx(() => FilterChip(
          label: Text(label),
          selected: value.value,
          onSelected: (val) => value.value = val,
          avatar: Icon(icon, size: 16, color: value.value ? Colors.black : Colors.amber),
          selectedColor: Colors.amber,
          backgroundColor: Colors.white.withAlpha(10),
          labelStyle: TextStyle(color: value.value ? Colors.black : Colors.white),
          checkmarkColor: Colors.black,
        ));
  }

  Widget _buildCategorySelector(EditProductController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.05 * 255).toInt()),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.category, color: Colors.amber),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedCategory.value.isEmpty ? null : controller.selectedCategory.value,
                    hint: const Text('Select Category', style: TextStyle(color: Colors.grey)),
                    dropdownColor: const Color(0xFF1E1E1E),
                    isExpanded: true,
                    style: const TextStyle(color: Colors.white),
                    items: controller.categories.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) controller.selectedCategory.value = val;
                    },
                  ),
                )),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.amber),
            onPressed: controller.addNewCategory,
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(EditProductController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Photos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
            Obx(() => Text(
                  '${controller.imageSlots.length}/${EditProductController.maxProductImages}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                )),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'First photo is the main image. Add more for gallery. You will crop each photo yourself.',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.imageSlots.isEmpty) {
            return _emptyImagePlaceholder(controller);
          }
          return Column(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withAlpha((0.3 * 255).toInt())),
                ),
                clipBehavior: Clip.antiAlias,
                child: _mainPreview(controller.imageSlots.first),
              ),
              const SizedBox(height: 12),
              ...List.generate(controller.imageSlots.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _imageRow(controller, i),
                );
              }),
            ],
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _showImageSourceSheet(controller),
          icon: const Icon(Icons.add_photo_alternate, color: Colors.amber),
          label: const Text('Add photo', style: TextStyle(color: Colors.amber)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.amber),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ],
    );
  }

  Widget _mainPreview(ProductImageSlot slot) {
    if (slot.localFile != null) {
      return Image.file(slot.localFile!, fit: BoxFit.contain);
    }
    if (slot.isNetwork) {
      return Image.network(slot.networkUrl!, fit: BoxFit.contain, loadingBuilder: (c, w, p) {
        if (p == null) return w;
        return const Center(child: CircularProgressIndicator(color: Colors.amber));
      });
    }
    return const SizedBox.shrink();
  }

  Widget _thumbnail(ProductImageSlot slot, {double size = 64}) {
    if (slot.localFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(slot.localFile!, width: size, height: size, fit: BoxFit.cover),
      );
    }
    if (slot.isNetwork) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(slot.networkUrl!, width: size, height: size, fit: BoxFit.cover),
      );
    }
    return SizedBox(width: size, height: size);
  }

  Widget _imageRow(EditProductController controller, int i) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.05 * 255).toInt()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          _thumbnail(controller.imageSlots[i]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              i == 0 ? 'Main image' : 'Image ${i + 1}',
              style: TextStyle(color: i == 0 ? Colors.amber : Colors.white70, fontWeight: i == 0 ? FontWeight.bold : null),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_upward, size: 20),
            color: i > 0 ? Colors.amber : Colors.grey,
            onPressed: i > 0 ? () => controller.moveUp(i) : null,
            tooltip: 'Move up',
          ),
          IconButton(
            icon: const Icon(Icons.arrow_downward, size: 20),
            color: i < controller.imageSlots.length - 1 ? Colors.amber : Colors.grey,
            onPressed: i < controller.imageSlots.length - 1 ? () => controller.moveDown(i) : null,
            tooltip: 'Move down',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => controller.removeImage(i),
            tooltip: 'Remove',
          ),
        ],
      ),
    );
  }

  Widget _emptyImagePlaceholder(EditProductController controller) {
    return GestureDetector(
      onTap: () => _showImageSourceSheet(controller),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.withAlpha((0.3 * 255).toInt())),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_rounded, size: 50, color: Colors.amber),
            SizedBox(height: 8),
            Text('Add product photos', style: TextStyle(color: Colors.grey)),
            Text('(crop after you pick)', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _showImageSourceSheet(EditProductController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Image Source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.amber),
              title: const Text('Camera'),
              onTap: () {
                Get.back();
                controller.pickAndCrop(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.amber),
              title: const Text('Gallery'),
              onTap: () {
                Get.back();
                controller.pickAndCrop(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          prefixIcon: Icon(icon, color: Colors.amber),
          filled: true,
          fillColor: Colors.white.withAlpha((0.05 * 255).toInt()),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.amber, width: 1)),
        ),
      ),
    );
  }
}
