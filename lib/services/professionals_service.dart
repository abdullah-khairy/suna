import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';

class ProfessionalsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersCollection => _firestore.collection('user');

  /// جلب وتدفق قائمة المحترفين والموظفين المتاحين
  Stream<List<UserModel>> streamProfessionals({String? category, String? searchQuery}) {
    return _usersCollection
        .where('role', isEqualTo: 'provider')
        .snapshots()
        .map((snapshot) {
      List<UserModel> list = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();

      // 1. تصفية حسب التصنيف الموحّد (مجموعات رئيسية + تصنيفات الطلبات)
      if (category != null && category.isNotEmpty && category != 'all' && category != 'الكل') {
        list = list.where((u) {
          return ServiceCategory.matchesCategory(
            category,
            specialtyCategory: u.specialtyCategory,
            profession: u.profession,
            description: u.description,
            skills: u.skills,
          );
        }).toList();
      }

      // 2. تصفية حسب كلمة البحث
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        list = list.where((u) {
          final matchesName = u.name.toLowerCase().contains(q);
          final matchesProf = u.profession.toLowerCase().contains(q);
          final matchesCity = u.city.toLowerCase().contains(q);
          final matchesSkills = u.skills.any((s) => s.toLowerCase().contains(q));
          final matchesBio = u.description.toLowerCase().contains(q);
          return matchesName || matchesProf || matchesCity || matchesSkills || matchesBio;
        }).toList();
      }

      // الترتيب حسب أعلى تقييم ثم عدد الخدمات
      list.sort((a, b) {
        final cmpRating = b.rating.compareTo(a.rating);
        if (cmpRating != 0) return cmpRating;
        return b.completedTasksCount.compareTo(a.completedTasksCount);
      });

      return list;
    });
  }
}
