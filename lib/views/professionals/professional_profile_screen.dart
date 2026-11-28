import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../models/user_model.dart';
import '../../models/service_request_model.dart';
import '../../core/utils/external_launcher.dart';
import '../../core/utils/profession_image_helper.dart';
import '../../services/supabase_service.dart';
import '../../services/user_service.dart';
import '../../services/request_service.dart';
import 'package:image_picker/image_picker.dart';

class ProfessionalProfileScreen extends StatefulWidget {
  final UserModel professional;
  final UserModel? currentUser;
  final Function(UserModel)? onProfileUpdated;

  const ProfessionalProfileScreen({super.key, required this.professional, this.currentUser, this.onProfileUpdated});

  @override
  State<ProfessionalProfileScreen> createState() => _ProfessionalProfileScreenState();
}

class _ProfessionalProfileScreenState extends State<ProfessionalProfileScreen> {
  late UserModel _user;
  final RequestService _requestService = RequestService();
  String _tasksFilter = 'created'; // created | completedByMe | completedByOthers
  bool _isUploadingPhoto = false;

  bool get _isSelf => widget.currentUser != null && widget.currentUser!.id == _user.id;

  @override
  void initState() {
    super.initState();
    _user = widget.professional;
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = SupabaseService.instance;
    final image = await picker.pickProfileImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final newUrl = await picker.uploadAndSaveAvatar(userId: _user.id, imageFile: image);

      if (newUrl != null && mounted) {
        setState(() {
          _user = _user.copyWith(avatarUrl: newUrl);
        });
        widget.onProfileUpdated?.call(_user);

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفع وتحديث صورتك الشخصية عبر سوبا بيز بنجاح! 📸✨'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر رفع الصورة: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _showEditProfileSheet() {
    final nameController = TextEditingController(text: _user.name);
    final professionController = TextEditingController(text: _user.profession);
    final cityController = TextEditingController(text: _user.city);
    final experienceController = TextEditingController(text: _user.experienceYears > 0 ? _user.experienceYears.toString() : '');
    final ageController = TextEditingController(text: _user.age > 0 ? _user.age.toString() : '');
    final skillsController = TextEditingController(text: _user.skills.join('، '));
    final aboutController = TextEditingController(text: _user.aboutBio.isNotEmpty ? _user.aboutBio : _user.description);
    String selectedCategory = _user.specialtyCategory.isNotEmpty ? _user.specialtyCategory : 'workers';
    bool isSaving = false;

    final categories = ServiceCategory.professionalGroups;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // الهيدر
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.edit_note_rounded, color: Color(0xFFF59E0B), size: 22),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'تعديل محتويات الحساب',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // الاسم الكامل
                    const Text('الاسم الكامل:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // المهنة / المسمى الوظيفي
                    const Text('المسمى الوظيفي أو التخصص الدقيق:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: professionController,
                      decoration: InputDecoration(
                        hintText: 'مثال: مهندس معماري، مبرمج فلاتر، فني كهرباء...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        prefixIcon: const Icon(Icons.badge_outlined, color: Color(0xFF0F172A)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // القسم الرئيسي للتصنيف
                    const Text('القسم التخصصي الرئيسي:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        prefixIcon: const Icon(Icons.category_outlined, color: Color(0xFF0F172A)),
                      ),
                      items: categories.map((c) {
                        return DropdownMenuItem(value: c.id, child: Text(c.name));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    // المدينة / المنطقة وسنوات الخبرة
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('المدينة / المنطقة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                              const SizedBox(height: 6),
                              TextField(
                                controller: cityController,
                                decoration: InputDecoration(
                                  hintText: 'مثال: الرياض، القاهرة',
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  prefixIcon: const Icon(Icons.location_city_outlined, color: Color(0xFF0F172A)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('سنوات الخبرة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                              const SizedBox(height: 6),
                              TextField(
                                controller: experienceController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: 'مثال: 5',
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('العمر:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                              const SizedBox(height: 6),
                              TextField(
                                controller: ageController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: 'مثال: 28',
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // المهارات والتقنيات
                    const Text('المهارات والتقنيات (افصل بينها بفواصل):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: skillsController,
                      decoration: InputDecoration(
                        hintText: 'مثال: Flutter, Dart, Firebase, حل مشكلات, سرعة تنفيذ',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        prefixIcon: const Icon(Icons.auto_awesome, color: Color(0xFFF59E0B)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // نبذة تفصيلية
                    const Text('نبذة عنك وتفاصيل خبراتك:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: aboutController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'اكتب نبذة تصف خبرتك ومشاريعك السابقة لجذب أصحاب الأعمال...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // زر حفظ التعديلات
                    ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final newName = nameController.text.trim();
                              if (newName.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى كتابة الاسم'), backgroundColor: Colors.red));
                                return;
                              }

                              setSheetState(() => isSaving = true);

                              try {
                                final parsedExp = int.tryParse(experienceController.text.trim()) ?? _user.experienceYears;
                                final parsedAge = int.tryParse(ageController.text.trim()) ?? _user.age;
                                final parsedSkills = skillsController.text
                                    .split(RegExp(r'[,،]'))
                                    .map((s) => s.trim())
                                    .where((s) => s.isNotEmpty)
                                    .toList();

                                final updatedUser = _user.copyWith(
                                  name: newName,
                                  profession: professionController.text.trim(),
                                  specialtyCategory: selectedCategory,
                                  city: cityController.text.trim(),
                                  experienceYears: parsedExp,
                                  age: parsedAge,
                                  skills: parsedSkills.isNotEmpty ? parsedSkills : _user.skills,
                                  aboutBio: aboutController.text.trim(),
                                  description: aboutController.text.trim(),
                                );

                                await UserService().saveUser(updatedUser);

                                if (mounted) {
                                  setState(() => _user = updatedUser);
                                  widget.onProfileUpdated?.call(updatedUser);
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم حفظ وتحديث بيانات حسابك بنجاح! ✨'),
                                      backgroundColor: Color(0xFF10B981),
                                    ),
                                  );
                                }
                              } catch (e) {
                                setSheetState(() => isSaving = false);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('حفظ التعديلات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = ProfessionImageHelper.getImageForProfession(customAvatarUrl: _user.avatarUrl, profession: _user.profession, category: _user.specialtyCategory);
    final coverUrl = ProfessionImageHelper.getCoverImageForCategory(_user.specialtyCategory);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // 1. هيدر الغلاف مع زر الرجوع والصورة الشخصية
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
            actions: [
              if (_isSelf || widget.currentUser?.role == UserRole.admin)
                IconButton(
                  icon: const Icon(Icons.edit_note_rounded, color: Color(0xFFF59E0B), size: 28),
                  tooltip: 'تعديل محتويات الحساب',
                  onPressed: _showEditProfileSheet,
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // صورة الغلاف
                  Image.network(
                    coverUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.blueGrey.shade900),
                  ),
                  // تدرج لوني فخم
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.black.withOpacity(0.2), Colors.black.withOpacity(0.85)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    ),
                  ),
                  // معلومات موجزة في أسفل الغلاف
                  Positioned(
                    bottom: 20,
                    right: 20,
                    left: 20,
                    child: Row(
                      children: [
                        // صورة البروفايل مع إمكانية الرفع عبر سوبا بيز
                        Stack(
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.amber, width: 3),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: ClipOval(
                                child: Image.network(
                                  photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.amber.shade200,
                                    child: const Icon(Icons.person, size: 50, color: Colors.blueGrey),
                                  ),
                                ),
                              ),
                            ),
                            // زر تعديل / رفع الصورة بسوبا بيز
                            if (_isSelf || widget.currentUser?.role == UserRole.admin)
                              Positioned(
                                bottom: 0,
                                left: 0,
                                child: Material(
                                  color: Colors.amber.shade700,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: _pickAndUploadPhoto,
                                    customBorder: const CircleBorder(),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      child: _isUploadingPhoto ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        // الاسم والتخصص
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _user.name,
                                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified, color: Colors.greenAccent, size: 20),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _user.profession.isNotEmpty ? _user.profession : 'محترف معتمد',
                                style: const TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Colors.white70, size: 14),
                                  const SizedBox(width: 4),
                                  Text(_user.city.isNotEmpty ? _user.city : 'متاح للعمل عن بعد وحضوري', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. المحتوى الرئيسي لصفحة البروفايل
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // أزرار التواصل المباشر السريعة
                  _buildQuickActionButtons(),
                  const SizedBox(height: 18),

                  // 3. كرت المستخدم المدمج (كما في الهوم والطلب)
                  _buildIntegratedAdventurerCard(),
                  const SizedBox(height: 20),

                  // 4. نبذة وتفاصيل التخصص
                  _buildAboutSection(),
                  const SizedBox(height: 20),

                  // 5. المهارات والتقنيات (Skills & Tags)
                  _buildSkillsSection(),
                  const SizedBox(height: 20),

                  // 6. المهام والطلبات (كل مهمة مع تقييمها)
                  _buildTasksSection(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// أزرار التواصل السريع (اتصال - واتساب) أو تعديل الحساب إذا كان الملف الشخصي للمستخدم نفسه
  Widget _buildQuickActionButtons() {
    if (_isSelf) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: ElevatedButton.icon(
              onPressed: _showEditProfileSheet,
              icon: const Icon(Icons.edit_note_rounded, size: 20, color: Color(0xFFF59E0B)),
              label: const Text('تعديل محتويات الحساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: _pickAndUploadPhoto,
              icon: const Icon(Icons.add_a_photo_outlined, size: 18),
              label: const Text('تغيير الصورة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F172A),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: () {
              ExternalLauncher.makePhoneCall(_user.phone);
            },
            icon: const Icon(Icons.call, size: 18),
            label: const Text('اتصال مباشر', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: () {
              ExternalLauncher.makePhoneCall(_user.phone);
            },
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
            label: const Text('تواصل واتساب', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
          ),
        ),
      ],
    );
  }

  /// كرت المستخدم المدمج (وفق طلب المستخدم لدمج كرت المستخدم الموجود في الهوم داخل البروفايل)
  Widget _buildIntegratedAdventurerCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A), // فخامة الأزرق الليلي والذهبي
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.25), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // شريط علوي: رتبة المستخدم وشعار النقابة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.amber.shade400, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.shield_outlined, color: Color(0xFF0F172A), size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بطاقة المستخدم المعتمد 🛡️',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        'نقابة المحترفين • تصنيف النخبة A+',
                        style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'متاح للعمل',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 24),

          // شريط إحصائيات الإنجاز والتقييم
          Row(
            children: [
              // 1. التقييم
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          _user.rating.toStringAsFixed(1),
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${_user.ratingsCount} تقييم حقيقي', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),

              // 2. الخدمات المكتملة
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.task_alt, color: Colors.greenAccent, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          '${_user.completedTasksCount}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text('مهمة منجزة بنجاح', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),

              // 3. الخبرة
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.military_tech_outlined, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${_user.experienceYears}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text('سنوات خبرة', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // أوسمة التميز
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspace_premium, color: Colors.amber, size: 16),
                    SizedBox(width: 4),
                    Text('وسام الإتقان', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.bolt, color: Colors.orangeAccent, size: 16),
                    SizedBox(width: 4),
                    Text('سرعة الاستجابة', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.thumb_up_alt_outlined, color: Colors.cyanAccent, size: 16),
                    SizedBox(width: 4),
                    Text('ضمان الجودة', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// نبذة وتفاصيل التخصص
  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFF0F172A), size: 20),
              SizedBox(width: 8),
              Text(
                'عن المحترف ونبذة التخصص',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(_user.aboutBio.isNotEmpty ? _user.aboutBio : (_user.description.isNotEmpty ? _user.description : 'محترف ذو خبرة عالية متخصص في تقديم خدمات احترافية بجودة عالية وتسليم في المواعيد المحددة.'), style: const TextStyle(fontSize: 13, height: 1.6, color: Color(0xFF334155))),
        ],
      ),
    );
  }

  /// المهارات والتقنيات (Skills)
  Widget _buildSkillsSection() {
    final skills = _user.skills.isNotEmpty ? _user.skills : ['تنفيذ احترافي', 'التزام بالمواعيد', 'خبرة عملية', 'أعلى معايير الجودة'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
              SizedBox(width: 8),
              Text(
                'المهارات والتقنيات المتخصصة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  skill,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// المهام: ما أنشأه المستخدم / ما أتمّه كفني / ما طلبه وأنجزه آخرون
  Widget _buildTasksSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.assignment_outlined, color: Color(0xFF0F172A), size: 20),
              SizedBox(width: 8),
              Text('المهام والطلبات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTaskFilterChip('created', 'أنشأتها'),
              const SizedBox(width: 8),
              _buildTaskFilterChip('completedByMe', 'أتممتها'),
              const SizedBox(width: 8),
              _buildTaskFilterChip('completedByOthers', 'طلبها وأنجزها آخرون'),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<ServiceRequestModel>>(
            stream: _requestService.streamClientRequests(_user.id),
            builder: (context, clientSnapshot) {
              if (clientSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
              }

              return StreamBuilder<List<ServiceRequestModel>>(
                stream: _requestService.streamProviderCompletedRequests(_user.id),
                builder: (context, providerSnapshot) {
                  if (providerSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
                  }

                  final created = clientSnapshot.data ?? [];
                  final completedByMe = providerSnapshot.data ?? [];
                  final completedByOthers = created
                      .where((r) => r.status == RequestStatus.completed && r.assignedProviderId != _user.id)
                      .toList();

                  final List<ServiceRequestModel> tasks;
                  if (_tasksFilter == 'completedByMe') {
                    tasks = completedByMe;
                  } else if (_tasksFilter == 'completedByOthers') {
                    tasks = completedByOthers;
                  } else {
                    tasks = created;
                  }

                  if (tasks.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                      child: const Column(
                        children: [
                          Icon(Icons.assignment_outlined, size: 34, color: Color(0xFF94A3B8)),
                          SizedBox(height: 8),
                          Text('لا توجد مهام في هذا القسم بعد', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (int i = 0; i < tasks.length; i++) ...[
                        _buildTaskItem(tasks[i]),
                        if (i != tasks.length - 1) const Divider(height: 16),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTaskFilterChip(String key, String label) {
    final selected = _tasksFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _tasksFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0)),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: selected ? Colors.white : const Color(0xFF475569))),
      ),
    );
  }

  Widget _buildTaskItem(ServiceRequestModel request) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.work_outline, size: 18, color: Color(0xFF0F172A)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text('${request.category} • ${request.status.titleAr}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                const SizedBox(height: 3),
                Text('${request.createdAt.year}/${request.createdAt.month}/${request.createdAt.day}', style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                const SizedBox(height: 5),
                if (request.clientRating != null)
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text('تم تقييم المهمة: ${request.clientRating!.toStringAsFixed(1)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                    ],
                  )
                else
                  const Text('لم تُقيَّم المهمة بعد', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                if (request.clientReview != null && request.clientReview!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('「${request.clientReview!.trim()}」', style: const TextStyle(fontSize: 11, color: Color(0xFF475569)), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

}
