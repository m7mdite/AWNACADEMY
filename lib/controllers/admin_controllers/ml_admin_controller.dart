import 'dart:async';

import 'package:get/get.dart';

import '../../api_link.dart';
import '../../models/admin_models/ml_model_info.dart';
import '../../services/functions/show_snack.dart';
import '../../services/remote/crud.dart';

/// إدارة الموديلات الذكية: الحالة، التدريب بالخلفية (مع متابعة تلقائية)، النسخ، والسجل.
class MlAdminController extends GetxController {
  final Crud _crud = Get.find<Crud>();

  List<MlModelInfo> models = [];
  final Map<String, List<String>> logs = {};
  bool loading = false;
  String? error;

  Timer? _timer;
  final Map<String, bool> _wasTraining = {};

  String get _base => '${ApiLink.servere}/admin/ml';

  @override
  void onInit() {
    load();
    super.onInit();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      update();
    }

    final result = await _crud.getData('$_base/models');
    switch (result) {
      case ApiSuccess(data: final body):
        final raw = body['data'];
        final list = raw is List
            ? raw.whereType<Map>().map((e) => MlModelInfo.fromJson(Map<String, dynamic>.from(e))).toList()
            : <MlModelInfo>[];
        _notifyFinished(list);
        models = list;
        error = null;
      case ApiFailure(:final message):
        if (!silent) error = message ?? 'تعذر تحميل الموديلات';
    }

    loading = false;
    _syncPolling();
    update();
  }

  // إشعار عند انتهاء تدريب كان شغّالاً
  void _notifyFinished(List<MlModelInfo> fresh) {
    for (final m in fresh) {
      final was = _wasTraining[m.key] ?? false;
      if (was && !m.isTraining) {
        final run = m.lastRun;
        if (run?.status == 'success') {
          showsnack(title: 'اكتمل التدريب', message: m.title);
        } else if (run?.status == 'failed') {
          showsnack(title: 'فشل التدريب', message: run?.error ?? m.title);
        }
      }
      _wasTraining[m.key] = m.isTraining;
    }
  }

  void _syncPolling() {
    final any = models.any((m) => m.isTraining);
    if (any && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
    } else if (!any && _timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  Future<void> _poll() async {
    await load(silent: true);
    for (final m in models.where((m) => m.isTraining)) {
      final r = await _crud.getData('$_base/${m.key}/status');
      if (r is ApiSuccess) {
        final d = r.data['data'];
        if (d is Map && d['log'] is List) {
          logs[m.key] = (d['log'] as List).map((e) => e.toString()).toList();
        }
      }
    }
    update();
  }

  /// يبدأ التدريب بالخلفية. يرجع true إذا بدأ.
  Future<bool> train(String key, {bool useImages = false}) async {
    final result = await _crud.postData('$_base/$key/train', {'use_images': useImages});
    switch (result) {
      case ApiSuccess():
        logs[key] = [];
        await load(silent: true);
        return true;
      case ApiFailure(:final message):
        showsnack(title: 'تعذر بدء التدريب', message: message ?? 'حدث خطأ');
        return false;
    }
  }

  Future<List<MlVersion>> versions(String key) async {
    final r = await _crud.getData('$_base/$key/versions');
    if (r is ApiSuccess && r.data['data'] is List) {
      return (r.data['data'] as List)
          .whereType<Map>()
          .map((e) => MlVersion.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  Future<bool> activate(String key, String versionId) async {
    final r = await _crud.postData('$_base/$key/activate/$versionId', {});
    switch (r) {
      case ApiSuccess():
        showsnack(title: 'تم', message: 'تم تفعيل النسخة');
        await load(silent: true);
        return true;
      case ApiFailure(:final message):
        showsnack(title: 'خطأ', message: message ?? 'تعذر تفعيل النسخة');
        return false;
    }
  }

  Future<List<MlRunItem>> runs(String key) async {
    final r = await _crud.getData('$_base/$key/runs?limit=15');
    if (r is ApiSuccess && r.data['data'] is List) {
      return (r.data['data'] as List)
          .whereType<Map>()
          .map((e) => MlRunItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }
}
