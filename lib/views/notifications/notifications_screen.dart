import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../../services/notification_service.dart';
import '../client/my_requests_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final String userId;
  final UserModel? currentUser;

  const NotificationsScreen({super.key, required this.userId, this.currentUser});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  String _selectedFilter = 'all'; // 'all', 'unread', 'requests'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Row(
          children: const [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF1E293B),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.notifications_active, color: Color(0xFFF59E0B), size: 18),
              ),
            ),
            SizedBox(width: 10),
            Text(
              'مركز التنبيهات والإشعارات',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await _notificationService.markAllAsRead(widget.userId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تعليم كافة الإشعارات كمقروءة ✓'),
                    backgroundColor: Color(0xFF0F172A),
                  ),
                );
              }
            },
            icon: const Icon(Icons.done_all_rounded, color: Color(0xFFF59E0B), size: 18),
            label: const Text(
              'قراءة الكل',
              style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _notificationService.streamUserNotifications(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B)));
          }

          final allNotifications = snapshot.data ?? [];
          final unreadCount = allNotifications.where((n) => !n.isRead).length;

          // تطبيق الفلتر المحدد
          final filteredList = allNotifications.where((n) {
            if (_selectedFilter == 'unread') return !n.isRead;
            if (_selectedFilter == 'requests') return n.relatedRequestId != null;
            return true;
          }).toList();

          return CustomScrollView(
            slivers: [
              // 1. بانر الإحصائية السريعة والفلاتر
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: unreadCount > 0 ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                unreadCount > 0
                                    ? 'لديك $unreadCount تنبيهات جديدة تحتاج انتباهك'
                                    : 'كافة إشعاراتك وتنبيهاتك محدثة ✓',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF334155),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${allNotifications.length} إشعار',
                              style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // أزرار الفلترة السريعة
                      Row(
                        children: [
                          _buildFilterButton('all', 'الكل (${allNotifications.length})'),
                          const SizedBox(width: 8),
                          _buildFilterButton('unread', 'غير المقروءة ($unreadCount)'),
                          const SizedBox(width: 8),
                          _buildFilterButton('requests', 'المهام والطلبات'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. حالة القائمة الفارغة
              if (filteredList.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              size: 54,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _selectedFilter == 'unread'
                                ? 'لا توجد أي إشعارات غير مقروءة'
                                : 'لا توجد إشعارات مسجلة حالياً',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'ستصلك تنبيهات فورية هنا عند قبول خدماتك، أو تعديل الأسعار، أو اعتماد المهام.',
                            style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.4),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                // 3. قائمة كروت الإشعارات الفخمة
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final n = filteredList[index];
                        return _NotificationCard(
                          notification: n,
                          onTap: () {
                            if (!n.isRead) {
                              _notificationService.markAsRead(n.id);
                            }
                            if (widget.currentUser != null && n.relatedRequestId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MyRequestsScreen(currentUser: widget.currentUser!),
                                ),
                              );
                            }
                          },
                          onDelete: () {
                            _notificationService.deleteNotification(n.id);
                          },
                        );
                      },
                      childCount: filteredList.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterButton(String key, String label) {
    final isSelected = _selectedFilter == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFF334155),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  IconData _getIcon() {
    switch (notification.type) {
      case 'accepted':
        return Icons.handshake_rounded;
      case 'price_modified':
        return Icons.price_change_rounded;
      case 'withdrawn':
        return Icons.warning_amber_rounded;
      case 'completed':
        return Icons.verified_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  List<Color> _getGradient() {
    switch (notification.type) {
      case 'accepted':
        return const [Color(0xFF10B981), Color(0xFF059669)];
      case 'price_modified':
        return const [Color(0xFFF59E0B), Color(0xFFD97706)];
      case 'withdrawn':
        return const [Color(0xFFEF4444), Color(0xFFB91C1C)];
      case 'completed':
        return const [Color(0xFF6366F1), Color(0xFF4F46E5)];
      default:
        return const [Color(0xFF0F172A), Color(0xFF1E293B)];
    }
  }

  Color _getPrimaryColor() {
    switch (notification.type) {
      case 'accepted':
        return const Color(0xFF059669);
      case 'price_modified':
        return const Color(0xFFD97706);
      case 'withdrawn':
        return const Color(0xFFDC2626);
      case 'completed':
        return const Color(0xFF4F46E5);
      default:
        return const Color(0xFF0F172A);
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return '${dt.year}/${dt.month}/${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _getGradient();
    final primaryColor = _getPrimaryColor();
    final isUnread = !notification.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: Key(notification.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, color: Colors.white, size: 24),
              SizedBox(width: 6),
              Text('حذف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread ? primaryColor.withValues(alpha: 0.35) : const Color(0xFFF1F5F9),
              width: isUnread ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isUnread
                    ? primaryColor.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // أيقونة ملونة ثلاثية الأبعاد
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: gradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: gradient.first.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(_getIcon(), color: Colors.white, size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // محتوى الإشعار
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.5,
                                    color: isUnread ? const Color(0xFF0F172A) : const Color(0xFF334155),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    _formatTime(notification.createdAt),
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                  ),
                                  if (isUnread) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF59E0B),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            notification.body,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                              height: 1.35,
                            ),
                          ),
                          if (notification.relatedRequestId != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'متابعة الطلب',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: primaryColor,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded, size: 12, color: primaryColor),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
