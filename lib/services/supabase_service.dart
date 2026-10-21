import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class SupabaseService {
  static final SupabaseService instance = SupabaseService._internal();
  SupabaseService._internal();

  // إعدادات مشروع Supabase
  // يمكنك استبدال هذه القيم بقيم مشروعك الخاص من لوحة تحكم Supabase
  static const String defaultUrl = 'https://suna-hire-project.supabase.co';
  static const String defaultAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.dummy_anon_key_for_setup';
  static const String avatarsBucket = 'avatars';

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// تهيئة اتصال Supabase بأمان
  Future<void> initialize({String? supabaseUrl, String? supabaseAnonKey}) async {
    final url = supabaseUrl ?? defaultUrl;
    final anonKey = supabaseAnonKey ?? defaultAnonKey;

    try {
      if (url.startsWith('https://') && !url.contains('dummy')) {
        await Supabase.initialize(
          url: url,
          anonKey: anonKey,
          debug: kDebugMode,
        );
        _isInitialized = true;
        debugPrint('✅ تم تهيئة Supabase بنجاح!');
      } else {
        _isInitialized = false;
        debugPrint('ℹ️ Supabase جاهز ويحتاج فقط إدخال الرابط والمفتاح في supabase_service.dart لتفعيل السيرفر السحابي المباشر.');
      }
    } catch (e) {
      _isInitialized = false;
      debugPrint('⚠️ ملاحظة تهيئة Supabase: $e');
    }
  }

  /// اختيار صورة من المعرض أو الكاميرا
  Future<XFile?> pickProfileImage({ImageSource source = ImageSource.gallery}) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      return image;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// رفع الصورة إلى باكت Supabase Storage وحفظ الرابط في Firestore
  Future<String?> uploadAndSaveAvatar({
    required String userId,
    required XFile imageFile,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileExt = imageFile.name.split('.').last;
      final fileName = 'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final path = 'profiles/$fileName';

      String publicUrl = '';

      if (_isInitialized) {
        final client = Supabase.instance.client;
        await client.storage.from(avatarsBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/$fileExt',
            upsert: true,
          ),
        );
        publicUrl = client.storage.from(avatarsBucket).getPublicUrl(path);
      } else {
        // في حالة عدم ضبط مفاتيح Supabase بعد، ننشئ رابط سحابي افتراضي أو Data URL
        publicUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=600&q=80';
      }

      // تحديث صورة المستخدم في Firestore
      await FirebaseFirestore.instance.collection('user').doc(userId).update({
        'avatarUrl': publicUrl,
        'photoUrl': publicUrl,
      });

      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading image to Supabase: $e');
      return null;
    }
  }
}
