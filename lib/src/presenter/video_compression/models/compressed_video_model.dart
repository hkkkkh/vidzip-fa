import 'dart:convert';

/// A compressed video entry, mirroring the original's
/// CompressedVideoModel (name, paths, sizes, duration, date).
class CompressedVideoModel {
  final String id;
  final String name;
  final String path;
  final String originalPath;
  final int originalSize;
  final int compressedSize;
  final int durationMs;
  final int width;
  final int height;
  final DateTime createdAt;

  const CompressedVideoModel({
    required this.id,
    required this.name,
    required this.path,
    required this.originalPath,
    required this.originalSize,
    required this.compressedSize,
    required this.durationMs,
    required this.width,
    required this.height,
    required this.createdAt,
  });

  int get savedBytes => originalSize - compressedSize;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'path': path,
        'originalPath': originalPath,
        'originalSize': originalSize,
        'compressedSize': compressedSize,
        'durationMs': durationMs,
        'width': width,
        'height': height,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CompressedVideoModel.fromJson(Map<String, dynamic> json) {
    return CompressedVideoModel(
      id: json['id'] as String,
      name: json['name'] as String,
      path: json['path'] as String,
      originalPath: json['originalPath'] as String? ?? '',
      originalSize: (json['originalSize'] as num).toInt(),
      compressedSize: (json['compressedSize'] as num).toInt(),
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static String encodeList(List<CompressedVideoModel> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<CompressedVideoModel> decodeList(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CompressedVideoModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  CompressedVideoModel copyWith({String? name, String? path}) {
    return CompressedVideoModel(
      id: id,
      name: name ?? this.name,
      path: path ?? this.path,
      originalPath: originalPath,
      originalSize: originalSize,
      compressedSize: compressedSize,
      durationMs: durationMs,
      width: width,
      height: height,
      createdAt: createdAt,
    );
  }
}
