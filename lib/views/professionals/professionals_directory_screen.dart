import 'package:Guild/views/widgets/ads/app_ad_banner.dart';
import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../models/user_model.dart';
import '../../services/professionals_service.dart';
import '../../core/utils/profession_image_helper.dart';
import 'professional_profile_screen.dart';

class ProfessionalsDirectoryScreen extends StatefulWidget {
  final UserModel? currentUser;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenMenu;
  final int unreadNotificationsCount;

  const ProfessionalsDirectoryScreen({super.key, this.currentUser, this.onOpenNotifications, this.onOpenMenu, this.unreadNotificationsCount = 0});

  @override
  State<ProfessionalsDirectoryScreen> createState() => _ProfessionalsDirectoryScreenState();
}

class _ProfessionalsDirectoryScreenState extends State<ProfessionalsDirectoryScreen> {
  final ProfessionalsService _service = ProfessionalsService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'all'; // 'all', 'workers', 'engineers', 'programmers', 'artists'
  String _searchQuery = '';
  final Set<String> _favoriteIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCategory(String catKey) {
    setState(() {
      if (_selectedCategory == catKey) {
        _selectedCategory = 'all';
      } else {
        _selectedCategory = catKey;
      }
    });
  }

  void _openProfile(UserModel prof) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfessionalProfileScreen(professional: prof, currentUser: widget.currentUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), // نفس لون خلفية التصميم الفخم
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 1. شريط العنوان الفخم العلوي (Hire   Group Style)
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  // color: Colors.white,
                  gradient: const LinearGradient(colors: [Color.fromARGB(255, 82, 85, 94), Color.fromARGB(255, 49, 56, 75), Color.fromARGB(255, 49, 56, 75), Color.fromARGB(255, 49, 56, 75), Color.fromARGB(255, 82, 85, 94)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.menu_rounded, color: Color.fromARGB(255, 217, 223, 235), size: 22),
                            onPressed: widget.onOpenMenu,
                          ),
                          const SizedBox(width: 6),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_outlined, color: Color.fromARGB(255, 217, 223, 235), size: 26),
                                onPressed: widget.onOpenNotifications,
                              ),
                              Positioned(
                                top: 10,
                                right: 12,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // الشعار والعلامة التجارية: H Hire   GROUP
                      Image.asset('images/Hirewhght.png', width: 150, fit: BoxFit.cover),

                      // الأيقونات العلوية: الإشعارات بنقطة التنبيه وزر القائمة
                    ],
                  ),
                ),
              ),
            ),

            // 2. الهيدر والبانر التعريفي (Find the right people for your next project)
            SliverToBoxAdapter(
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    height: 150,
                    margin: const EdgeInsets.only(bottom: 40),
                    // padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      // borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Image.network(
                          'https://static.tildacdn.com/tild6233-6665-4762-b964-386362306265/28-3.jpg',
                          // height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.engineering, size: 70, color: Colors.amber),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [const Color.fromARGB(255, 5, 0, 80).withOpacity(0.8), Colors.transparent], begin: Alignment.centerLeft, end: Alignment.centerRight),
                          ),
                          child: Container(
                            // padding: const EdgeInsets.all(50),
                            margin: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              // gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent], begin: Alignment.centerLeft, end: Alignment.centerRight),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.8), blurRadius: 100, offset: const Offset(0, 0))],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.only(left: 16.0),
                                  child: const Text(
                                    'Find the right\npeople for your\nnext project',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.normal, height: 1.25),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // const Text('مهندسون • مبرمجون • رسامون • فنيون', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => setState(() => _searchQuery = val),
                          decoration: InputDecoration(
                            hintText: 'Search for workers, engineers, or programmers...',
                            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                            prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_searchQuery.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.tune_rounded, color: Color(0xFF64748B), size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _selectedCategory = 'all';
                                      _searchController.clear();
                                      _searchQuery = '';
                                    });
                                  },
                                ),
                                const SizedBox(width: 4),
                              ],
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. شريط البحث البيضاوي الحديث (Search for workers, engineers, or programmers...)
            // SliverToBoxAdapter(
            //   child: Padding(
            //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            //     child: Container(
            //       decoration: BoxDecoration(
            //         color: Colors.white,
            //         borderRadius: BorderRadius.circular(30),
            //         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
            //       ),
            //       child: TextField(
            //         controller: _searchController,
            //         onChanged: (val) => setState(() => _searchQuery = val),
            //         decoration: InputDecoration(
            //           hintText: 'Search for workers, engineers, or programmers...',
            //           hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            //           prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
            //           suffixIcon: Row(
            //             mainAxisSize: MainAxisSize.min,
            //             children: [
            //               if (_searchQuery.isNotEmpty)
            //                 IconButton(
            //                   icon: const Icon(Icons.clear, size: 18),
            //                   onPressed: () {
            //                     _searchController.clear();
            //                     setState(() => _searchQuery = '');
            //                   },
            //                 ),
            //               IconButton(
            //                 icon: const Icon(Icons.tune_rounded, color: Color(0xFF64748B), size: 20),
            //                 onPressed: () {
            //                   setState(() {
            //                     _selectedCategory = 'all';
            //                     _searchController.clear();
            //                     _searchQuery = '';
            //                   });
            //                 },
            //               ),
            //               const SizedBox(width: 4),
            //             ],
            //           ),
            //           border: InputBorder.none,
            //           contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            //         ),
            //       ),
            //     ),
            //   ),
            // ),

            // 4. كروت الأقسام والتخصصات ثلاثية الأبعاد (كل التصنيفات الموحّدة)
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    for (final category in ServiceCategory.allCategories) ...[
                      _buildCategoryCard(category),
                      if (category != ServiceCategory.allCategories.last) const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            ),

            // 5. عنوان قسم المحترفين المميزين (Featured Professionals)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Featured Professionals',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = 'all';
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                      child: const Row(
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 14, color: Color(0xFF64748B)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 6. قائمة كروت المحترفين المتطابقة مع الصورة
            StreamBuilder<List<UserModel>>(
              stream: _service.streamProfessionals(category: _selectedCategory, searchQuery: _searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()),
                    ),
                  );
                }

                final professionals = snapshot.data ?? [];

                if (professionals.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          const Text('لا يوجد محترفون مطابقون لبحثك حالياً', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 6),
                          const Text('جرب البحث بكلمات أخرى أو اختر تصنيفاً مختلفاً', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  sliver: SliverList.separated(
                    separatorBuilder: (context, index) => (index > 0 && index % 6 == 0) ? const AppAdBanner(placement: AdPlacement.feedInline) : SizedBox.shrink(),

                    itemBuilder: (context, index) {
                      final prof = professionals[index];
                      final isFavorite = _favoriteIds.contains(prof.id);
                      return _buildProfessionalCard(prof, isFavorite);
                    },
                    itemCount: professionals.length,
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  /// نفس تصميم البطاقة مع بيانات من القائمة الموحّدة
  Widget _buildCategoryCard(ServiceCategory category) {
    final style = _categoryCardStyle(category);
    return _buildCategory3DCard(
      key: category.id,
      title: style.title,
      subtitle: style.subtitle,
      icon: style.icon,
      gradient: style.gradient,
      isSelected: _selectedCategory == category.id,
    );
  }

  _CategoryCardStyle _categoryCardStyle(ServiceCategory category) {
    switch (category.id) {
      case 'all':
        return const _CategoryCardStyle(title: 'All', subtitle: 'Everything', icon: Icons.apps, gradient: [Color(0xFF0F766E), Color(0xFF115E59)]);
      case 'workers':
        return const _CategoryCardStyle(title: 'Workers', subtitle: 'Skilled & General', icon: Icons.engineering_outlined, gradient: [Color(0xFFF59E0B), Color(0xFFD97706)]);
      case 'engineers':
        return const _CategoryCardStyle(title: 'Engineers', subtitle: 'All Specialties', icon: Icons.architecture, gradient: [Color(0xFF10B981), Color(0xFF047857)]);
      case 'programmers':
        return const _CategoryCardStyle(title: 'Programmers', subtitle: 'Web • Mobile • Software', icon: Icons.code_rounded, gradient: [Color(0xFF3B82F6), Color(0xFF1D4ED8)]);
      case 'artists':
        return const _CategoryCardStyle(title: 'Artists', subtitle: 'Art • Graphic • UI/UX', icon: Icons.palette_outlined, gradient: [Color(0xFF8B5CF6), Color(0xFF6D28D9)]);
      default:
        final palettes = <List<Color>>[
          const [Color(0xFF0EA5E9), Color(0xFF0369A1)],
          const [Color(0xFFFF7043), Color(0xFFD84315)],
          const [Color(0xFF14B8A6), Color(0xFF0F766E)],
          const [Color(0xFFEC4899), Color(0xFF9D174D)],
        ];
        final index = ServiceCategory.allCategories.indexOf(category);
        return _CategoryCardStyle(
          title: category.name,
          subtitle: category.description,
          icon: category.icon,
          gradient: palettes[index % palettes.length],
        );
    }
  }

  /// بطاقة القسم ثلاثية الأبعاد (كما في الصورة تماماً)
  Widget _buildCategory3DCard({required String key, required String title, required String subtitle, required IconData icon, required List<Color> gradient, required bool isSelected}) {
    return GestureDetector(
      onTap: () => _selectCategory(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 140,
        height: 155,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? gradient.first : const Color(0xFFF1F5F9), width: isSelected ? 2.5 : 1),
          boxShadow: [BoxShadow(color: isSelected ? gradient.first.withOpacity(0.25) : Colors.black.withOpacity(0.04), blurRadius: isSelected ? 12 : 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // أيقونة ثلاثية الأبعاد مربعة
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: gradient.first.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Center(child: Icon(icon, color: Colors.white, size: 24)),
            ),

            // النصوص
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),

            // زر السهم الدائري الصغير
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: isSelected ? gradient.first : const Color(0xFFF1F5F9), shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward, size: 13, color: isSelected ? Colors.white : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// بطاقة المحترف المتطابقة مع الصورة (Featured Professionals Card)
  Widget _buildProfessionalCard(UserModel prof, bool isFavorite) {
    // الحصول على الصورة (من سوبا بيز أو الصورة الافتراضية عالية الدقة بدون حقوق)
    final photoUrl = ProfessionImageHelper.getImageForProfession(customAvatarUrl: prof.avatarUrl, profession: prof.profession, category: prof.specialtyCategory);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openProfile(prof),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. صورة المحترف المربعة ذات الزوايا الدائرية
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    photoUrl,
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 76,
                      height: 76,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // 2. تفاصيل المحترف
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // الاسم وأيقونة المفضلة
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              prof.name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isFavorite) {
                                  _favoriteIds.remove(prof.id);
                                } else {
                                  _favoriteIds.add(prof.id);
                                }
                              });
                            },
                            child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : const Color(0xFF94A3B8), size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),

                      // المسمى الوظيفي
                      Text(
                        prof.profession,
                        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),

                      // النجوم وعدد التقييمات
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                          const SizedBox(width: 3),
                          Text(
                            prof.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(width: 4),
                          Text('(${prof.ratingsCount} reviews)', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // الموقع
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              prof.city.isNotEmpty ? prof.city : 'متاح للعمل عن بعد وحضوري',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // وسوم المهارات (Skill Chips)
                      if (prof.skills.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: prof.skills.take(3).map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                              child: Text(
                                skill,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // سطر الأجر اليومي (Daily Rate) وسهم الانتقال كما في صورة التصميم
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Daily Rate: ',
                                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '${prof.hourlyRate.toInt()} EGP/day',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Icon(Icons.chevron_right, color: Color(0xFF64748B), size: 16),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCardStyle {
  const _CategoryCardStyle({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
}
