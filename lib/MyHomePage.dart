import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/user_model.dart';
import 'models/service_request_model.dart';
import 'models/category_model.dart';
import 'services/auth_service.dart';
import 'services/request_service.dart';
import 'core/services/location_service.dart';
import 'core/utils/external_launcher.dart';
import 'core/utils/profession_image_helper.dart';
import 'views/common/craftsman_header_card.dart';
import 'views/auth/auth_dialog.dart';
import 'views/services/service_details_dialog.dart';
import 'views/client/create_request_sheet.dart';
import 'views/client/my_requests_screen.dart';
import 'views/admin/admin_dashboard_screen.dart';
import 'views/suppliers/suppliers_view.dart';
import 'views/suppliers/add_supplier_sheet.dart';
import 'views/notifications/notifications_screen.dart';
import 'views/widgets/ads/app_ad_banner.dart';
import 'views/professionals/professionals_directory_screen.dart';
import 'views/professionals/professional_profile_screen.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AuthService _authService = AuthService();
  final RequestService _requestService = RequestService();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  UserModel? _currentUser;
  bool _isLoading = true;
  String _selectedCategoryFilter = 'الكل';
  GeoPoint? _deviceLocation;
  int _currentNavIndex = 0; // 0: الرئيسية (دليل المحترفين), 1: الطلبات والمهام, 2: الموردين, 3: الملف الشخصي
  Size? mediaSize;
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() => _isLoading = true);

    try {
      // 2. استرجاع المستخدم المسجل مسبقاً إن وجد
      _currentUser = await _authService.getCurrentUser();

      // 3. جلب موقع الجهاز للفرز الجغرافي
      // _deviceLocation = await LocationService.getCurrentLocation();

      // // 4. بذر طلبات تجريبية ومحلات تجريبية في حال كانت قاعدة البيانات فارغة لتظهر فوراً
      // await _requestService.seedInitialDemoServicesIfEmpty();
      // await _supplierService.seedInitialDemoSuppliersIfEmpty();
    } catch (_) {
      // التعامل بسلاسة مع عدم توفر اتصال
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openAuthDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AuthDialog(
        onAuthSuccess: (user) {
          setState(() => _currentUser = user);
        },
      ),
    );
  }

  void _openAdminDashboard() {
    if (_currentUser == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => AdminDashboardScreen(adminUser: _currentUser!))).then((_) => setState(() {}));
  }

  void _openMyRequestsScreen() {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تسجيل الدخول أولاً للوصول لطلباتك')));
      _openAuthDialog();
      return;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => MyRequestsScreen(currentUser: _currentUser!))).then((_) => setState(() {}));
  }

  void _openNotificationsScreen() {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تسجيل الدخول لعرض الإشعارات والتنبيهات')));
      _openAuthDialog();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(userId: _currentUser!.id, currentUser: _currentUser),
      ),
    ).then((_) => setState(() {}));
  }

  void _openCreateRequestSheet() {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تسجيل الدخول أولاً لطلب خدمة')));
      _openAuthDialog();
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => CreateRequestSheet(currentUser: _currentUser!, onRequestCreated: () => setState(() {})),
    );
  }

  void _openAddSupplierSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => AddSupplierSheet(onSupplierAdded: () => setState(() {})),
    );
  }

  void _openServiceDetails(ServiceRequestModel request) {
    showDialog(
      context: context,
      builder: (ctx) => ServiceDetailsDialog(
        request: request,
        currentUser: _currentUser,
        onLoginRequired: (user) {
          setState(() => _currentUser = user);
        },
        onAccepted: () {
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    mediaSize = MediaQuery.of(context).size;
    bool isMobile = mediaSize!.width < 700;
    final isAdmin = _currentUser?.role == UserRole.admin;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF7F8FA),
      drawer: _buildAppDrawer(isAdmin),

      // appBar: (_currentNavIndex != 1)
      //     ? null
      //     : AppBar(
      //         backgroundColor: const Color(0xFF0F172A),
      //         foregroundColor: Colors.white,
      //         elevation: 0,
      //         title: Row(
      //           children: [
      //             Image.asset('images/logo.png', width: 30, height: 30, fit: BoxFit.contain, semanticLabel: 'إشعارات Hiring'),
      //             const SizedBox(width: 8),
      //             const Text(
      //               'لوحة المهام • نقابة المستخدمين',
      //               style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
      //             ),
      //           ],
      //         ),
      //         actions: [
      //           // زر درع الإدارة إذا كان مسجلاً كمسؤول
      //           if (isAdmin)
      //             IconButton(
      //               icon: const Icon(Icons.admin_panel_settings, color: Colors.amber, size: 26),
      //               tooltip: 'لوحة تحكم الإدارة',
      //               onPressed: _openAdminDashboard,
      //             ),

      //           // زر مركز الإشعارات 🔔 مع عدد الإشعارات غير المقروءة
      //           if (_currentUser != null)
      //             StreamBuilder<int>(
      //               stream: _notificationService.streamUnreadCount(_currentUser!.id),
      //               builder: (context, snapshot) {
      //                 final unreadCount = snapshot.data ?? 0;
      //                 return IconButton(
      //                   icon: Badge(
      //                     isLabelVisible: unreadCount > 0,
      //                     label: Text('$unreadCount'),
      //                     backgroundColor: Colors.amber.shade700,
      //                     child: const Icon(Icons.notifications_outlined, color: Colors.white),
      //                   ),
      //                   tooltip: 'مركز الإشعارات والتنبيهات',
      //                   onPressed: _openNotificationsScreen,
      //                 );
      //               },
      //             ),

      //           // زر "طلباتي ومتابعة حالتها" مع إشعار باللون الأحمر إذا كان هناك تعديل يحتاج موافقة
      //           if (_currentUser != null)
      //             StreamBuilder<int>(
      //               stream: _requestService.streamPendingApprovalCount(_currentUser!.id),
      //               builder: (context, snapshot) {
      //                 final pendingCount = snapshot.data ?? 0;
      //                 return IconButton(
      //                   icon: Badge(
      //                     isLabelVisible: pendingCount > 0,
      //                     label: Text('$pendingCount'),
      //                     backgroundColor: Colors.red,
      //                     child: const Icon(Icons.assignment, color: Colors.white),
      //                   ),
      //                   tooltip: 'متابعة الطلبات والأعمال السابقة',
      //                   onPressed: _openMyRequestsScreen,
      //                 );
      //               },
      //             ),

      //           if (_currentUser == null)
      //             Padding(
      //               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      //               child: ElevatedButton.icon(
      //                 onPressed: _openAuthDialog,
      //                 icon: const Icon(Icons.login, size: 16),
      //                 label: const Text('تسجيل الدخول'),
      //                 style: ElevatedButton.styleFrom(
      //                   backgroundColor: Colors.amber,
      //                   foregroundColor: const Color(0xFF0F172A),
      //                   elevation: 0,
      //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      //                 ),
      //               ),
      //             )
      //           else
      //             Padding(
      //               padding: const EdgeInsets.symmetric(horizontal: 8),
      //               child: ActionChip(
      //                 avatar: Icon(isAdmin ? Icons.shield : Icons.person, size: 16, color: isAdmin ? Colors.amber.shade800 : Colors.blue.shade900),
      //                 label: Text(_currentUser!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      //                 backgroundColor: Colors.white,
      //                 onPressed: () {
      //                   if (isAdmin) {
      //                     _openAdminDashboard();
      //                   } else {
      //                     setState(() => _currentNavIndex = 3);
      //                   }
      //                 },
      //               ),
      //             ),
      //         ],
      //       ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildResponsiveBody(isAdmin, isMobile),
      bottomNavigationBar: _buildModernBottomBar(),
    );
  }

  Widget _buildModernBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_outlined, Icons.home, 'الرئيسية'),
                  _buildNavItem(1, Icons.assignment_outlined, Icons.assignment, 'الطلبات'),
                  _buildCenterAddButton(),
                  _buildNavItem(2, Icons.storefront_outlined, Icons.storefront, 'الموردين'),
                  _buildNavItem(3, Icons.person_outline, Icons.person, 'حسابي'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData inactiveIcon, IconData activeIcon, String label) {
    final isSelected = _currentNavIndex == index;
    final color = isSelected ? const Color(0xFFD97706) : const Color(0xFF64748B);
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentNavIndex = index),
        splashColor: Colors.amber.withOpacity(0.1),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isSelected ? activeIcon : inactiveIcon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterAddButton() {
    return GestureDetector(
      onTap: _openCreateRequestSheet,
      child: Container(
        width: 48,
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: const Color(0xFFD97706).withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: const Center(child: Icon(Icons.add, color: Colors.white, size: 28)),
      ),
    );
  }

  Widget _buildAppDrawer(bool isAdmin) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('images/Hirewhght.png', width: 250, height: 150, fit: BoxFit.contain, semanticLabel: 'إشعارات Hiring'),
                const SizedBox(height: 18),
                if (_currentUser != null) ...[
                  Row(
                    children: [
                      if (_currentUser!.isProvider)
                        ProfessionalAvatar(
                          name: _currentUser!.name,
                          avatarUrl: _currentUser!.avatarUrl,
                          profession: _currentUser!.profession,
                          category: _currentUser!.specialtyCategory,
                          radius: 18,
                        )
                      else
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.amber,
                          child: Text(
                            _currentUser!.name.isNotEmpty ? _currentUser!.name[0] : 'U',
                            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentUser!.name,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(_currentUser!.phone, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _openAuthDialog();
                    },
                    icon: const Icon(Icons.login, size: 16),
                    label: const Text('تسجيل الدخول / إنشاء حساب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: const Color(0xFF0F172A),
                      minimumSize: const Size(double.infinity, 38),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: const Icon(Icons.home_outlined, color: Color(0xFF64748B)),
                  title: const Text('دليل المهنيين'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentNavIndex = 0);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.assignment_outlined, color: Color(0xFF64748B)),
                  title: const Text('لوحة المهام'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentNavIndex = 1);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.storefront_outlined, color: Color(0xFF64748B)),
                  title: const Text('دليل الموردين'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentNavIndex = 2);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline, color: Color(0xFF64748B)),
                  title: const Text('الملف الشخصي'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentNavIndex = 3);
                  },
                ),
                const Divider(),
                if (_currentUser != null)
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFF64748B)),
                    title: const Text('طلباتي'),
                    onTap: () {
                      Navigator.pop(context);
                      _openMyRequestsScreen();
                    },
                  ),
                if (isAdmin)
                  ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined, color: Color(0xFF64748B)),
                    title: const Text('لوحة تحكم الإدارة الكاملة', style: TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      _openAdminDashboard();
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined, color: Color(0xFF64748B)),
                  title: const Text('الإشعارات'),
                  onTap: () {
                    Navigator.pop(context);
                    _openNotificationsScreen();
                  },
                ),
                if (_currentUser != null) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      await _authService.logout();
                      setState(() => _currentUser = null);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveBody(bool isAdmin, bool isMobile) {
    final isWideLayout = mediaSize!.width >= 1100 && _currentNavIndex < 2;
    final Widget page;

    if (isWideLayout) {
      page = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildResponsivePane(
              0,
              isAdmin: isAdmin,
              isMobile: isMobile,
            ),
          ),
          Container(width: 1, color: const Color(0xFFE2E8F0)),
          Expanded(
            child: _buildResponsivePane(
              1,
              isAdmin: isAdmin,
              isMobile: isMobile,
              compactServices: true,
            ),
          ),
        ],
      );
    } else {
      page = RefreshIndicator(
        onRefresh: _bootstrap,
        child: _buildCurrentTabBody(isAdmin, isMobile),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: SizedBox(width: double.infinity, child: page),
      ),
    );
  }

  Widget _buildResponsivePane(
    int index, {
    required bool isAdmin,
    required bool isMobile,
    bool compactServices = false,
  }) {
    final isSelected = _currentNavIndex == index;
    final label = index == 0 ? 'دليل الفنيين والمحترفين' : 'الطلبات والمهام';
    final icon = index == 0 ? Icons.engineering_outlined : Icons.assignment_outlined;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
          child: InkWell(
            onTap: () => setState(() => _currentNavIndex = index),
            child: SizedBox(
              height: 42,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: isSelected ? Colors.amber : const Color(0xFF64748B)),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _bootstrap,
            child: _buildCurrentTabBody(
              isAdmin,
              isMobile,
              index: index,
              compactServices: compactServices,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentTabBody(
    bool isAdmin,
    bool isMobile, {
    int? index,
    bool compactServices = false,
  }) {
    switch (index ?? _currentNavIndex) {
      case 0:
        return ProfessionalsDirectoryScreen(currentUser: _currentUser, onOpenNotifications: _openNotificationsScreen, onOpenMenu: () => _scaffoldKey.currentState?.openDrawer());
      case 1:
        return _buildServicesFeed(isAdmin, isMobile || compactServices, compactLayout: compactServices);
      case 2:
        return SuppliersView(userLocation: _deviceLocation, onAddSupplierPressed: _openAddSupplierSheet);
      case 3:
        if (_currentUser != null) {
          return ProfessionalProfileScreen(
            professional: _currentUser!,
            currentUser: _currentUser,
            onProfileUpdated: (updated) {
              setState(() => _currentUser = updated);
            },
          );
        } else {
          return _buildLoginRequiredProfileView();
        }
      default:
        return ProfessionalsDirectoryScreen(currentUser: _currentUser, onOpenNotifications: _openNotificationsScreen, onOpenMenu: () => _scaffoldKey.currentState?.openDrawer());
    }
  }

  Widget _buildLoginRequiredProfileView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(color: Colors.amber.shade100, shape: BoxShape.circle),
                child: Icon(Icons.shield_outlined, size: 38, color: Colors.amber.shade900),
              ),
              const SizedBox(height: 16),
              const Text(
                'بروفايل وبطاقة المستخدم المعتمد',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 8),
              const Text(
                'سجل دخولك الآن لعرض بطاقتك النقابية، ومتابعة رصيدك وأوسمة التميز، ورفع صورتك الشخصية عبر سوبا بيز.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _openAuthDialog,
                icon: const Icon(Icons.login),
                label: const Text('تسجيل الدخول / إنشاء حساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // الواجهة الرئيسية لطلبات الخدمات
  Widget _buildServicesFeed(bool isAdmin, bool isMobile, {bool compactLayout = false}) {
    return Container(
      // constraints: const BoxConstraints(maxWidth: 1000),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (!compactLayout && mediaSize!.width >= 1100)
            Expanded(
              child: Image.asset('images/logo.png', width: 250, height: 250, fit: BoxFit.contain, semanticLabel: 'إشعارات Hiring', opacity: const AlwaysStoppedAnimation(0.2)),
            ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                // شريط تنبيه خاص بمدير النظام
                if (isAdmin)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amber.shade300, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('أنت مسجل كـ "مسؤول النظام"', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('يمكنك مراجعة وتسعير طلبات العملاء وإدارة الفنيين', style: TextStyle(fontSize: 11, color: Colors.black87)),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _openAdminDashboard,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade900, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                            child: const Text('لوحة الإدارة'),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ⚠️ إشعار عاجل للعميل إذا قام الأدمن بتعديل تسعيرة أي من طلباته
                if (_currentUser != null)
                  StreamBuilder<int>(
                    stream: _requestService.streamPendingApprovalCount(_currentUser!.id),
                    builder: (context, snapshot) {
                      final pendingCount = snapshot.data ?? 0;
                      if (pendingCount == 0) return const SliverToBoxAdapter(child: SizedBox.shrink());

                      return SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.orange.shade400, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.notification_important, color: Colors.orange.shade900, size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'إشعار: لديك ($pendingCount) طلب تم تعديل تسعيرته من الإدارة!',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.orange.shade900),
                                    ),
                                    const Text('اضغط هنا لمراجعة السعر الجديد والموافقة عليه أو حذف الطلب.', style: TextStyle(fontSize: 11, color: Colors.black87)),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: _openMyRequestsScreen,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                                child: const Text('مراجعة الآن'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                // 🌟 إشعار للعميل لتأكيد تمام الخدمة وتقييم الفني
                if (_currentUser != null)
                  StreamBuilder<int>(
                    stream: _requestService.streamPendingConfirmationCount(_currentUser!.id),
                    builder: (context, snapshot) {
                      final confirmCount = snapshot.data ?? 0;
                      if (confirmCount == 0) return const SliverToBoxAdapter(child: SizedBox.shrink());

                      return SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.green.shade400, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.stars_rounded, color: Colors.green.shade900, size: 28),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'إشعار: لديك ($confirmCount) خدمة بانتظار تأكيدك وتقييم الفني!',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green.shade900),
                                    ),
                                    const Text('أفاد الفني بإتمام العمل؛ يرجى تأكيد الاستلام وتقييم التجربة.', style: TextStyle(fontSize: 11, color: Colors.black87)),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: _openMyRequestsScreen,
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                                child: const Text('تأكيد وتقييم ⭐'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                // 1. الكارت العلوي لطلب بيانات المستخدم (الاسم، المهنة، العمر) أو عرض حسابه المعتمد
                SliverToBoxAdapter(
                  child: CraftsmanHeaderCard(
                    currentUser: _currentUser,
                    onUserUpdated: (user) {
                      setState(() => _currentUser = user);
                    },
                    onLogout: () async {
                      await _authService.logout();
                      setState(() => _currentUser = null);
                    },
                  ),
                ),

                // بانر سريع لقسم المحترفين والموظفين المتاحين (Hire   Group)
                // SliverToBoxAdapter(
                //   child: Container(
                //     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                //     padding: const EdgeInsets.all(14),
                //     decoration: BoxDecoration(
                //       gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                //       borderRadius: BorderRadius.circular(18),
                //       boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 10, offset: const Offset(0, 4))],
                //     ),
                //     child: Row(
                //       children: [
                //         Container(
                //           padding: const EdgeInsets.all(10),
                //           decoration: BoxDecoration(
                //             gradient: const LinearGradient(colors: [Color(0xFFEAB308), Color(0xFFCA8A04)]),
                //             borderRadius: BorderRadius.circular(12),
                //           ),
                //           child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 26),
                //         ),
                //         const SizedBox(width: 12),
                //         const Expanded(
                //           child: Column(
                //             crossAxisAlignment: CrossAxisAlignment.start,
                //             children: [
                //               Text(
                //                 'دليل المحترفين والموظفين المتاحين 👷‍♂️💻',
                //                 style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                //               ),
                //               SizedBox(height: 2),
                //               Text('تصفح نخبة المهندسين، المبرمجين، والرسامين الحقيقيين', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                //             ],
                //           ),
                //         ),
                //         ElevatedButton(
                //           onPressed: () {
                //             setState(() => _currentNavIndex = 1);
                //           },
                //           style: ElevatedButton.styleFrom(
                //             backgroundColor: Colors.amber,
                //             foregroundColor: const Color(0xFF0F172A),
                //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                //           ),
                //           child: const Text('تصفح الآن', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),

                // 2. كارت الخدمة المقبولة الجارية تحت كارت اليوزر مباشرة (مع إمكانية الاعتذار عنها أو إنهائها)
                if (_currentUser != null)
                  StreamBuilder<List<ServiceRequestModel>>(
                    stream: _requestService.streamProviderActiveAcceptedRequests(_currentUser!.id),
                    builder: (context, snapshot) {
                      final activeJobs = snapshot.data ?? [];
                      if (activeJobs.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((context, index) {
                            return _buildActiveAcceptedJobCard(activeJobs[index]);
                          }, childCount: activeJobs.length),
                        ),
                      );
                    },
                  ),

                // زر وصول سريع لشاشة "متابعة الحالة" للعميل والمستخدم
                if (_currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: OutlinedButton.icon(
                        onPressed: _openMyRequestsScreen,
                        icon: const Icon(Icons.history, size: 18, color: Colors.amber),
                        label: const Text(
                          'متابعة الحالة (الطلبات والأعمال السابقة المنجزة)',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF334155)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),

                // 3. شريط فلاتر التصنيفات السريعة (سباكة، كهرباء، تكييف...)
                if (isMobile)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'الخدمات المطلوبة في منطقتك:',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.amber, overflow: TextOverflow.visible),
                              ),
                              TextButton(
                                onPressed: () async {
                                  _deviceLocation = await LocationService.getCurrentLocation();
                                },
                                child: Row(
                                  children: [
                                    const Icon(Icons.near_me, color: Colors.amber, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      _deviceLocation != null ? 'قريب منك' : 'جميع المناطق',
                                      style: const TextStyle(fontSize: 12, color: Colors.amber, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [_buildCategoryChip('الكل'), ...ServiceCategory.defaultCategories.map((c) => _buildCategoryChip(c.name))]),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 8)),

                // 4. قائمة الخدمات المنشورة في المنطقة
                if (isMobile)
                  StreamBuilder<List<ServiceRequestModel>>(
                    stream: _requestService.streamAllPublishedRequests(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }

                      final allRequests = snapshot.data ?? [];

                      final filteredRequests = _selectedCategoryFilter == 'الكل' ? allRequests : allRequests.where((r) => r.category == _selectedCategoryFilter).toList();

                      if (filteredRequests.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                Icon(Icons.search_off, size: 55, color: Colors.grey.shade400),
                                const SizedBox(height: 10),
                                Text(_selectedCategoryFilter == 'الكل' ? 'لا توجد خدمات مطلوبة في منطقتك حالياً.' : 'لا توجد طلبات في تصنيف "$_selectedCategoryFilter" حالياً.', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((context, index) {
                            final req = filteredRequests[index];
                            // عرض إعلان غير مزعج بعد كل 5 كروت في الخلاصة
                            final bool showAdAfterThis = (index > 0 && index % 5 == 0);
                            if (showAdAfterThis) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildServiceCard(req),
                                  const AppAdBanner(placement: AdPlacement.feedInline),
                                ],
                              );
                            }
                            return _buildServiceCard(req);
                          }, childCount: filteredRequests.length),
                        ),
                      );
                    },
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
          if (!compactLayout && mediaSize!.width >= 700)
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // 3. شريط فلاتر التصنيفات السريعة (سباكة، كهرباء، تكييف...)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'الخدمات المطلوبة في منطقتك:',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.amber),
                              ),
                              TextButton(
                                onPressed: () async {
                                  _deviceLocation = await LocationService.getCurrentLocation();
                                },
                                child: Row(
                                  children: [
                                    const Icon(Icons.near_me, color: Colors.amber, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      _deviceLocation != null ? 'قريب منك' : 'جميع المناطق',
                                      style: const TextStyle(fontSize: 12, color: Colors.amber, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: [_buildCategoryChip('الكل'), ...ServiceCategory.defaultCategories.map((c) => _buildCategoryChip(c.name))]),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 8)),

                  // 4. قائمة الخدمات المنشورة في المنطقة
                  StreamBuilder<List<ServiceRequestModel>>(
                    stream: _requestService.streamAllPublishedRequests(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }

                      final allRequests = snapshot.data ?? [];

                      final filteredRequests = _selectedCategoryFilter == 'الكل' ? allRequests : allRequests.where((r) => r.category == _selectedCategoryFilter).toList();

                      if (filteredRequests.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                Icon(Icons.search_off, size: 55, color: Colors.grey.shade400),
                                const SizedBox(height: 10),
                                Text(_selectedCategoryFilter == 'الكل' ? 'لا توجد خدمات مطلوبة في منطقتك حالياً.' : 'لا توجد طلبات في تصنيف "$_selectedCategoryFilter" حالياً.', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((context, index) {
                            final req = filteredRequests[index];
                            // عرض إعلان غير مزعج بعد كل 5 كروت في الخلاصة
                            final bool showAdAfterThis = (index > 0 && index % 5 == 0);
                            if (showAdAfterThis) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildServiceCard(req),
                                  const AppAdBanner(placement: AdPlacement.feedInline),
                                ],
                              );
                            }
                            return _buildServiceCard(req);
                          }, childCount: filteredRequests.length),
                        ),
                      );
                    },
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // كرت الخدمة المقبولة والجارية التي تظهر تحت كارت اليوزر مباشرة
  Widget _buildActiveAcceptedJobCard(ServiceRequestModel job) {
    final price = job.finalPrice ?? job.adminApprovedPrice ?? job.suggestedBudget;
    final bool isWaitingConfirmation = job.status == RequestStatus.waitingClientConfirmation;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isWaitingConfirmation ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ترويسة الكرت
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(color: isWaitingConfirmation ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9), shape: BoxShape.circle),
                    child: Icon(Icons.handyman_rounded, color: isWaitingConfirmation ? const Color(0xFFD97706) : const Color(0xFF0F172A), size: 17),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'خدمة قبلتها وجاري تنفيذها',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isWaitingConfirmation ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isWaitingConfirmation ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0)),
                ),
                child: Text(
                  isWaitingConfirmation ? 'بانتظار تقييم العميل ⏳' : 'قيد التنفيذ 🛠️',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isWaitingConfirmation ? const Color(0xFFB45309) : const Color(0xFF047857)),
                ),
              ),
            ],
          ),
          const Divider(height: 20),

          // عنوان الخدمة وسعرها
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  job.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              Text(
                '${price.toStringAsFixed(0)} ${job.effectiveCurrency}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('التصنيف: ${job.category}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 8),
          Text(
            job.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 12),

          // بيانات العميل المباشرة والاتصال والموقع
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_pin, color: Color(0xFF0F172A), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'العميل: ${job.clientName}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                if (job.addressTitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(job.addressTitle, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => ExternalLauncher.makePhoneCall(job.clientPhone),
                        icon: const Icon(Icons.call, size: 16),
                        label: const Text('اتصال بالعميل'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 8)),
                      ),
                    ),
                    if (job.clientLocation != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ExternalLauncher.openGoogleMaps(latitude: job.clientLocation!.latitude, longitude: job.clientLocation!.longitude),
                          icon: const Icon(Icons.directions, size: 16),
                          label: const Text('الموقع بالخريطة'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0F172A),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // زرا الإجراءات: الاعتذار عن الخدمة + إتمام الخدمة بنجاح
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmWithdrawJob(job),
                  icon: const Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFEF4444)),
                  label: const Text(
                    'الاعتذار عنها',
                    style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isWaitingConfirmation ? null : () => _confirmCompleteJob(job, price),
                  icon: Icon(isWaitingConfirmation ? Icons.hourglass_top : Icons.check_circle_outline, size: 18),
                  label: Text(isWaitingConfirmation ? 'بانتظار تقييم العميل ⏳' : 'أنهيت العمل (طلب التأكيد) ✅', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isWaitingConfirmation ? const Color(0xFFD97706) : const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // تأكيد الاعتذار عن الخدمة
  Future<void> _confirmWithdrawJob(ServiceRequestModel job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الاعتذار عن تنفيذ المهمة'),
        content: Text('هل أنت متأكد من الاعتذار عن المهمة "${job.title}"؟\n\nسيتم إعادة طرحها للزملاء المستخدمين الآخرين فوراً، وإشعار العميل بذلك.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('تراجع')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('تأكيد الاعتذار', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && _currentUser != null) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      await _requestService.providerWithdrawFromRequest(requestId: job.id, providerName: _currentUser!.name);
      messenger.showSnackBar(const SnackBar(content: Text('تم الاعتذار عن الخدمة وإعادتها لقائمة الطلبات المتاحة للزملاء.'), backgroundColor: Colors.orange));
      setState(() {});
    }
  }

  // إشعار العميل بانتهاء العمل وطلب التأكيد والتقييم
  Future<void> _confirmCompleteJob(ServiceRequestModel job, double price) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إشعار العميل بانتهاء العمل'),
        content: Text('هل تم إنجاز العمل بالكامل لخدمة "${job.title}"؟\n\nسيتم إشعار العميل فوراً لتأكيد استلام الخدمة وتقييمك وإيداع الأجر في محفظتك.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('تأكيد وإشعار العميل ✅', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && _currentUser != null) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      await _requestService.providerRequestClientConfirmation(requestId: job.id, providerName: _currentUser!.name, clientId: job.clientId, serviceTitle: job.title);
      messenger.showSnackBar(const SnackBar(content: Text('تم إرسال إشعار للعميل لتأكيد استلام الخدمة وتقييمك!'), backgroundColor: Colors.green));
      setState(() {});
    }
  }

  // بناء شريحة تصنيف الخدمة
  Widget _buildCategoryChip(String title) {
    final isSelected = _selectedCategoryFilter == title;
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: FilterChip(
        selected: isSelected,
        label: Text(title),
        labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF1E293B), fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
        selectedColor: const Color(0xFF0F172A),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
        ),
        onSelected: (val) {
          setState(() => _selectedCategoryFilter = title);
        },
      ),
    );
  }

  // بناء كرت الخدمة والمهمة بتصميم راقي متطابق مع الهوية الجديدة
  Widget _buildServiceCard(ServiceRequestModel req) {
    final price = req.adminApprovedPrice ?? req.suggestedBudget;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openServiceDetails(req),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.handyman_outlined, size: 14, color: Color(0xFF0F172A)),
                          const SizedBox(width: 6),
                          Text(
                            req.category,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        price > 0 ? '$price ${req.effectiveCurrency}' : 'حسب الاتفاق',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Text(
                  req.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),

                Text(
                  req.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Text(req.addressTitle.isNotEmpty ? req.addressTitle : 'المنطقة القريبة منك', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        _openServiceDetails(req);
                      },
                      icon: const Icon(Icons.arrow_forward, size: 14),
                      label: const Text('تفاصيل المهمة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
