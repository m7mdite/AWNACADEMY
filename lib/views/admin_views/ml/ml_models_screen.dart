import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/admin_controllers/ml_admin_controller.dart';
import '../../../models/admin_models/ml_model_info.dart';
import '../../../utils/app_constants/colors_constant.dart';
import '../../../utils/date_format_ar.dart';
import '../../widgets/custom_app_bar.dart';

/// إدارة الموديلات الذكية (تدريب، دقة، نسخ، سجل).
class MlModelsScreen extends StatelessWidget {
  const MlModelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(MlAdminController());

    return Scaffold(
      appBar: CustomAppBar(title: 'الموديلات الذكية'),
      body: GetBuilder<MlAdminController>(
        builder: (_) {
          if (c.loading && c.models.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (c.models.isEmpty) {
            return Center(child: Text(c.error ?? 'لا توجد موديلات'));
          }
          return RefreshIndicator(
            onRefresh: () => c.load(silent: true),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: c.models.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _ModelCard(model: c.models[i], controller: c),
            ),
          );
        },
      ),
    );
  }
}

Color _levelColor(String? level) {
  switch (level) {
    case 'high':
      return AppColors.success;
    case 'medium':
      return AppColors.warning;
    default:
      return AppColors.error;
  }
}

String _levelLabel(String? level) {
  switch (level) {
    case 'high':
      return 'موثوقية عالية';
    case 'medium':
      return 'موثوقية متوسطة';
    default:
      return 'موثوقية منخفضة';
  }
}

String _pct(double? v) => v == null ? '—' : '${(v * 100).toStringAsFixed(0)}%';

class _ModelCard extends StatelessWidget {
  final MlModelInfo model;
  final MlAdminController controller;
  const _ModelCard({required this.model, required this.controller});

  @override
  Widget build(BuildContext context) {
    final m = model;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(m.key == 'acceptance' ? Icons.fact_check_outlined : Icons.psychology_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  m.title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              _statusChip(),
            ],
          ),
          const SizedBox(height: 6),
          Text(m.description, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 12),

          if (m.trained) ...[
            Row(
              children: [
                _metric('الدقة', _pct(m.accuracy)),
                _metric('الدقة المتوازنة', _pct(m.balancedAccuracy)),
                _metric('عدد العينات', '${m.samples ?? '—'}'),
              ],
            ),
            if (m.baselineAccuracy != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'للمقارنة: التخمين بالفئة الأكثر شيوعاً يعطي ${_pct(m.baselineAccuracy)}',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ),
            if (m.trainedAt != null)
              Text(
                'آخر تدريب: ${formatDateTimeAr(m.trainedAt!)}${m.imageMode ? ' (بالصور)' : ''}',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            const SizedBox(height: 8),
            _reliability(),
          ] else
            _note('الموديل غير مدرّب بعد.', AppColors.warning),

          const SizedBox(height: 10),
          _dataSection(),

          if (m.isTraining) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(),
            const SizedBox(height: 6),
            Text('التدريب جارٍ بالخلفية…', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
            if ((controller.logs[m.key] ?? []).isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(8),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  (controller.logs[m.key]!).reversed.take(4).toList().reversed.join('\n'),
                  style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
              ),
          ] else if (m.lastRun?.status == 'failed')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _note('آخر محاولة تدريب فشلت: ${m.lastRun?.error ?? ''}', AppColors.error),
            ),

