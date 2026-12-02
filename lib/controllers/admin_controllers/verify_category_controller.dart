import 'package:get/get.dart';

import '../../api_link.dart';
import '../../models/admin_models/category_request_model.dart';
import '../../services/remote/crud.dart';

/// اختيار فئة الطالب وقت التوثيق (إجباري).
class VerifyCategoryController extends GetxController {
  final Crud _crud = Get.find<Crud>();

  List<CategoryOption> categories = [];
  String? selectedId;
  bool loading = false;

  @override
  void onInit() {
    load();
    super.onInit();
  }

  Future<void> load() async {
    loading = true;
    update();
    final result = await _crud.getData(ApiLink.getAllCategory);
    switch (result) {
      case ApiSuccess(data: final body):
        final raw = body['data'];
        if (raw is List) {
          categories = raw
              .whereType<Map>()
              .map((e) => CategoryOption(e['_id']?.toString() ?? '', e['category']?.toString() ?? ''))
              .where((o) => o.id.isNotEmpty)
              .toList();
        }
      case ApiFailure():
        break;
    }
    loading = false;
    update();
  }

  void select(String? id) {
    selectedId = id;
    update();
  }
}
