import '../../utils/date_format_ar.dart';

class CategoryOption {
  final String id;
  final String name;
  const CategoryOption(this.id, this.name);

  String get label => name.replaceAll('_', ' ');
}

/// طلب تغيير فئة طالب (من GET /admin/category-requests).
class CategoryRequestItem {
  final String id;
  final String status; // pending | approved | rejected
  final String studentName;
  final String? universityNumber;
  final String? from;
  final String? to;
  final String? reason;
  final String? adminNote;
  final int activeCases;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  const CategoryRequestItem({
    required this.id,
    required this.status,
    required this.studentName,
    this.universityNumber,
    this.from,
    this.to,
    this.reason,
    this.adminNote,
    this.activeCases = 0,
    this.createdAt,
    this.reviewedAt,
  });

  factory CategoryRequestItem.fromJson(Map<String, dynamic> j) => CategoryRequestItem(
        id: j['_id']?.toString() ?? '',
        status: j['status']?.toString() ?? 'pending',
        studentName: j['student_name']?.toString() ?? '',
        universityNumber: j['university_number']?.toString(),
        from: j['from']?.toString(),
        to: j['to']?.toString(),
        reason: j['reason']?.toString(),
        adminNote: j['admin_note']?.toString(),
        activeCases: (j['active_cases'] as num?)?.toInt() ?? 0,
        createdAt: parseServerDate(j['created_at']?.toString()),
        reviewedAt: parseServerDate(j['reviewed_at']?.toString()),
      );
}
