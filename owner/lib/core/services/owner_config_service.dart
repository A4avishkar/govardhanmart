import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OwnerConfigService extends GetxService {
  static const String _ownerSharedSecretKey = 'owner_shared_secret';
  static const String _supabaseUrlKey = 'supabase_url';
  static const String _supabaseAnonKeyKey = 'supabase_anon_key';

  final RxString ownerSharedSecret = ''.obs;
  final RxString supabaseUrl = ''.obs;
  final RxString supabaseAnonKey = ''.obs;

  static OwnerConfigService get to => Get.find<OwnerConfigService>();

  Future<OwnerConfigService> init() async {
    final prefs = await SharedPreferences.getInstance();
    ownerSharedSecret.value = (prefs.getString(_ownerSharedSecretKey) ?? '').trim();
    supabaseUrl.value = (prefs.getString(_supabaseUrlKey) ?? '').trim();
    supabaseAnonKey.value = (prefs.getString(_supabaseAnonKeyKey) ?? '').trim();
    return this;
  }

  Future<void> saveOwnerSharedSecret(String value) async {
    final trimmed = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ownerSharedSecretKey, trimmed);
    ownerSharedSecret.value = trimmed;
  }

  Future<void> saveSupabaseUrl(String value) async {
    final trimmed = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_supabaseUrlKey, trimmed);
    supabaseUrl.value = trimmed;
  }

  Future<void> saveSupabaseAnonKey(String value) async {
    final trimmed = value.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_supabaseAnonKeyKey, trimmed);
    supabaseAnonKey.value = trimmed;
  }
}
