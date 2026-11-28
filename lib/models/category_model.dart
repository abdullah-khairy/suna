import 'package:flutter/material.dart';

class ServiceCategory {
  final String id;
  final String name;
  final IconData icon;
  final String description;

  const ServiceCategory({required this.id, required this.name, required this.icon, this.description = ''});

  /// تصنيفات الطلبات / الخدمات (القائمة المستخدمة في صفحة الطلبات والتسجيل)
  static const List<ServiceCategory> defaultCategories = [
    ServiceCategory(id: 'programming', name: 'برمجة وتطوير تقني', icon: Icons.code, description: 'تطوير مواقع، تطبيقات جوال، أنظمة ومتاجر إلكترونية وحلول برمجية'),
    ServiceCategory(id: 'art_and_design', name: 'فنون وتصميم ورسم', icon: Icons.palette, description: 'رسم جداري، لوحات فنية، خط عربي، ديكورات وتصميم جرافيك'),
    ServiceCategory(id: 'freelance', name: 'عمل حر وفريلانس', icon: Icons.laptop_chromebook, description: 'تسويق رقمي، كتابة محتوى، ترجمة، مونتاج وخدمات رقمية عن بعد'),
    ServiceCategory(id: 'plumbing', name: 'سباكة', icon: Icons.plumbing, description: 'إصلاح تسريبات، تركيب أدوات صحية، وصيانة المواسير'),
    ServiceCategory(id: 'blacksmithing', name: "حداده وصاج", icon: Icons.hvac, description: 'تصليح الأبواب، النوافذ، الأسوار، والبوابات المعدنية'),
    ServiceCategory(id: 'electricity', name: 'كهرباء', icon: Icons.electrical_services, description: 'تركيب وصيانة شبكات الكهرباء، الإضاءة، والأجهزة'),
    ServiceCategory(id: 'ceramics', name: 'سيراميك وبلاط', icon: Icons.wallpaper, description: 'تركيب وصيانة السيراميك، البلاط، والرخام'),
    ServiceCategory(id: 'air_conditioning', name: 'تكييف وتبريد', icon: Icons.ac_unit, description: 'شحن الفريون، صيانة وتنظيف المكيفات'),
    ServiceCategory(id: 'carpentry', name: 'نجارة', icon: Icons.carpenter, description: 'تصليح الأبواب، غرف النوم، وتفصيل المطابخ'),
    ServiceCategory(id: 'painting', name: 'دهانات ونقاشة', icon: Icons.format_paint, description: 'دهان الجدران، ديكورات، ومعالجة الرطوبة'),
    ServiceCategory(id: 'appliances', name: 'أجهزة منزلية', icon: Icons.kitchen, description: 'صيانة الغسالات، الثلاجات، والأفران'),
    ServiceCategory(id: 'moving', name: 'نقل عفش وأثاث', icon: Icons.local_shipping, description: 'فك وتركيب ونقل الأثاث بأمان'),
    ServiceCategory(id: 'cleaning', name: 'نظافة وعمالة', icon: Icons.cleaning_services, description: 'تنظيف المنازل، واجهات، وعمالة باليومية'),
  ];

  /// التصنيف العالمي/الشامل الذي يجمع كل التصنيفات
  static const List<ServiceCategory> universalCategories = [
    ServiceCategory(id: 'all', name: 'الكل', icon: Icons.apps, description: 'All Categories'),
  ];

  /// المجموعات الأربع الرئيسية للمحترفين (التي كانت مفقودة من قائمة الطلبات)
  static const List<ServiceCategory> professionalGroups = [
    ServiceCategory(id: 'workers', name: 'عمال', icon: Icons.engineering_outlined, description: 'Skilled & General'),
    ServiceCategory(id: 'engineers', name: 'مهندسون', icon: Icons.architecture, description: 'All Specialties'),
    ServiceCategory(id: 'programmers', name: 'مبرمجون', icon: Icons.code_rounded, description: 'Web • Mobile • Software'),
    ServiceCategory(id: 'artists', name: 'فنانون', icon: Icons.palette_outlined, description: 'Art • Graphic • UI/UX'),
  ];

  /// القائمة الموحّدة: الكل + المجموعات الأربع + كل تصنيفات الطلبات
  static const List<ServiceCategory> allCategories = [...universalCategories, ...professionalGroups, ...defaultCategories];

