import '../../utils/date_format_ar.dart';

class MlClassCount {
  final String label;
  final int count;
  const MlClassCount(this.label, this.count);

  static List<MlClassCount> list(dynamic raw) => raw is List
      ? raw
          .whereType<Map>()
          .map((e) => MlClassCount(e['label']?.toString() ?? '', (e['count'] as num?)?.toInt() ?? 0))
          .toList()
      : <MlClassCount>[];
}

class MlLastRun {
  final String status; // running | success | failed
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? error;
  final bool auto;

  const MlLastRun({
    required this.status,
    this.startedAt,
    this.finishedAt,
    this.error,
    this.auto = false,
  });

  static MlLastRun? tryParse(dynamic j) {
    if (j is! Map) return null;
    return MlLastRun(
      status: j['status']?.toString() ?? '',
      startedAt: parseServerDate(j['started_at']?.toString()),
      finishedAt: parseServerDate(j['finished_at']?.toString()),
      error: j['error']?.toString(),
      auto: j['auto'] == true,
    );
  }
}

/// حالة موديل ذكي واحد (من GET /admin/ml/models).
class MlModelInfo {
  final String key; // acceptance | case_type
  final String title;
  final String description;
  final bool supportsImages;
  final bool trained;
  final String? activeVersion;
  final DateTime? trainedAt;
  final double? accuracy;
  final double? balancedAccuracy;
  final double? baselineAccuracy;
  final int? samples;
  final bool imageMode;
  final List<MlClassCount> classCounts;
  final String? reliabilityLevel; // high | medium | low
  final List<String> reliabilityReasons;
  final bool isTraining;
  final MlLastRun? lastRun;
  final int dataTotal;
  final List<MlClassCount> dataClasses;
  final int newSinceTraining;
  final bool canTrain;
  final String? cannotTrainReason;

  const MlModelInfo({
    required this.key,
    required this.title,
    required this.description,
    required this.supportsImages,
    required this.trained,
    this.activeVersion,
    this.trainedAt,
    this.accuracy,
    this.balancedAccuracy,
    this.baselineAccuracy,
    this.samples,
    this.imageMode = false,
    this.classCounts = const [],
    this.reliabilityLevel,
    this.reliabilityReasons = const [],
    this.isTraining = false,
    this.lastRun,
    this.dataTotal = 0,
    this.dataClasses = const [],
    this.newSinceTraining = 0,
    this.canTrain = false,
    this.cannotTrainReason,
  });

  factory MlModelInfo.fromJson(Map<String, dynamic> j) {
    final rel = j['reliability'];
    final data = j['data'] is Map ? Map<String, dynamic>.from(j['data']) : <String, dynamic>{};
    return MlModelInfo(
      key: j['key']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      description: j['description']?.toString() ?? '',
      supportsImages: j['supports_images'] == true,
      trained: j['trained'] == true,
      activeVersion: j['active_version']?.toString(),
      trainedAt: parseServerDate(j['trained_at']?.toString()),
      accuracy: (j['accuracy'] as num?)?.toDouble(),
      balancedAccuracy: (j['balanced_accuracy'] as num?)?.toDouble(),
      baselineAccuracy: (j['baseline_accuracy'] as num?)?.toDouble(),
      samples: (j['samples'] as num?)?.toInt(),
      imageMode: j['image_mode'] == true,
      classCounts: MlClassCount.list(j['class_counts']),
      reliabilityLevel: rel is Map ? rel['level']?.toString() : null,
      reliabilityReasons: rel is Map && rel['reasons'] is List
          ? (rel['reasons'] as List).map((e) => e.toString()).toList()
          : const [],
      isTraining: j['is_training'] == true,
      lastRun: MlLastRun.tryParse(j['last_run']),
      dataTotal: (data['total'] as num?)?.toInt() ?? 0,
      dataClasses: MlClassCount.list(data['classes']),
      newSinceTraining: (data['new_since_training'] as num?)?.toInt() ?? 0,
      canTrain: j['can_train'] == true,
      cannotTrainReason: j['cannot_train_reason']?.toString(),
    );
  }
}

class MlVersion {
  final String id;
  final DateTime? trainedAt;
  final int? samples;
  final double? accuracy;
  final double? balancedAccuracy;
  final String? reliability;
  final bool imageMode;
  final bool active;

  const MlVersion({
    required this.id,
    this.trainedAt,
    this.samples,
    this.accuracy,
    this.balancedAccuracy,
    this.reliability,
    this.imageMode = false,
    this.active = false,
  });

  factory MlVersion.fromJson(Map<String, dynamic> j) => MlVersion(
        id: j['id']?.toString() ?? '',
        trainedAt: parseServerDate(j['trained_at']?.toString()),
        samples: (j['samples'] as num?)?.toInt(),
        accuracy: (j['accuracy'] as num?)?.toDouble(),
        balancedAccuracy: (j['balanced_accuracy'] as num?)?.toDouble(),
        reliability: j['reliability']?.toString(),
        imageMode: j['image_mode'] == true,
        active: j['active'] == true,
      );
}

class MlRunItem {
  final String status;
  final bool auto;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? error;
  final double? accuracy;
  final int? samples;

  const MlRunItem({
    required this.status,
    this.auto = false,
    this.startedAt,
    this.finishedAt,
    this.error,
    this.accuracy,
    this.samples,
  });

  factory MlRunItem.fromJson(Map<String, dynamic> j) {
    final r = j['result'];
    return MlRunItem(
      status: j['status']?.toString() ?? '',
      auto: j['auto'] == true,
      startedAt: parseServerDate(j['started_at']?.toString()),
      finishedAt: parseServerDate(j['finished_at']?.toString()),
      error: j['error']?.toString(),
      accuracy: r is Map ? (r['accuracy'] as num?)?.toDouble() : null,
      samples: r is Map ? (r['samples'] as num?)?.toInt() : null,
    );
  }
}
