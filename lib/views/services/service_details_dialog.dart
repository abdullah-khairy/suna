import 'package:flutter/material.dart';
import '../../models/service_request_model.dart';
import '../../models/user_model.dart';
import '../../core/utils/external_launcher.dart';
import '../../services/request_service.dart';
import '../auth/auth_dialog.dart';
import '../widgets/ads/app_ad_banner.dart';

class ServiceDetailsDialog extends StatefulWidget {
  final ServiceRequestModel request;
  final UserModel? currentUser;
  final Function(UserModel) onLoginRequired;
  final VoidCallback onAccepted;

  const ServiceDetailsDialog({super.key, required this.request, required this.currentUser, required this.onLoginRequired, required this.onAccepted});

  @override
  State<ServiceDetailsDialog> createState() => _ServiceDetailsDialogState();
}

class _ServiceDetailsDialogState extends State<ServiceDetailsDialog> {
  final RequestService _requestService = RequestService();
  bool _isAccepting = false;
  late ServiceRequestModel _currentRequest;

  @override
  void initState() {
    super.initState();
    _currentRequest = widget.request;
  }

  bool get _isAssignedToCurrentUser => widget.currentUser != null && _currentRequest.assignedProviderId == widget.currentUser!.id;

  bool get _isClientOwner => widget.currentUser != null && _currentRequest.clientId == widget.currentUser!.id;

  Future<void> _handleAccept() async {
    if (widget.currentUser == null) {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (ctx) => AuthDialog(
          onAuthSuccess: (user) {
            widget.onLoginRequired(user);
          },
        ),
      );
      return;
    }

    setState(() => _isAccepting = true);

    try {
      await _requestService.providerAcceptRequest(requestId: _currentRequest.id, provider: widget.currentUser!);

      setState(() {
        _currentRequest = _currentRequest.copyWith(
          assignedProviderId: widget.currentUser!.id,
          assignedProviderName: widget.currentUser!.name,
          assignedProviderPhone: widget.currentUser!.phone,
          assignedProviderProfession: widget.currentUser!.profession,
          assignedProviderAge: widget.currentUser!.age,
          assignedProviderRating: widget.currentUser!.rating,
          status: RequestStatus.accepted,
        );
      });

      widget.onAccepted();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مبروك! تم قبول الطلب بنجاح وظهرت الآن تفاصيل العميل وموقعه.'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء قبول الطلب: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasAccess = _isAssignedToCurrentUser || _isClientOwner;
    final price = _currentRequest.adminApprovedPrice ?? _currentRequest.suggestedBudget;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان وإغلاق
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _currentRequest.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 20),
              const SizedBox(height: 4),

              // التصنيف والسعر
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.category_outlined, size: 15, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          _currentRequest.category,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      '$price ${_currentRequest.effectiveCurrency}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // وصف الخدمة
              const Text(
                'تفاصيل ومواصفات الطلب:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(_currentRequest.description, style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF334155))),
              ),
              const SizedBox(height: 16),

              // قسم بيانات العميل والموقع (المحمي أو المكشوف)
              if (hasAccess) ...[
                // تم القبول -> إظهار الموقع ورقم الهاتف والأزرار
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            _isClientOwner ? 'بيانات طلبك' : 'بيانات العميل للتواصل:',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('طالب الخدمة: ${_currentRequest.clientName}', style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                      const SizedBox(height: 2),
                      Text('رقم الهاتف: ${_currentRequest.clientPhone}', style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                      if (_currentRequest.addressTitle.isNotEmpty) ...[const SizedBox(height: 2), Text('العنوان: ${_currentRequest.addressTitle}', style: const TextStyle(fontSize: 13, color: Color(0xFF475569)))],
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ExternalLauncher.makePhoneCall(_currentRequest.clientPhone);
                              },
                              icon: const Icon(Icons.call, size: 16),
                              label: const Text('اتصال مباشر', style: TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_currentRequest.clientLocation != null)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ExternalLauncher.openGoogleMaps(latitude: _currentRequest.clientLocation!.latitude, longitude: _currentRequest.clientLocation!.longitude);
                                },
                                icon: const Icon(Icons.directions, size: 16),
                                label: const Text('خرائط جوجل', style: TextStyle(fontWeight: FontWeight.bold)),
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

                // إذا كان هناك مستخدم تم تعيينه وطالب الخدمة يرى بياناته
                if (_currentRequest.assignedProviderName != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.handyman_rounded, color: Color(0xFFD97706), size: 19),
                            SizedBox(width: 8),
                            Text(
                              'المستخدم الذي قبل تقديم الخدمة:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'الاسم: ${_currentRequest.assignedProviderName}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                        ),
                        Text('المهنة: ${_currentRequest.assignedProviderProfession ?? 'مهني متخصص'}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        if (_currentRequest.assignedProviderAge != null) Text('العمر: ${_currentRequest.assignedProviderAge} سنة', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        if (_currentRequest.assignedProviderRating != null)
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'التقييم: ${_currentRequest.assignedProviderRating!.toStringAsFixed(1)} ★',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                        Text('الهاتف: ${_currentRequest.assignedProviderPhone}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            if (_currentRequest.assignedProviderPhone != null) {
                              ExternalLauncher.makePhoneCall(_currentRequest.assignedProviderPhone!);
                            }
                          },
                          icon: const Icon(Icons.phone, size: 16),
                          label: const Text('الاتصال بالمستخدم', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ] else ...[
                // لم يتم القبول بعد -> إخفاء البيانات وإظهار زر القبول
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, color: Color(0xFFD97706), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('موقع العميل الدقيق ورقم هاتفه محميان. عند موافقتك على تقديم الخدمة سيتم كشفهما فوراً لتتواصل معه.', style: TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.3)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: _isAccepting ? null : _handleAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isAccepting ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('قبول هذه المهمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
              const SizedBox(height: 14),
              const AppAdBanner(placement: AdPlacement.detailsBottom),
            ],
          ),
        ),
      ),
    );
  }
}