  /// ربط كل تصنيف تفصيلي بإحدى المجموعات الأربع
  static const Map<String, String> categoryGroupIds = {
    'programming': 'programmers',
    'art_and_design': 'artists',
    'freelance': 'artists',
    'plumbing': 'workers',
    'blacksmithing': 'workers',
    'electricity': 'workers',
    'ceramics': 'workers',
    'air_conditioning': 'workers',
    'carpentry': 'workers',
    'painting': 'workers',
    'appliances': 'workers',
    'moving': 'workers',
    'cleaning': 'workers',
  };

  /// كلمات بحث تساعد على مطابقة مهنة المحترف مع التصنيف المختار
  static const Map<String, List<String>> categoryKeywords = {
    'programming': ['برمجة', 'مبرمج', 'مطور', 'تطبيق', 'موقع', 'ويب', 'flutter', 'dart', 'developer', 'software', 'كود'],
    'art_and_design': ['رسم', 'رسام', 'فنان', 'فنون', 'تصميم', 'جرافيك', 'خطاط', 'ديكور', 'لوحات', 'art', 'design'],
    'freelance': ['فريلانس', 'عمل حر', 'تسويق', 'محتوى', 'ترجمة', 'مونتاج', 'freelance'],
    'plumbing': ['سباك', 'صحي', 'مواسير', 'plumb'],
    'blacksmithing': ['حداد', 'صاج', 'حديد', 'بوابة', 'شباك', 'metal'],
    'electricity': ['كهربا', 'كهربائي', 'كهرباء', 'electric'],
    'ceramics': ['سيراميك', 'بلاط', 'رخام', 'ceramic', 'tile'],
    'air_conditioning': ['تكييف', 'تبريد', 'فريون', 'مكيف', 'hvac'],
    'carpentry': ['نجار', 'خشب', 'مطبخ', 'أبواب', 'carpenter', 'wood'],
    'painting': ['دهان', 'نقاش', 'دهانات', 'paint'],
    'appliances': ['غسالة', 'ثلاجة', 'فرن', 'أجهزة منزلية', 'appliance'],
    'moving': ['نقل عفش', 'نقل أثاث', 'فك وتركيب', 'moving'],
    'cleaning': ['تنظيف', 'نظافة', 'عمالة', 'cleaning'],
  };

  static const Map<String, List<String>> groupKeywords = {
    'workers': ['عامل', 'فني', 'حرفي', 'تشطيب', 'بناء', 'سباك', 'نجار', 'كهربائي', 'تكييف', 'دهان', 'سيراميك', 'نظافة', 'حداد', 'worker', 'technician'],
    'engineers': ['مهندس', 'هندسة', 'استشار', 'معمار', 'إنشائي', 'engineer', 'architect', 'civil', 'mechanical'],
    'programmers': ['مبرمج', 'مطور', 'برمجة', 'كود', 'flutter', 'dart', 'تطبيق', 'موقع', 'developer', 'programmer'],
    'artists': ['رسام', 'فنان', 'فنون', 'تصميم', 'جرافيك', 'خطاط', 'ديكور', 'رسم', 'art', 'design', 'ui', 'ux'],
  };

  static ServiceCategory? findCategory(String value) {
    final v = value.toLowerCase().trim();
    if (v.isEmpty) return null;
    for (final category in allCategories) {
      if (category.id.toLowerCase() == v || category.name.toLowerCase() == v) {
        return category;
      }
    }
    return null;
  }

  static String? groupIdFor(ServiceCategory category) {
    for (final group in professionalGroups) {
      if (group.id == category.id) return group.id;
    }
    return categoryGroupIds[category.id];
  }

  /// هل ينتمي المحترف إلى التصنيف المحدد (مجموعة رئيسية أو تصنيف تفصيلي)؟
  static bool matchesCategory(
    String categoryValue, {
    required String specialtyCategory,
    required String profession,
    required String description,
    required List<String> skills,
  }) {
    final selected = findCategory(categoryValue);
    if (selected == null) return true;

    final values = <String>[
      specialtyCategory,
      profession,
      description,
      ...skills,
    ].map((v) => v.toLowerCase().trim()).where((v) => v.isNotEmpty).toList();

    bool has(String keyword) => values.any((v) => v.contains(keyword));

    if (has(selected.id.toLowerCase()) || has(selected.name.toLowerCase())) return true;

    for (final keyword in categoryKeywords[selected.id] ?? const <String>[]) {
      if (has(keyword)) return true;
    }

    final groupId = groupIdFor(selected);
    if (groupId != null) {
      if (has(groupId)) return true;
      for (final keyword in groupKeywords[groupId] ?? const <String>[]) {
        if (has(keyword)) return true;
      }
    }

    return false;
  }
}
