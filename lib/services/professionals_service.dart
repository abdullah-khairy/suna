import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../data/sample_professionals_data.dart';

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

      // دمج المحترفين التجريبيين إذا كانت قاعدة البيانات فارغة أو بها قليل
      final existingIds = list.map((u) => u.id).toSet();
      for (var sample in kSampleFeaturedProfessionals) {
        if (!existingIds.contains(sample.id)) {
          list.add(sample);
        }
      }

      // 1. تصفية حسب التصنيف
      if (category != null && category.isNotEmpty && category != 'all' && category != 'الكل') {
        final catLower = category.toLowerCase();
        list = list.where((u) {
          final uCat = u.specialtyCategory.toLowerCase();
          final prof = u.profession.toLowerCase();
          if (catLower == 'workers' || catLower == 'عمال') {
            return uCat == 'workers' || prof.contains('عامل') || prof.contains('فني') || prof.contains('تشطيب') || prof.contains('worker') || prof.contains('بناء');
          } else if (catLower == 'engineers' || catLower == 'مهندسون') {
            return uCat == 'engineers' || prof.contains('مهندس') || prof.contains('engineer');
          } else if (catLower == 'programmers' || catLower == 'مبرمجون') {
            return uCat == 'programmers' || prof.contains('مبرمج') || prof.contains('developer') || prof.contains('برمج') || prof.contains('كود');
          } else if (catLower == 'artists' || catLower == 'فنانون') {
            return uCat == 'artists' || prof.contains('رسام') || prof.contains('فنان') || prof.contains('art') || prof.contains('تصميم');
          }
          return uCat.contains(catLower) || prof.contains(catLower);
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

  /// بذر المحترفين المميزين في فايربيز لتسجيلهم رسمياً
  Future<void> seedInitialProfessionalsIfEmpty() async {
    try {
      final snapshot = await _usersCollection.where('role', isEqualTo: 'provider').limit(5).get();
      if (snapshot.docs.isEmpty) {
        final batch = _firestore.batch();
        for (var prof in kSampleFeaturedProfessionals) {
          final doc = _usersCollection.doc(prof.id);
          batch.set(doc, prof.toMap(), SetOptions(merge: true));
        }
        await batch.commit();
      }
    } catch (_) {}
  }
}
