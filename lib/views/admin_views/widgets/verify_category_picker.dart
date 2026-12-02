import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/admin_controllers/verify_category_controller.dart';
import '../../../utils/app_constants/app_colors.dart';

/// قائمة اختيار فئة الطالب داخل نافذة التوثيق (إجبارية قبل التوثيق).
class VerifyCategoryPicker extends StatefulWidget {
  const VerifyCategoryPicker({super.key});

  @override
  State<VerifyCategoryPicker> createState() => _VerifyCategoryPickerState();
}

class _VerifyCategoryPickerState extends State<VerifyCategoryPicker> {
  @override
  void initState() {
    super.initState();
    // اختيار جديد لكل طالب
    if (Get.isRegistered<VerifyCategoryController>()) {
      Get.delete<VerifyCategoryController>();
    }
    Get.put(VerifyCategoryController());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VerifyCategoryController>(
      builder: (c) {
        if (c.loading && c.categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
          );
        }
        if (c.categories.isEmpty) {
          return Text(
            'لا توجد فئات. أضف فئة من قسم الفئات أولاً.',
            style: TextStyle(color: AppColors.error, fontSize: 12),
          );
        }
        return DropdownButtonFormField<String>(
          initialValue: c.selectedId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'فئة الطالب ',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final o in c.categories) DropdownMenuItem(value: o.id, child: Text(o.label)),
          ],
          onChanged: c.select,
        );
      },
    );
  }
}
