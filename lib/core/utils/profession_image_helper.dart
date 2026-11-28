import 'package:flutter/material.dart';

class ProfessionImageHelper {
  // صور احترافية عالية الجودة ومجانية بدون حقوق ملكية (Unsplash Royalty-Free)
  // مصنفة بدقة لكل تخصص هندسي وبرمجي وفني وحرفي

  static const String _defaultProfessional =
      'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=600&q=80';

  static const Map<String, String> _professionImages = {
    // 1. المهندسون بمختلف التخصصات (Engineers)
    'civil_engineer':
        'https://images.unsplash.com/photo-1504307651254-35680f356dfd?auto=format&fit=crop&w=600&q=80', // مهندس مدني في موقع مع خوذة ومخطط
    'architect':
        'https://images.unsplash.com/photo-1531834685032-c34bf0d84c77?auto=format&fit=crop&w=600&q=80', // مهندس معماري وتصميم ديكور
    'electrical_engineer':
        'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=600&q=80', // مهندس كهرباء وشبكات
    'mechanical_engineer':
        'https://images.unsplash.com/photo-1581092335397-9583fe92d232?auto=format&fit=crop&w=600&q=80', // مهندس ميكانيكا وتصنيع

    // 2. المبرمجون ومطورو البرمجيات (Programmers & Tech)
    'programmer':
        'https://images.unsplash.com/photo-1534972195531-a756b1126f24?auto=format&fit=crop&w=600&q=80', // مبرمج أمام الشاشات وأكواد
    'mobile_developer':
        'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=600&q=80', // مطور تطبيقات هاتف
    'web_developer':
        'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=600&q=80', // مطور ويب ومواقع
    'ui_ux_designer':
        'https://images.unsplash.com/photo-1581291518655-9523c932deda?auto=format&fit=crop&w=600&q=80', // مصمم واجهات وتجربة مستخدم

    // 3. الفنانون والرسامون والمصممون (Artists & Designers)
    'artist':
        'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=600&q=80', // رسام وفنان تشكيلي
    'graphic_designer':
        'https://images.unsplash.com/photo-1626785774573-4b799315345d?auto=format&fit=crop&w=600&q=80', // مصمم جرافيك وهويات
    'calligrapher':
        'https://images.unsplash.com/photo-1513364776144-60967b0f800f?auto=format&fit=crop&w=600&q=80', // خطاط ورسم جداري

    // 4. العمال والمهنيون والفنيون (Workers & Technicians)
    'construction_worker':
        'https://images.unsplash.com/photo-1541888946425-d0fbb18f15f6?auto=format&fit=crop&w=600&q=80', // عامل بناء وتشطيبات
    'electrician':
        'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=600&q=80', // فني كهرباء منزلي وصناعي
    'plumber':
        'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?auto=format&fit=crop&w=600&q=80', // سباك وصحي
    'carpenter':
        'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?auto=format&fit=crop&w=600&q=80', // نجار ومطابخ
    'painter':
        'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?auto=format&fit=crop&w=600&q=80', // دهان ونقاش ديكورات
    'hvac_technician':
        'https://images.unsplash.com/photo-1581092918056-0c4c3acd3789?auto=format&fit=crop&w=600&q=80', // فني تكييف وتبريد
  };

