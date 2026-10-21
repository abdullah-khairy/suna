import 'package:flutter/material.dart';
import '../../models/service_request_model.dart';
import '../../services/request_service.dart';

class RateProviderDialog extends StatefulWidget {
  final ServiceRequestModel request;
  final VoidCallback onRated;

  const RateProviderDialog({super.key, required this.request, required this.onRated});

  @override
  State<RateProviderDialog> createState() => _RateProviderDialogState();
}

class _RateProviderDialogState extends State<RateProviderDialog> {
  final RequestService _requestService = RequestService();
  final TextEditingController _reviewController = TextEditingController();

  double _selectedRating = 5.0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  String _getRatingText(double rating) {
    if (rating >= 5.0) return 'خدمة ممتازة ومتقنة للغاية ⭐⭐⭐⭐⭐';
    if (rating >= 4.0) return 'جيد جداً ومحترف 👍';
    if (rating >= 3.0) return 'جيد والتزم بالموعد 👌';
    if (rating >= 2.0) return 'مقبول مع بعض الملاحظات 😐';
    return 'ضعيف / غير راضٍ عن الخدمة 👎';
  }

  Color _getRatingColor(double rating) {
    if (rating >= 4.0) return const Color(0xFFD97706);
    if (rating >= 3.0) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  Future<void> _submitRating() async {
    final providerId = widget.request.assignedProviderId;
    if (providerId == null || providerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لم يتم تحديد فني لهذا الطلب!'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final price = widget.request.finalPrice ?? widget.request.adminApprovedPrice ?? widget.request.suggestedBudget;

      await _requestService.clientConfirmAndRateService(
        requestId: widget.request.id,
        providerId: providerId,
        ratingStars: _selectedRating,
        review: _reviewController.text.trim(),
        finalPrice: price,
      );

      if (mounted) {
        Navigator.pop(context, true);
        widget.onRated();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('شكراً لك! تم تأكيد إتمام الخدمة وتقييم الفني بنجاح ⭐'),
            backgroundColor: Color(0xFF059669),
          ),
        );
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
  Widget build(BuildContext context) {
    final providerName = widget.request.assignedProviderName ?? 'المستخدم';
    final profession = widget.request.assignedProviderProfession ?? 'مهني';
    final price = widget.request.finalPrice ?? widget.request.adminApprovedPrice ?? widget.request.suggestedBudget;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.star_rounded, color: Color(0xFFD97706), size: 22),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'تقييم وإتمام الخدمة',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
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

              // كرت مختصر لبيانات الفني والخدمة
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(Icons.person_rounded, color: Color(0xFFF59E0B), size: 24),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            providerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'المهنة: $profession  •  ${widget.request.title}',
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        '${price.toStringAsFixed(0)} ${widget.request.effectiveCurrency}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // رسالة السؤال
              const Center(
                child: Text(
                  'كيف كانت جودة وإتقان العمل؟',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'تقييمك الصادق يضمن حقوقك ويرفع كفاءة وموثوقية المنظومة',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(height: 14),

              // محدد النجوم التفاعلي (1 إلى 5)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1.0;
                  final isFilled = starValue <= _selectedRating;

                  return IconButton(
                    iconSize: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    icon: Icon(
                      isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isFilled ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
                    ),
                    onPressed: () {
                      setState(() => _selectedRating = starValue);
                    },
                  );
                }),
              ),
              const SizedBox(height: 4),

              // نص التقييم الحالي
              Center(
                child: Text(
                  _getRatingText(_selectedRating),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: _getRatingColor(_selectedRating),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // حقل التعليق الاختياري
              TextField(
                controller: _reviewController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'رأيك وملاحظاتك حول إنجاز العمل (اختياري)',
                  hintText: 'اكتب كلمة تقدير أو ملاحظاتك حول السرعة والالتزام بالجودة...',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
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
                  prefixIcon: const Icon(Icons.rate_review_outlined, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(height: 22),

              // زر التأكيد والتقييم
              ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitRating,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_rounded, size: 20),
                label: Text(
                  _isSubmitting ? 'جاري الاعتماد...' : 'تأكيد تمام الخدمة واعتماد التقييم ✓',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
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
