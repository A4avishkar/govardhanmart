import 'package:flutter/material.dart';
import 'package:get/get.dart';
// Core imports
import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';
import 'core/services/product_service.dart';
import 'core/services/order_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/owner_config_service.dart';
import 'core/services/category_service.dart';
import 'core/services/carousel_service.dart';
import 'core/services/support_service.dart';
import 'core/services/fcm_service.dart';
import 'core/services/user_service.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Get.put(AuthService());
  Get.put(ProductService());
  Get.put(OrderService());
  await Get.put(OwnerConfigService()).init();
  Get.put(StorageService());
  final categoryService = Get.put(CategoryService());
  Get.put(CarouselService());
  Get.put(SupportService());
  Get.put(UserService());
  await Get.put(FCMService()).init();
  await categoryService.seedCategories();
  runApp(const OwnerApp());
}

class OwnerApp extends StatelessWidget {
  const OwnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Govardhan Mart Owner',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: Obx(() => 
        AuthService.to.user != null ? const DashboardScreen() : const LoginScreen()
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final authService = AuthService.to;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_rounded, size: 100, color: Colors.amber),
              const SizedBox(height: 24),
              const Text(
                'MANAGER ACCESS',
                style: TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 2,
                  color: Colors.white
                ),
              ),
              const SizedBox(height: 48),
              _buildTextField(emailController, 'Owner Email', Icons.email_outlined),
              const SizedBox(height: 16),
              _buildTextField(passwordController, 'Key Password', Icons.lock_outline, obscure: true),
              const SizedBox(height: 32),
              Obx(() => ElevatedButton(
                onPressed: authService.isLoading.value 
                  ? null 
                  : () => authService.login(emailController.text, passwordController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: authService.isLoading.value
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text('AUTHORIZE ACCESS', style: TextStyle(fontWeight: FontWeight.bold)),
              )),
              const SizedBox(height: 16),
              const Text('OR', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: authService.isLoading.value ? null : authService.signInWithGoogle,
                icon: Image.network('https://upload.wikimedia.org/wikipedia/commons/c/c1/Google_%22G%22_logo.svg', height: 20),
                label: const Text('SIGN IN WITH GOOGLE', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Only authorized personnel can access the shop dashboard.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.amber),
        filled: true,
        fillColor: Colors.white.withAlpha((0.05 * 255).toInt()),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
