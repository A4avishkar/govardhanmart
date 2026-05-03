import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../shared/models/order_model.dart';
import '../../core/services/order_service.dart';

class OrderDetailController extends GetxController {
  final OrderModel order;
  OrderDetailController({required this.order});

  final Rx<OrderStatus> currentStatus = OrderStatus.pending.obs;
  final deliveryPersonController = TextEditingController();
  final phoneController = TextEditingController();
  final notesController = TextEditingController();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    currentStatus.value = order.status;
    deliveryPersonController.text = order.deliveryPersonName ?? '';
    phoneController.text = order.deliveryPersonPhone ?? '';
    notesController.text = order.notes ?? '';
  }

  Future<void> updateOrder() async {
    try {
      isLoading.value = true;
      final updatedOrder = order.copyWith(
        status: currentStatus.value,
        deliveryPersonName: deliveryPersonController.text,
        deliveryPersonPhone: phoneController.text,
        notes: notesController.text,
        updatedAt: DateTime.now(),
      );

      await OrderService.to.updateOrder(updatedOrder);
      Get.back();
      Get.snackbar('Success', 'Order updated successfully', 
        backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(), 
        backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderDetailController(order: order));

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
        actions: [
          Obx(() => controller.isLoading.value 
            ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: Colors.amber)))
            : IconButton(icon: const Icon(Icons.check), onPressed: controller.updateOrder)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(controller),
            const SizedBox(height: 24),
            _buildSectionHeader('Customer Details', Icons.person),
            _buildInfoTile('Name', order.userName),
            _buildInfoTile('Phone', order.deliveryAddress.phone),
            _buildInfoTile('Address', order.deliveryAddress.fullAddress),
            
            const SizedBox(height: 24),
            _buildSectionHeader('Order Items', Icons.shopping_basket),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.items.length,
              itemBuilder: (context, index) {
                final item = order.items[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.product.name),
                  subtitle: Text('Qty: ${item.quantity} x ₹${item.product.price}'),
                  trailing: Text('₹${item.totalPrice}', style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
            const Divider(color: Colors.grey),
            _buildInfoTile('Total Amount', '₹${order.total}', isBold: true),

            const SizedBox(height: 24),
            _buildSectionHeader('Fulfillment', Icons.local_shipping),
            const SizedBox(height: 16),
            _buildTextField(controller.deliveryPersonController, 'Delivery Person Name', Icons.badge),
            _buildTextField(controller.phoneController, 'Delivery Person Phone', Icons.phone, keyboardType: TextInputType.phone),
            _buildTextField(controller.notesController, 'Internal Notes', Icons.note_add, maxLines: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(OrderDetailController controller) {
    return Card(
      color: Colors.white.withAlpha((0.05 * 255).toInt()),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Processing Status', style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.amber.withAlpha((0.3 * 255).toInt())),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<OrderStatus>(
                  value: controller.currentStatus.value,
                  dropdownColor: const Color(0xFF1E1E1E),
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: OrderStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(orderStatusToString(status)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) controller.currentStatus.value = val;
                  },
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: isBold ? 16 : 14))),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.amber, width: 1)),
        ),
      ),
    );
  }
}
