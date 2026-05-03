import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/order_service.dart';
import '../../core/services/auth_service.dart';
import '../../shared/models/order_model.dart';
import '../../features/inventory/inventory_screen.dart';
import '../../features/orders/order_detail_screen.dart';
import '../../features/marketing/banner_management_screen.dart';
import '../../features/support/support_inbox_screen.dart';
import '../../features/settings/owner_settings_screen.dart';
import '../../features/users/users_list_screen.dart';

class DashboardController extends GetxController {
  final OrderService _orderService = Get.find();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxInt selectedIndex = 0.obs;
  final RxSet<String> selectedOrderIds = <String>{}.obs;
  
  @override
  void onInit() {
    super.onInit();
    orders.bindStream(_orderService.getLiveOrders());
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    if (index != 2) {
      clearOrderSelection();
    }
  }

  int get pendingOrdersCount => orders.where((o) => o.status == OrderStatus.pending).length;
  double get todayRevenue => orders
      .where((o) => o.createdAt.day == DateTime.now().day)
      .fold(0.0, (sum, o) => sum + o.total);
  bool get hasSelectedOrders => selectedOrderIds.isNotEmpty;
  bool get isAllOrdersSelected =>
      orders.isNotEmpty && selectedOrderIds.length == orders.length;

  static DashboardController get to => Get.find<DashboardController>();

  void toggleOrderSelection(String orderId) {
    if (selectedOrderIds.contains(orderId)) {
      selectedOrderIds.remove(orderId);
    } else {
      selectedOrderIds.add(orderId);
    }
  }

  bool isOrderSelected(String orderId) => selectedOrderIds.contains(orderId);

  void selectAllOrders() {
    selectedOrderIds.addAll(orders.map((order) => order.id));
  }

  void clearOrderSelection() {
    selectedOrderIds.clear();
  }

  Future<void> deleteSelectedOrders() async {
    final orderIds = selectedOrderIds.toList();
    if (orderIds.isEmpty) return;

    try {
      await _orderService.deleteOrders(orderIds);
      selectedOrderIds.clear();
      Get.snackbar(
        'Deleted',
        '${orderIds.length} order(s) deleted successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete selected orders',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    final List<Widget> screens = [
      const DashboardHomeView(),
      const InventoryScreen(),
      const OrdersListView(),
      const UsersListScreen(),
    ];

    return Scaffold(
      body: Obx(() => screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTab,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_rounded), label: 'Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Users'),
        ],
      )),
    );
  }
}

class DashboardHomeView extends StatelessWidget {
  const DashboardHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardController.to;

    return Scaffold(
      appBar: AppBar(
        title: const Text('STORE MANAGER'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.to(() => const OwnerSettingsScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.to.logout(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(),
            const SizedBox(height: 32),
            _buildStatsGrid(controller),
            const SizedBox(height: 32),
            _buildSectionHeader('Management', Icons.settings_suggest),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildQuickActionCard('Banners', Icons.photo_library, Colors.blue, () => Get.to(() => const BannerManagementScreen()))),
                const SizedBox(width: 16),
                Expanded(child: _buildQuickActionCard('Support', Icons.support_agent, Colors.purple, () => Get.to(() => const SupportInboxScreen()))),
              ],
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('Live Orders', Icons.flash_on),
            const SizedBox(height: 16),
            Obx(() => ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.orders.take(3).length,
              itemBuilder: (context, index) {
                final order = controller.orders[index];
                return _buildOrderCard(order);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, Owner',
          style: TextStyle(color: Colors.grey[400], fontSize: 16),
        ),
        const Text(
          'Govardhan Mart Status',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(DashboardController controller) {
    return Obx(() => GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Pending', '${controller.pendingOrdersCount}', Colors.orange),
        _buildStatCard('Revenue', '₹${controller.todayRevenue.toStringAsFixed(0)}', Colors.green),
      ],
    ));
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amber),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class OrdersListView extends StatelessWidget {
  const OrdersListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardController.to;

    return Obx(() {
      final hasSelection = controller.hasSelectedOrders;
      final totalOrders = controller.orders.length;

      return Scaffold(
        appBar: AppBar(
          title: Text(hasSelection
              ? '${controller.selectedOrderIds.length} selected'
              : 'All Orders'),
          actions: [
            if (totalOrders > 0)
              TextButton(
                onPressed: controller.isAllOrdersSelected
                    ? controller.clearOrderSelection
                    : controller.selectAllOrders,
                child: Text(
                  controller.isAllOrdersSelected ? 'Unselect All' : 'Select All',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            if (hasSelection)
              IconButton(
                tooltip: 'Delete selected orders',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final shouldDelete = await Get.dialog<bool>(
                    AlertDialog(
                      title: const Text('Delete selected orders?'),
                      content: Text(
                        'This will permanently delete ${controller.selectedOrderIds.length} selected order(s).',
                      ),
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

                  if (shouldDelete == true) {
                    await controller.deleteSelectedOrders();
                  }
                },
              ),
          ],
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.orders.length,
          itemBuilder: (context, index) {
            final order = controller.orders[index];
            return _buildOrderCard(
              order,
              showSelection: true,
              isSelected: controller.isOrderSelected(order.id),
              onSelectionChanged: (_) => controller.toggleOrderSelection(order.id),
            );
          },
        ),
      );
    });
  }
}

Widget _buildOrderCard(
  OrderModel order, {
  bool showSelection = false,
  bool isSelected = false,
  ValueChanged<bool?>? onSelectionChanged,
}) {
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 8),
    child: InkWell(
      onTap: () => Get.to(() => OrderDetailScreen(order: order)),
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        leading: showSelection
            ? Checkbox(
                value: isSelected,
                onChanged: onSelectionChanged,
              )
            : null,
        title: Text('Order #${order.id.substring(0, 5)}'),
        subtitle: Text('Total: ₹${order.total}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: order.statusColor.withAlpha((0.2 * 255).toInt()),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(orderStatusToString(order.status), style: TextStyle(color: order.statusColor)),
        ),
      ),
    ),
  );
}

