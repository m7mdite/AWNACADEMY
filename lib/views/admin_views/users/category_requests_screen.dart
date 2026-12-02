import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/admin_controllers/category_requests_controller.dart';
import '../../../models/admin_models/category_request_model.dart';
import '../../../utils/app_constants/app_colors.dart';
import '../../../utils/date_format_ar.dart';
import '../../widgets/custom_app_bar.dart';

/// طلبات تغيير فئة الطلاب: معلّقة | مقبولة | مرفوضة.
class CategoryRequestsScreen extends StatelessWidget {
  const CategoryRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(CategoryRequestsController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: CustomAppBar(title: 'طلبات تغيير الفئة'),
        body: GetBuilder<CategoryRequestsController>(
          builder: (_) => Column(
            children: [
              TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'معلّقة (${c.items['pending']!.length})'),
                  const Tab(text: 'مقبولة'),
                  const Tab(text: 'مرفوضة'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final s in CategoryRequestsController.statuses) _list(c, s),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(CategoryRequestsController c, String status) {
    final list = c.items[status]!;
    if (!(c.loaded[status] ?? false)) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: () => c.load(status),
      child: list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                Center(child: Text('لا توجد طلبات', style: TextStyle(color: AppColors.textSecondary))),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _card(c, list[i]),
            ),
    );
  }

  Widget _card(CategoryRequestsController c, CategoryRequestItem r) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.studentName.isEmpty ? 'طالب' : r.studentName,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              if (r.universityNumber != null)
                Text(r.universityNumber!, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _catChip(r.from ?? 'بدون فئة'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_back, size: 18, color: AppColors.primary),
              ),
              _catChip(r.to ?? '—', highlight: true),
            ],
          ),
          if (r.reason != null && r.reason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('السبب: ${r.reason}', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
          ],
          if (r.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'أُرسل: ${formatDateTimeAr(r.createdAt!)}',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          if (r.status == 'pending') ...[
            if (r.activeCases > 0)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.warning),
                ),
                child: Text(
                  'عند الطالب ${r.activeCases} حالة قيد المعالجة؛ الموافقة ستفك ارتباط مشرفيها ليختار بدلاً منهم.',
                  style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _approve(c, r),
                    child: const Text('موافقة'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _reject(c, r),
                    child: const Text('رفض'),
                  ),
                ),
              ],
            ),
          ] else ...[
            if (r.adminNote != null && r.adminNote!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('ملاحظة الإدارة: ${r.adminNote}',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ),
            if (r.reviewedAt != null)
              Text('تمت المراجعة: ${formatDateAr(r.reviewedAt!)}',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }

  Widget _catChip(String text, {bool highlight = false}) {
    final color = highlight ? AppColors.primary : AppColors.textPrimary;
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(text.replaceAll('_', ' '),
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: color)),
      ),
    );
  }

  Future<void> _approve(CategoryRequestsController c, CategoryRequestItem r) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('الموافقة على تغيير الفئة'),
        content: Text(
          'سيتم نقل ${r.studentName} إلى (${r.to?.replaceAll('_', ' ') ?? ''}).'
          '${r.activeCases > 0 ? '\n\nسيتم فك ارتباط المشرفين بـ ${r.activeCases} حالة جارية.' : ''}',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('موافقة')),
        ],
      ),
    );
    if (ok != true) return;

    // نرسل force=true فقط إذا عرضنا تحذير الحالات الجارية وأكّد الأدمن
    var outcome = await c.approve(r.id, force: r.activeCases > 0);
    if (outcome == ApproveOutcome.needsForce) {
      // ظهرت حالات جديدة بعد تحميل القائمة: نعيد التأكيد
      final again = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('حالات جارية'),
          content: const Text('الطالب عنده حالات قيد المعالجة. الموافقة ستفك ارتباط مشرفيها. هل تتابع؟'),
          actions: [
            TextButton(onPressed: () => Get.back(result: false), child: const Text('لا')),
            TextButton(onPressed: () => Get.back(result: true), child: const Text('نعم')),
          ],
        ),
      );
      if (again == true) outcome = await c.approve(r.id, force: true);
    }
  }

  Future<void> _reject(CategoryRequestsController c, CategoryRequestItem r) async {
    final tc = TextEditingController();
    final note = await Get.dialog<String>(
      AlertDialog(
        title: const Text('رفض طلب تغيير الفئة'),
        content: TextField(
          controller: tc,
          maxLines: 2,
          maxLength: 300,
          decoration: const InputDecoration(labelText: 'سبب الرفض (يصل للطالب)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          TextButton(onPressed: () => Get.back(result: tc.text.trim()), child: const Text('رفض')),
        ],
      ),
    );
    if (note == null) return;
    if (note.length < 3) {
      showSnack();
      return;
    }
    await c.reject(r.id, note);
  }

  void showSnack() => Get.snackbar('تنبيه', 'اكتب سبب الرفض (3 أحرف على الأقل)');
}