  /// استرجاع الصورة المناسبة للتخصص تلقائياً في حال عدم رفع صورة خاصة
  static String getImageForProfession({
    String? customAvatarUrl,
    required String profession,
    String? category,
  }) {
    if (customAvatarUrl != null && customAvatarUrl.trim().isNotEmpty) {
      return customAvatarUrl.trim();
    }

    final p = profession.toLowerCase().trim();
    final c = (category ?? '').toLowerCase().trim();

    // هندسة معمارية وديكور
    if (p.contains('معمار') || p.contains('ديكور') || p.contains('architect') || p.contains('interior')) {
      return _professionImages['architect']!;
    }

    // هندسة مدنية وإنشائية ومواقع
    if (p.contains('مدني') || p.contains('إنشائ') || p.contains('بناء') && p.contains('مهندس') || p.contains('civil') || p.contains('structural')) {
      return _professionImages['civil_engineer']!;
    }

    // هندسة كهرباء أو ميكانيكا
    if (p.contains('مهندس') && p.contains('كهربا')) {
      return _professionImages['electrical_engineer']!;
    }
    if (p.contains('مهندس') && (p.contains('ميكانيك') || p.contains('تكييف'))) {
      return _professionImages['mechanical_engineer']!;
    }

    // أي مهندس آخر عام
    if (p.contains('مهندس') || p.contains('engineer') || c == 'engineers') {
      return _professionImages['civil_engineer']!;
    }

    // برمجة وتطوير تقني
    if (p.contains('تطبيق') || p.contains('flutter') || p.contains('mobile') || p.contains('ios') || p.contains('android')) {
      return _professionImages['mobile_developer']!;
    }
    if (p.contains('ويب') || p.contains('web') || p.contains('front') || p.contains('full stack') || p.contains('backend')) {
      return _professionImages['web_developer']!;
    }
    if (p.contains('ui') || p.contains('ux') || p.contains('واجهات')) {
      return _professionImages['ui_ux_designer']!;
    }
    if (p.contains('برمج') || p.contains('مطور') || p.contains('كود') || p.contains('program') || p.contains('developer') || c == 'programmers') {
      return _professionImages['programmer']!;
    }

    // فنون، رسم، وتصميم
    if (p.contains('خطاط') || p.contains('جدار')) {
      return _professionImages['calligrapher']!;
    }
    if (p.contains('جرافيك') || p.contains('graphic')) {
      return _professionImages['graphic_designer']!;
    }
    if (p.contains('رسام') || p.contains('فنان') || p.contains('رسم') || p.contains('لوحات') || p.contains('art') || c == 'artists') {
      return _professionImages['artist']!;
    }

    // الحرف والفنيون والعمال
    if (p.contains('كهربا') || p.contains('electric')) {
      return _professionImages['electrician']!;
    }
    if (p.contains('سباك') || p.contains('صحي') || p.contains('plumb')) {
      return _professionImages['plumber']!;
    }
    if (p.contains('نجار') || p.contains('خشب') || p.contains('carpenter')) {
      return _professionImages['carpenter']!;
    }
    if (p.contains('دهان') || p.contains('نقاش') || p.contains('paint')) {
      return _professionImages['painter']!;
    }
    if (p.contains('تكييف') || p.contains('تبريد') || p.contains('hvac') || p.contains('ac')) {
      return _professionImages['hvac_technician']!;
    }
    if (p.contains('عامل') || p.contains('بناء') || p.contains('تشطيب') || p.contains('worker') || c == 'workers') {
      return _professionImages['construction_worker']!;
    }

    return _defaultProfessional;
  }

  /// خلفية غلاف مناسبة للتصنيف في بروفايل المحترف
  static String getCoverImageForCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'engineers':
      case 'مهندسون':
        return 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=1000&q=80'; // أبراج وعمارة حديثة
      case 'programmers':
      case 'مبرمجون':
        return 'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?auto=format&fit=crop&w=1000&q=80'; // خلفية تكنولوجية
      case 'artists':
      case 'فنانون':
        return 'https://images.unsplash.com/photo-1547891654-e66ed7ebb968?auto=format&fit=crop&w=1000&q=80'; // ألوان فنية راقية
      case 'workers':
      case 'عمال وفنيون':
      default:
        return 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=1000&q=80'; // ورش ومشاريع معمارية
    }
  }
}

/// صورة دائرية للمحترف: صورته إن وجدت، وإلا صورة تعبّر عن مهنته.
class ProfessionalAvatar extends StatelessWidget {
  const ProfessionalAvatar({
    super.key,
    required this.name,
    this.avatarUrl = '',
    this.profession = '',
    this.category = '',
    this.radius = 24,
    this.fallbackColor = const Color(0xFFF59E0B),
    this.fallbackTextColor = const Color(0xFF0F172A),
  });

  final String name;
  final String avatarUrl;
  final String profession;
  final String category;
  final double radius;
  final Color fallbackColor;
  final Color fallbackTextColor;

  @override
  Widget build(BuildContext context) {
    final imageUrl = ProfessionImageHelper.getImageForProfession(
      customAvatarUrl: avatarUrl,
      profession: profession,
      category: category,
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: fallbackColor,
      child: ClipOval(
        child: Image.network(
          imageUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Center(child: CircularProgressIndicator(strokeWidth: 2, color: fallbackTextColor));
          },
          errorBuilder: (context, error, stack) {
            return Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'م',
                style: TextStyle(fontSize: radius * 0.85, fontWeight: FontWeight.bold, color: fallbackTextColor),
              ),
            );
          },
        ),
      ),
    );
  }
}
