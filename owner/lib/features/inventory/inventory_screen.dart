import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/product_service.dart';
import 'edit_product_screen.dart';
import '../../shared/models/product_model.dart';

class InventoryController extends GetxController {
  final ProductService _productService = Get.find();
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxString selectedStockFilter = 'all'.obs;
  static const double lowStockThreshold = 10;

  @override
  void onInit() {
    super.onInit();
    products.bindStream(_productService.getProducts());
  }

  void toggleVisibility(ProductModel product) {
    _productService.updateProduct(product.copyWith(isAvailable: !product.isAvailable));
  }

  Future<void> deleteProduct(ProductModel product) async {
    try {
      await _productService.deleteProduct(product.id);
      Get.snackbar('Deleted', 'Product "${product.name}" removed successfully',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  List<ProductModel> get filteredProducts {
    switch (selectedStockFilter.value) {
      case 'low':
        return products
            .where((product) =>
                product.stockQuantity > 0 &&
                product.stockQuantity <= lowStockThreshold)
            .toList();
      case 'out':
        return products
            .where((product) => product.stockQuantity <= 0)
            .toList();
      default:
        return products.toList();
    }
  }

  void setStockFilter(String filter) {
    selectedStockFilter.value = filter;
  }
}

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InventoryController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const EditProductScreen()),
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: Obx(() {
        final products = controller.filteredProducts;
        final selectedFilter = controller.selectedStockFilter.value;

        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: selectedFilter == 'all',
                    onSelected: (_) => controller.setStockFilter('all'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Low stock (<= 10)'),
                    selected: selectedFilter == 'low',
                    onSelected: (_) => controller.setStockFilter('low'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Out of stock'),
                    selected: selectedFilter == 'out',
                    onSelected: (_) => controller.setStockFilter('out'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? const Center(child: Text('No products match this filter'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const Divider(color: Colors.grey),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(product.imageUrl),
                            backgroundColor: Colors.transparent,
                          ),
                          title: Text(product.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            'Price: ₹${product.price} | Stock: ${product.stockQuantity}',
                            style: TextStyle(
                              color: product.stockQuantity <= 0
                                  ? Colors.red
                                  : product.stockQuantity <=
                                          InventoryController.lowStockThreshold
                                      ? Colors.orange
                                      : null,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () =>
                                    Get.to(() => EditProductScreen(product: product)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                tooltip: 'Delete product',
                                onPressed: () async {
                                  final confirmed = await Get.dialog<bool>(
                                    AlertDialog(
                                      title: const Text('Delete product?'),
                                      content: Text(
                                          'This permanently deletes "${product.name}" from the database.'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(result: false),
                                          child: const Text('CANCEL'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Get.back(result: true),
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.redAccent),
                                          child: const Text('DELETE'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true) {
                                    await controller.deleteProduct(product);
                                  }
                                },
                              ),
                              Switch(
                                value: product.isAvailable,
                                onChanged: (_) =>
                                    controller.toggleVisibility(product),
                                activeThumbColor: Colors.amber,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}
