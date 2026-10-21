import 'package:flutter/material.dart';
import '../../models/category_model.dart';
import '../../models/user_model.dart';
import '../../core/utils/currency_helper.dart';
import '../../services/request_service.dart';

class AdminAddSocialQuestSheet extends StatefulWidget {
  final UserModel adminUser;
  final VoidCallback onQuestAdded;

  const AdminAddSocialQuestSheet({super.key, required this.adminUser, required this.onQuestAdded});

  static Future<void> show(BuildContext context, {required UserModel adminUser, required VoidCallback onQuestAdded}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AdminAddSocialQuestSheet(adminUser: adminUser, onQuestAdded: onQuestAdded),
    );
  }

  @override
  State<AdminAddSocialQuestSheet> createState() => _AdminAddSocialQuestSheetState();
}

class _AdminAddSocialQuestSheetState extends State<AdminAddSocialQuestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _budgetController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCategory = ServiceCategory.defaultCategories.first.name;
  late CountryCurrencyInfo _selectedCountry;
  String _selectedSource = 'فيسبوك (Facebook)';
  bool _publishDirectly = true;
  bool _isLoading = false;

  final List<String> _sources = ['فيسبوك (Facebook)', 'لينكد إن (LinkedIn)', 'واتساب (WhatsApp)', 'تيليجرام (Telegram)', 'إكس (Twitter)', 'موقع توظيف خارجي', 'تواصل مباشر مع جهة العمل'];

  @override
  void initState() {
    super.initState();
    _selectedCountry = CurrencyHelper.detectCountry(location: widget.adminUser.location, phone: widget.adminUser.phone);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _clientNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onPhoneChanged(String val) {
    // كشف ذكي للدولة بناء على بداية الرقم
    final detected = CurrencyHelper.detectCountry(phone: val);
    if (detected.code != _selectedCountry.code) {
      setState(() {
        _selectedCountry = detected;
      });
    }
  }

  Future<void> _submitQuest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final double budget = double.tryParse(_budgetController.text.trim()) ?? 0.0;
      final fullNotes = _notesController.text.trim().isNotEmpty ? 'المصدر: $_selectedSource | ${_notesController.text.trim()}' : 'المصدر: $_selectedSource';

      await RequestService().createSocialQuestByAdmin(
        title: _titleController.text.trim(),
        category: _selectedCategory,
        clientName: _clientNameController.text.trim().isNotEmpty ? _clientNameController.text.trim() : 'جهة توظيف معلنة',
        clientPhone: _phoneController.text.trim(),
        addressTitle: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : '${_selectedCountry.name} (حسب الإعلان)',
        description: _descriptionController.text.trim(),
        budget: budget,
        currency: _selectedCountry.currency,
        country: _selectedCountry.name,
        adminId: widget.adminUser.id,
        sourcePlatform: fullNotes,
        publishDirectly: _publishDirectly,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(_publishDirectly ? 'تم نشر المهمة فوراً على لوحة المستخدمات لجميع المستخدمين! 🎉' : 'تمت إضافة المهمة بنجاح كمسودة قيد المراجعة.')),
              ],
            ),
            backgroundColor: Colors.green.shade800,
            duration: const Duration(seconds: 4),
          ),
        );
        widget.onQuestAdded();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء إضافة المهمة: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // شريط السحب والعنوان
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.campaign, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إضافة وظيفة / مهمة من السوشيال ميديا',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text('أضف وظائف حقيقية برقم هاتف للتحديث المستمر للمنصة', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // محتوى الفورم
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
                children: [
                  // بطاقة تنبيهية خفيفة
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.amber, size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text('أي وظيفة أو مهمة تضيفها هنا ستظهر مباشرة على لوحة مستخدمات التطبيق برقم الهاتف الحقيقي ليتواصل الفنيون والباحثون عن عمل فوراً!', style: TextStyle(fontSize: 12, height: 1.4, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ),

                  // 1. عنوان الوظيفة / المهمة
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: 'مسمى الوظيفة / عنوان المهمة *',
                      hintText: 'مثال: مطلوب مبرمج فلاتر لتطبيق تجارة، أو فني كهرباء تركيبات',
                      prefixIcon: const Icon(Icons.work_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'يرجى كتابة عنوان الوظيفة أو المهمة';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // 2. تصنيف الخدمة
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'تصنيف المهنة / الخدمة *',
                      prefixIcon: const Icon(Icons.category_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    items: ServiceCategory.defaultCategories.map((c) {
                      return DropdownMenuItem<String>(
                        value: c.name,
                        child: Row(
                          children: [
                            Icon(c.icon, size: 18, color: const Color(0xFF0F172A)),
                            const SizedBox(width: 8),
                            Text(c.name, style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  // 3. اسم جهة العمل / الشركة أو صاحب الإعلان
                  TextFormField(
                    controller: _clientNameController,
                    decoration: InputDecoration(
                      labelText: 'اسم جهة العمل / العميل / الشركة *',
                      hintText: 'مثال: شركة التطوير الهندسي، مكتب الأستاذ أحمد، مقاولات عامة',
                      prefixIcon: const Icon(Icons.business_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'يرجى كتابة اسم جهة العمل أو العميل';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // 4. رقم هاتف التواصل الحقيقي
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: _onPhoneChanged,
                    decoration: InputDecoration(
                      labelText: 'رقم هاتف التواصل الحقيقي *',
                      hintText: 'مثال: 010xxxxxxxx أو +9665xxxxxxxx',
                      prefixIcon: const Icon(Icons.phone_outlined, color: Colors.green),
                      helperText: 'رقم صاحب الإعلان المباشر للتواصل والتقديم',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'يرجى كتابة رقم الهاتف للتواصل';
                      if (val.trim().length < 8) return 'رقم الهاتف قصير جداً وغير صالح';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // 5. اختيار الدولة والعملة
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<CountryCurrencyInfo>(
                          initialValue: _selectedCountry,
                          decoration: InputDecoration(
                            labelText: 'الدولة والعملة',
                            prefixIcon: const Icon(Icons.public),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          items: CurrencyHelper.supportedCountries.map((country) {
                            return DropdownMenuItem<CountryCurrencyInfo>(
                              value: country,
                              child: Text('${country.flag} ${country.name} (${country.currency})', style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          onChanged: (country) {
                            if (country != null) setState(() => _selectedCountry = country);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _budgetController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'الميزانية / الراتب',
                            hintText: '0 = بالاتفاق',
                            suffixText: _selectedCountry.currency,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 6. المدينة / العنوان / المنطقة
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: 'المدينة / المنطقة / العنوان',
                      hintText: 'مثال: القاهرة - المعادي، الرياض - حي الياسمين، أو ريموتلي/عن بعد',
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 7. تفاصيل وشروط المهمة أو الوظيفة
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'تفاصيل وشروط الوظيفة / نص الإعلان *',
                      hintText: 'الصق نص الإعلان هنا: المتطلبات، المهام اليومية، أوقات العمل، طريقة التواصل، وأي شروط مهمة...',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'يرجى كتابة تفاصيل وشروط المهمة';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // 8. مصدر الإعلان وملاحظات إدارية
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedSource,
                          decoration: InputDecoration(
                            labelText: 'مصدر الإعلان',
                            prefixIcon: const Icon(Icons.link),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          items: _sources.map((s) {
                            return DropdownMenuItem<String>(
                              value: s,
                              child: Text(s, style: const TextStyle(fontSize: 12)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedSource = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 9. خيار النشر المباشر
                  Container(
                    decoration: BoxDecoration(
                      color: _publishDirectly ? Colors.green.shade50 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _publishDirectly ? Colors.green.shade300 : Colors.grey.shade300),
                    ),
                    child: SwitchListTile(
                      title: const Text('نشر فوري في لوحة المهام الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      subtitle: Text(_publishDirectly ? 'سيظهر الإعلان فوراً للناس والفنيين في الصفحة الرئيسية كـ (مطلوب)' : 'سيُحفظ في قائمة المراجعة ليتم مراجعته لاحقاً قبل النشر', style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                      value: _publishDirectly,
                      activeThumbColor: const Color(0xFF10B981),
                      onChanged: (val) => setState(() => _publishDirectly = val),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // زر الحفظ والنشر
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _submitQuest,
                    icon: _isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.rocket_launch_rounded, size: 20, color: Colors.amber),
                    label: Text(_isLoading ? 'جاري الحفظ والنشر...' : (_publishDirectly ? 'نشر المهمة فوراً في النقابة 🚀' : 'حفظ كمسودة 📝'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
