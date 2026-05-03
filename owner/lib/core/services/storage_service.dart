import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'owner_config_service.dart';

class StorageService extends GetxService {
  final ImagePicker _picker = ImagePicker();

  static StorageService get to => Get.find();

  /// Public project URL (not secret). Override per environment with `--dart-define=SUPABASE_URL=...`.
  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://wdlxohjnzgedygkqwsja.supabase.co',
  );
  static const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _supabaseBucket = String.fromEnvironment('SUPABASE_IMAGES_BUCKET', defaultValue: 'images');
  /// Optional full URL to the images Edge Function. If empty, built as `$SUPABASE_URL/functions/v1/$name`.
  static const String _imagesAdminFunctionUrl = String.fromEnvironment('SUPABASE_IMAGES_ADMIN_FUNCTION_URL', defaultValue: '');
  static const String _imagesAdminFunctionName = String.fromEnvironment('SUPABASE_IMAGES_ADMIN_FUNCTION_NAME', defaultValue: 'swift-function');
  static const String _ownerSharedSecret = String.fromEnvironment('OWNER_SHARED_SECRET', defaultValue: '');
  // Backward-compatible fallback for misspelled define.
  static const String _ownerSharedSecrect = String.fromEnvironment('OWNER_SHARED_SECRECT', defaultValue: '');

  String _resolveSupabaseUrl() {
    final settingsUrl = OwnerConfigService.to.supabaseUrl.value.trim();
    if (settingsUrl.isNotEmpty) return settingsUrl;
    return _supabaseUrl.trim();
  }

  String _resolveSupabaseAnonKey() {
    final settingsKey = OwnerConfigService.to.supabaseAnonKey.value.trim();
    if (settingsKey.isNotEmpty) return settingsKey;
    return _supabaseAnonKey.trim();
  }

  SupabaseClient get _supabase {
    final url = _resolveSupabaseUrl();
    final anonKey = _resolveSupabaseAnonKey();
    try {
      return Supabase.instance.client;
    } catch (_) {
      if (url.isEmpty || anonKey.isEmpty) {
        throw Exception(
          'Supabase is not initialized and SUPABASE_URL / SUPABASE_ANON_KEY are missing. '
          'Save SUPABASE_ANON_KEY in Owner app -> Home -> Settings.',
        );
      }
      return SupabaseClient(url, anonKey);
    }
  }

  /// Picks an image from Gallery or Camera (high quality; compress after crop if needed).
  Future<File?> pickImage(ImageSource source, {int imageQuality = 100}) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: imageQuality,
    );
    
    if (image != null) {
      return File(image.path);
    }
    return null;
  }

  /// Uploads a file and returns a public URL.
  ///
  /// Owner app uses an Edge Function so only owner can upload.
  Future<String> uploadProductImage(File file) async {
    return _uploadViaEdgeFunction(file, folder: 'products');
  }

  Future<String> uploadCarouselImage(File file) async {
    return _uploadViaEdgeFunction(file, folder: 'carousels');
  }

  Future<String> uploadProfileImage(File file, {required String firebaseUid}) async {
    // Keep existing naming convention from plan: profiles/{firebaseUid}.jpg
    return _uploadViaEdgeFunction(file, explicitPath: 'profiles/$firebaseUid.jpg');
  }

  Future<void> deleteImageByUrl(String imageUrl) async {
    final path = _tryParseSupabasePublicObjectPath(imageUrl, bucket: _supabaseBucket);
    if (path == null || path.isEmpty) {
      print('StorageService: Could not parse Supabase path from URL; skipping delete: $imageUrl');
      return;
    }
    await _deleteViaEdgeFunction(path);
  }

  String _resolvedImagesAdminFunctionUrl() {
    if (_imagesAdminFunctionUrl.isNotEmpty) return _imagesAdminFunctionUrl;
    final url = _resolveSupabaseUrl();
    if (url.isEmpty) return '';
    return '$url/functions/v1/$_imagesAdminFunctionName';
  }

  /// Supabase gateway requires `Authorization: Bearer <anon|publishable key>` to invoke Edge Functions.
  String _functionAuthHeaders() {
    final anonKey = _resolveSupabaseAnonKey();
    if (anonKey.isEmpty) {
      throw Exception(
        'Missing SUPABASE_ANON_KEY (publishable key). '
        'Open Owner app -> Home -> Settings and save SUPABASE_ANON_KEY.',
      );
    }
    return 'Bearer $anonKey';
  }

  Future<String> _uploadViaEdgeFunction(File file, {String? folder, String? explicitPath}) async {
    final exists = await file.exists();
    if (!exists) {
      throw Exception('Local file does not exist at path: ${file.path}');
    }

    final functionUrl = _resolvedImagesAdminFunctionUrl();
    if (functionUrl.isEmpty) {
      throw Exception(
        'Missing Edge Function URL. Provide SUPABASE_IMAGES_ADMIN_FUNCTION_URL (or SUPABASE_URL + SUPABASE_IMAGES_ADMIN_FUNCTION_NAME).',
      );
    }
    final ownerSecret = await _resolveOwnerSharedSecret();

    final String path;
    if (explicitPath != null) {
      path = explicitPath;
    } else {
      final String fileName = '${const Uuid().v4()}.jpg';
      path = '${folder ?? 'uploads'}/$fileName';
    }

    final parts = path.split('/');
    final filename = parts.isNotEmpty ? parts.last : path;
    final resolvedFolder = parts.length > 1 ? parts.sublist(0, parts.length - 1).join('/') : (folder ?? 'uploads');

    final bytes = await file.readAsBytes();
    final base64Data = base64Encode(bytes);

    final res = await http
        .post(
          Uri.parse(functionUrl),
          headers: {
            'content-type': 'application/json',
            'Authorization': _functionAuthHeaders(),
            'x-owner-secret': ownerSecret,
          },
          body: jsonEncode({
            'action': 'upload',
            'folder': resolvedFolder,
            'filename': filename,
            'contentType': 'image/jpeg',
            'base64': base64Data,
          }),
        )
        .timeout(const Duration(seconds: 60));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Image upload failed (${res.statusCode}): ${res.body}');
    }

    final decoded = jsonDecode(res.body);
    final publicUrl = decoded is Map ? (decoded['publicUrl'] as String?) : null;
    if (publicUrl == null || publicUrl.isEmpty) {
      throw Exception('Upload succeeded but no publicUrl returned: ${res.body}');
    }
    return publicUrl;
  }

  Future<void> _deleteViaEdgeFunction(String path) async {
    final functionUrl = _resolvedImagesAdminFunctionUrl();
    if (functionUrl.isEmpty) {
      throw Exception(
        'Missing Edge Function URL. Provide SUPABASE_IMAGES_ADMIN_FUNCTION_URL (or SUPABASE_URL + SUPABASE_IMAGES_ADMIN_FUNCTION_NAME).',
      );
    }
    final ownerSecret = await _resolveOwnerSharedSecret();

    final res = await http
        .post(
          Uri.parse(functionUrl),
          headers: {
            'content-type': 'application/json',
            'Authorization': _functionAuthHeaders(),
            'x-owner-secret': ownerSecret,
          },
          body: jsonEncode({'action': 'delete', 'path': path}),
        )
        .timeout(const Duration(seconds: 30));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Image delete failed (${res.statusCode}): ${res.body}');
    }

    print('StorageService: Image deleted successfully: $path');
  }

  Future<String> _resolveOwnerSharedSecret() async {
    final fromDefine = _ownerSharedSecret.trim();
    if (fromDefine.isNotEmpty) return fromDefine;

    final fromTypoDefine = _ownerSharedSecrect.trim();
    if (fromTypoDefine.isNotEmpty) return fromTypoDefine;

    final fromSettings = OwnerConfigService.to.ownerSharedSecret.value.trim();
    if (fromSettings.isNotEmpty) return fromSettings;

    throw Exception(
      'Missing owner shared secret. Open Owner app -> Home -> Settings and save OWNER_SHARED_SECRET.',
    );
  }

  String? _tryParseSupabasePublicObjectPath(String url, {required String bucket}) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      final publicIdx = segments.indexOf('public');
      if (publicIdx == -1) return null;
      if (publicIdx + 1 >= segments.length) return null;
      if (segments[publicIdx + 1] != bucket) return null;
      final objectPathSegments = segments.sublist(publicIdx + 2);
      if (objectPathSegments.isEmpty) return null;
      return objectPathSegments.join('/');
    } catch (_) {
      return null;
    }
  }
}
