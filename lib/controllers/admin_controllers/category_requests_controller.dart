import 'package:get/get.dart';

import '../../api_link.dart';
import '../../models/admin_models/category_request_model.dart';
import '../../services/functions/show_snack.dart';
import '../../services/remote/crud.dart';

/// نتيجة محاولة الموافقة.
enum ApproveOutcome { done, needsForce, failed }

/// مراجعة طلبات تغيير فئة الطلاب.
class CategoryRequestsController extends GetxController {
  final Crud _crud = Get.find<Crud>();

  static const statuses = ['pending', 'approved', 'rejected'];
  final Map<String, List<CategoryRequestItem>> items = {for (final s in statuses) s: []};
  final Map<String, bool> loading = {for (final s in statuses) s: false};
  final Map<String, bool> loaded = {for (final s in statuses) s: false};

  String get _base => '${ApiLink.servere}/admin/category-requests';

  @override
  void onInit() {
    for (final s in statuses) {
      load(s);
    }
    super.onInit();
  }

  Future<void> load(String status) async {
    loading[status] = true;
    update();
    final result = await _crud.getData('$_base?status=$status');
    switch (result) {
      case ApiSuccess(data: final body):
        final raw = body['data'];
        items[status] = raw is List
            ? raw.whereType<Map>().map((e) => CategoryRequestItem.fromJson(Map<String, dynamic>.from(e))).toList()
            : [];
      case ApiFailure(:final message):
        showsnack(title: 'خطأ', message: message ?? 'تعذر تحميل الطلبات');
    }
    loading[status] = false;
    loaded[status] = true;
    update();
  }

  Future<void> reloadAll() async {
    for (final s in statuses) {
      await load(s);
    }
  }

  /// الموافقة. إذا عند الطالب حالات جارية والسيرفر طلب تأكيداً يرجع needsForce.
  Future<ApproveOutcome> approve(String id, {bool force = false}) async {
    final result = await _crud.putData('$_base/$id/approve', {'force': force});
    switch (result) {
      case ApiSuccess(data: final body):
        showsnack(title: 'تم', message: body['message']?.toString() ?? 'تمت الموافقة');
        await reloadAll();
        return ApproveOutcome.done;
      case ApiFailure(:final message, :final statusCode):
        if (statusCode == 409 && (message ?? '').contains('قيد المعالجة')) {
          return ApproveOutcome.needsForce;
        }
        showsnack(title: 'خطأ', message: message ?? 'تعذرت الموافقة');
        await reloadAll();
        return ApproveOutcome.failed;
    }
  }

  Future<bool> reject(String id, String note) async {
    final result = await _crud.putData('$_base/$id/reject', {'note': note});
    switch (result) {
      case ApiSuccess(data: final body):
        showsnack(title: 'تم', message: body['message']?.toString() ?? 'تم الرفض');
        await reloadAll();
        return true;
      case ApiFailure(:final message):
        showsnack(title: 'خطأ', message: message ?? 'تعذر الرفض');
        return false;
    }
  }
}
