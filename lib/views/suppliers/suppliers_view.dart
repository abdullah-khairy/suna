import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/supplier_model.dart';
import '../../services/supplier_service.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/external_launcher.dart';
import '../widgets/ads/app_ad_banner.dart';

class SuppliersView extends StatefulWidget {
  final GeoPoint? userLocation;
  final VoidCallback onAddSupplierPressed;

  const SuppliersView({super.key, this.userLocation, required this.onAddSupplierPressed});

  @override
  State<SuppliersView> createState() => _SuppliersViewState();
}

class _SuppliersViewState extends State<SuppliersView> {
  final SupplierService _supplierService = SupplierService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  Size? mediaSize;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    mediaSize = MediaQuery.of(context).size;

    return Row(
      children: [
        if (mediaSize!.width > 850)
          Expanded(
            flex: 2,
            child: Image.asset('images/logo.png', width: 250, height: 250, fit: BoxFit.contain, semanticLabel: 'إشعارات Hiring', opacity: const AlwaysStoppedAnimation(0.2)),
          ),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),

            child: CustomScrollView(
              slivers: [
                // 1. بانر تعريفي لقسم المون
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.15), blurRadius: 14, offset: const Offset(0, 5))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFFF59E0B).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
                          child: const Icon(Icons.storefront_rounded, color: Color(0xFFF59E0B), size: 32),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'دليل المون والمحلات ومراكز التكنولوجيا',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              SizedBox(height: 4),
                              Text('أكثر من 1,000 محل ومورد ومكتبة هندسية لخدمة الفنيين وأصحاب المشاريع في منطقتك.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.3)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. حقل البحث السريع
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'ابحث باسم المحل أو المنطقة أو المونة (مثال: رمل، جوتن، أسلاك)...',
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF0F172A)),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                      },
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 3. شريط فلاتر أقسام المون
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [_buildCategoryFilterChip('الكل'), ...SupplierModel.categories.map((c) => _buildCategoryFilterChip(c))]),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 10)),

                // 4. قائمة المحلات
                StreamBuilder<List<SupplierModel>>(
                  stream: _supplierService.streamSuppliers(category: _selectedCategory, searchQuery: _searchQuery),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(50),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }

                    final suppliers = snapshot.data ?? [];

                    if (suppliers.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.all(40),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(Icons.store_mall_directory_outlined, size: 55, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(_searchQuery.isNotEmpty ? 'لا توجد نتائج تطابق بحثك "$_searchQuery".' : 'لا توجد محلات مسجلة في هذا القسم حالياً.', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                              const SizedBox(height: 10),
                              ElevatedButton.icon(
                                onPressed: widget.onAddSupplierPressed,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('أضف أول محل هنا'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F172A),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // إذا كان موقع المستخدم متوفراً، نرتب المحلات حسب القرب الجغرافي
                    final List<Map<String, dynamic>> sortedList = suppliers.map((s) {
                      double distanceKm = 999.0;
                      String formattedDistance = 'في منطقتك';

                      if (widget.userLocation != null && s.location != null) {
                        distanceKm = LocationService.calculateDistanceInKm(widget.userLocation!, s.location!);
                        formattedDistance = LocationService.formatDistance(distanceKm);
                      }

                      return {'supplier': s, 'distanceKm': distanceKm, 'formattedDistance': formattedDistance};
                    }).toList();

                    if (widget.userLocation != null) {
                      sortedList.sort((a, b) => (a['distanceKm'] as double).compareTo(b['distanceKm'] as double));
                    }

                    return SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                            child: Text(
                              'تم العثور على ${sortedList.length} محل ومورد قريب:',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate((context, index) {
                              final item = sortedList[index];
                              final SupplierModel supplier = item['supplier'];
                              final String distance = item['formattedDistance'];
                              final bool showAdAfterThis = (index > 0 && index % 6 == 0);
                              if (showAdAfterThis) {
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildSupplierCard(supplier, distance),
                                    const AppAdBanner(placement: AdPlacement.feedInline),
                                  ],
                                );
                              }
                              return _buildSupplierCard(supplier, distance);
                            }, childCount: sortedList.length),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilterChip(String category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(category),
        labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF334155), fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
        selectedColor: const Color(0xFF0F172A),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
        ),
        onSelected: (val) {
          setState(() => _selectedCategory = category);
        },
      ),
    );
  }

  Widget _buildSupplierCard(SupplierModel supplier, String distance) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    supplier.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    supplier.category,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (supplier.ownerName.isNotEmpty) Text('المسؤول: ${supplier.ownerName}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),

            const SizedBox(height: 6),
            Text(supplier.description, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.3)),
            const SizedBox(height: 10),

            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFFEF4444)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(supplier.addressTitle.isNotEmpty ? supplier.addressTitle : 'المنطقة القريبة', style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    distance,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (supplier.deliveryAvailable)
              Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 15, color: Color(0xFF10B981)),
                  const SizedBox(width: 4),
                  const Text(
                    'يتوفر توصيل ونقل للموقع 🚚',
                    style: TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.w600),
                  ),
                ],
              ),

            const Divider(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ExternalLauncher.makePhoneCall(supplier.phone);
                    },
                    icon: const Icon(Icons.call, size: 16),
                    label: const Text('اتصال بالمحل', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (supplier.location != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ExternalLauncher.openGoogleMaps(latitude: supplier.location!.latitude, longitude: supplier.location!.longitude);
                      },
                      icon: const Icon(Icons.directions, size: 16),
                      label: const Text('الموقع بالخريطة', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
