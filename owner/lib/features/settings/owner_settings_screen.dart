import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/owner_config_service.dart';
import '../../core/services/fcm_service.dart';

class OwnerSettingsScreen extends StatefulWidget {
  const OwnerSettingsScreen({super.key});

  @override
  State<OwnerSettingsScreen> createState() => _OwnerSettingsScreenState();
}

class _OwnerSettingsScreenState extends State<OwnerSettingsScreen> {
  late final TextEditingController _secretController;
  late final TextEditingController _supabaseAnonKeyController;
  late final TextEditingController _supabaseUrlController;

  @override
  void initState() {
    super.initState();
    _secretController = TextEditingController(
      text: OwnerConfigService.to.ownerSharedSecret.value,
    );
    _supabaseAnonKeyController = TextEditingController(
      text: OwnerConfigService.to.supabaseAnonKey.value,
    );
    _supabaseUrlController = TextEditingController(
      text: OwnerConfigService.to.supabaseUrl.value,
    );
  }

  @override
  void dispose() {
    _secretController.dispose();
    _supabaseAnonKeyController.dispose();
    _supabaseUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await OwnerConfigService.to.saveOwnerSharedSecret(_secretController.text);
    await OwnerConfigService.to.saveSupabaseAnonKey(_supabaseAnonKeyController.text);
    await OwnerConfigService.to.saveSupabaseUrl(_supabaseUrlController.text);
    if (!mounted) return;
    Get.snackbar(
      'Saved',
      'Owner settings saved successfully.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  Future<void> _requestNotificationPermission() async {
    final settings = await Get.find<FCMService>().requestPermission();
    if (!mounted) return;

    final status = settings.authorizationStatus;
    final granted = status.name == 'authorized' || status.name == 'provisional';
    Get.snackbar(
      granted ? 'Notifications Enabled' : 'Notifications Disabled',
      granted
          ? 'Push notifications are now allowed on this device.'
          : 'Please allow notifications from device settings.',
      backgroundColor: granted ? Colors.green : Colors.orange,
      colorText: Colors.white,
    );
  }

  Future<void> _testNotificationSetup() async {
    final fcmService = Get.find<FCMService>();
    final hasPermission = await fcmService.isPermissionGranted();
    if (!hasPermission) {
      Get.snackbar(
        'Permission Required',
        'Please allow notification permission first.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    await fcmService.ensureOwnerNotificationsEnabled();
    final token = await fcmService.getToken();
    final isTokenReady = token != null && token.isNotEmpty;

    Get.snackbar(
      isTokenReady ? 'Notification Setup Ready' : 'Token Not Ready',
      isTokenReady
          ? 'Device is registered for owner push notifications.'
          : 'FCM token is not available yet. Try again in a few seconds.',
      backgroundColor: isTokenReady ? Colors.green : Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Owner Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Owner Shared Secret',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Used for secure image upload/delete APIs. Save it once here to avoid passing --dart-define every run.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _secretController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'OWNER_SHARED_SECRET',
              hintText: 'Enter owner shared secret',
              prefixIcon: const Icon(Icons.key),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          const Text(
            'Supabase Edge Function Authorization',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Required for upload/delete image Edge Function calls.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _supabaseAnonKeyController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'SUPABASE_ANON_KEY',
              hintText: 'Enter SUPABASE_ANON_KEY (publishable key)',
              prefixIcon: const Icon(Icons.vpn_key),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _supabaseUrlController,
            decoration: InputDecoration(
              labelText: 'SUPABASE_URL (optional)',
              hintText: 'Leave empty to use default URL in code',
              prefixIcon: const Icon(Icons.link),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Save Settings'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          const Text(
            'Notifications',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Allow permission and test push setup for owner order alerts.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _requestNotificationPermission,
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Allow Notification Permission'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _testNotificationSetup,
            icon: const Icon(Icons.notification_important_outlined),
            label: const Text('Test Notification Setup'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }
}
