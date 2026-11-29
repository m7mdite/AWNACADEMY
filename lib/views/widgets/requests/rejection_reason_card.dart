import 'package:flutter/material.dart';

import '../../../models/requests_models/treatment_request_model.dart';
import '../../../utils/app_constants/colors_constant.dart';
import '../../../utils/date_format_ar.dart';

/// كرت "سبب الرفض" داخل تفاصيل الطلب المرفوض (يختفي لأي طلب غير مرفوض).
class RejectionReasonCard extends StatelessWidget {
  final TreatmentRequestModel requestModel;
  const RejectionReasonCard({super.key, required this.requestModel});

  @override
  Widget build(BuildContext context) {
    if (requestModel.status != 'rejected') return const SizedBox.shrink();

    final reason = (requestModel.rejectionNote ?? '').trim();
    final when = parseServerDate(requestModel.rejectedAt);
    final color = AppColors.error;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cancel_outlined, color: color),
              const SizedBox(width: 8),
              Text(
                'سبب رفض الحالة',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              if (when != null)
                Text(
                  formatDateAr(when),
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reason.isEmpty ? 'لم يُذكر سبب لهذا الرفض.' : reason,
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
