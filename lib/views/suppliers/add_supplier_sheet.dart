import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/supplier_model.dart';
import '../../core/services/location_service.dart';
import '../../services/supplier_service.dart';

class AddSupplierSheet extends StatefulWidget {
  final VoidCallback onSupplierAdded;

  const AddSupplierSheet({super.key, required this.onSupplierAdded});

  @override
  State<AddSupplierSheet> createState() => _AddSupplierSheetState();
}

class _AddSupplierSheetState extends State<AddSupplierSheet> {
  final _formKey = GlobalKey<FormState>();
  final SupplierService _supplierService = SupplierService();

  final _nameController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedCategory = SupplierModel.categories.first;
  bool _deliveryAvailable = true;
  GeoPoint? _shopLocation;
  bool _isLoadingLocation = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    setState(() => _isLoadingLocation = true);
    final loc = await LocationService.getCurrentLocation();
    if (mounted) {
      setState(() {
        _shopLocation = loc;
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final supplier = SupplierModel(
        id: '',
        name: _nameController.text.trim(),
        ownerName: _ownerController.text.trim(),
        phone: _phoneController.text.trim(),
        category: _selectedCategory,
        description: _descController.text.trim(),
        addressTitle: _addressController.text.trim(),
        location: _shopLocation,
        deliveryAvailable: _deliveryAvailable,
        createdAt: DateTime.now(),
      );

      await _supplierService.addSupplier(supplier);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تمت إضافة محلك بنجاح! سيظهر الآن للفنيين والعملاء في منطقتك ✓'),
            backgroundColor: Color(0xFF059669),
          ),
        );
        widget.onSupplierAdded();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({required String label, required IconData icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
      prefixIcon: Icon(icon, color: const Color(0xFF64748B), size: 20),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF0F172A), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ترويسة الشيت الأنيقة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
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
                        child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إضافة محل أو مورد مون',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            'انضم لدليل الموردين المعتمدين بالنقابة',
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 24),

              // اسم المحل
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration(
                  label: 'اسم المحل / المورد',
                  hint: 'مثال: الأمل لتجارة وتوريد مواد البناء والسباكة',
                  icon: Icons.store_rounded,
                ),
                validator: (v) => v == null || v.isEmpty ? 'يرجى كتابة اسم المحل' : null,
              ),
              const SizedBox(height: 12),

              // اسم المسؤول ورقم الهاتف
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ownerController,
                      decoration: _inputDecoration(
                        label: 'اسم المسؤول',
                        icon: Icons.person_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        label: 'رقم الهاتف للطلبات',
                        icon: Icons.phone_rounded,
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'مطلوب' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // قسم ونوع المونة
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _inputDecoration(
                  label: 'قسم ونوع المونة',
                  icon: Icons.category_rounded,
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(16),
                items: SupplierModel.categories.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c, style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A))),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 12),

              // العنوان المكتوب
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration(
                  label: 'العنوان والمنطقة بالتفصيل',
                  hint: 'المدينة، اسم الشارع، وأقرب علامة مميزة',
                  icon: Icons.location_on_outlined,
                ),
                validator: (v) => v == null || v.isEmpty ? 'يرجى كتابة العنوان' : null,
              ),
              const SizedBox(height: 12),

              // وصف المنتجات والمون المتوفرة
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: _inputDecoration(
                  label: 'المنتجات والمون المتوفرة',
                  hint: 'مثال: أسمنت ممتاز، رمل ناعم وخشن، بويات ودهانات، مواسير ومحابس...',
                  icon: Icons.inventory_2_outlined,
                ),
                validator: (v) => v == null || v.isEmpty ? 'يرجى توضيح المنتجات المتوفرة' : null,
              ),
              const SizedBox(height: 12),

              // توفر التوصيل
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'هل يتوفر توصيل ونقل للموقع؟',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  subtitle: const Text(
                    'سيظهر للمستخدمين والفنيين أنك توفر شحن ونقل سريع',
                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                  value: _deliveryAvailable,
                  activeThumbColor: const Color(0xFFF59E0B),
                  activeTrackColor: const Color(0xFFFEF3C7),
                  onChanged: (val) => setState(() => _deliveryAvailable = val),
                ),
              ),
              const SizedBox(height: 12),

              // الموقع الجغرافي
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.my_location_rounded, color: Color(0xFFF59E0B), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _shopLocation != null
                            ? 'تم تحديد إحداثيات المحل على الخريطة ✓'
                            : (_isLoadingLocation
                                ? 'جاري تحديد إحداثيات المحل بدقة...'
                                : 'لم يتم تحديد الإحداثيات بعد'),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoadingLocation ? null : _fetchLocation,
                      child: const Text('تحديث الموقع', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // زر الإضافة
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.add_business_rounded, size: 20, color: Colors.amber),
                label: Text(
                  _isSubmitting ? 'جاري الإضافة...' : 'إضافة المحل إلى دليل الموردين',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