          if (!m.canTrain && m.cannotTrainReason != null && !m.isTraining)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _note(m.cannotTrainReason!, AppColors.warning),
            ),

          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: (m.isTraining || !m.canTrain) ? null : () => _confirmTrain(context),
                icon: const Icon(Icons.model_training, size: 18),
                label: Text(m.trained ? 'إعادة التدريب' : 'تدريب'),
              ),
              OutlinedButton.icon(
                onPressed: m.trained ? () => _showVersions() : null,
                icon: const Icon(Icons.history, size: 18),
                label: const Text('النسخ'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showRuns(),
                icon: const Icon(Icons.list_alt, size: 18),
                label: const Text('سجل التدريب'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip() {
    final (text, color) = model.isTraining
        ? ('قيد التدريب', AppColors.primary)
        : model.trained
            ? ('مدرّب', AppColors.success)
            : ('غير مدرّب', AppColors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color)),
    );
  }

  Widget _metric(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _reliability() {
    final color = _levelColor(model.reliabilityLevel);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_levelLabel(model.reliabilityLevel),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          for (final r in model.reliabilityReasons)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('• $r', style: TextStyle(fontSize: 11, color: AppColors.textPrimary)),
            ),
        ],
      ),
    );
  }

  Widget _dataSection() {
    final m = model;
    final maxCount = m.dataClasses.fold<int>(1, (a, c) => c.count > a ? c.count : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'البيانات المتاحة: ${m.dataTotal} سجل'
          '${m.trained ? ' (جديد منذ آخر تدريب: ${m.newSinceTraining})' : ''}',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        for (final c in m.dataClasses)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Text(c.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: c.count / maxCount, minHeight: 8),
                  ),
                ),
                const SizedBox(width: 6),
                Text('${c.count}', style: TextStyle(fontSize: 11, color: AppColors.textPrimary)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _note(String text, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
    );
  }

  Future<void> _confirmTrain(BuildContext context) async {
    bool useImages = false;
    final ok = await Get.dialog<bool>(
      StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('تدريب: ${model.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('سيعمل التدريب بالخلفية ولن يتأثر التطبيق. يُحفظ كنسخة جديدة ويمكنك الرجوع لأي نسخة سابقة.'),
              if (model.supportsImages) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('استخدام صور الأسنان', style: TextStyle(fontSize: 13)),
                  subtitle: const Text('يحتاج 20 صورة على الأقل ومئات الصور ليفيد فعلاً', style: TextStyle(fontSize: 11)),
                  value: useImages,
                  onChanged: (v) => setState(() => useImages = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(result: false), child: const Text('إلغاء')),
            TextButton(onPressed: () => Get.back(result: true), child: const Text('ابدأ التدريب')),
          ],
        ),
      ),
    );
    if (ok == true) await controller.train(model.key, useImages: useImages);
  }

  Future<void> _showVersions() async {
    final versions = await controller.versions(model.key);
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.7),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: versions.isEmpty
            ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد نسخ')))
            : ListView(
                shrinkWrap: true,
                children: [
                  Text('النسخ المحفوظة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  for (final v in versions)
                    Card(
                      child: ListTile(
                        title: Text(v.trainedAt != null ? formatDateTimeAr(v.trainedAt!) : v.id,
                            style: const TextStyle(fontSize: 13)),
                        subtitle: Text(
                          'دقة ${_pct(v.accuracy)} | متوازنة ${_pct(v.balancedAccuracy)} | عينات ${v.samples ?? '—'}'
                          '${v.imageMode ? ' | صور' : ''}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: v.active
                            ? Chip(label: const Text('مفعّلة', style: TextStyle(fontSize: 11)))
                            : TextButton(
                                onPressed: () async {
                                  Get.back();
                                  await controller.activate(model.key, v.id);
                                },
                                child: const Text('تفعيل'),
                              ),
                      ),
                    ),
                ],
              ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _showRuns() async {
    final runs = await controller.runs(model.key);
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.7),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: runs.isEmpty
            ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('لا توجد عمليات تدريب بعد')))
            : ListView(
                shrinkWrap: true,
                children: [
                  Text('سجل التدريب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  for (final r in runs)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          r.status == 'success'
                              ? Icons.check_circle
                              : r.status == 'failed'
                                  ? Icons.error
                                  : Icons.hourglass_top,
                          color: r.status == 'success'
                              ? AppColors.success
                              : r.status == 'failed'
                                  ? AppColors.error
                                  : AppColors.primary,
                        ),
                        title: Text(
                          '${r.startedAt != null ? formatDateTimeAr(r.startedAt!) : ''}${r.auto ? ' (تلقائي)' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        subtitle: Text(
                          r.status == 'success'
                              ? 'دقة ${_pct(r.accuracy)} | عينات ${r.samples ?? '—'}'
                              : r.status == 'failed'
                                  ? (r.error ?? 'فشل')
                                  : 'قيد التنفيذ',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                ],
              ),
      ),
      isScrollControlled: true,
    );
  }
}
