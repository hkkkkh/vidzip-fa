import 'package:file_picker/file_picker.dart';

/// Video picking, mirroring the original's VideoPickerService.
/// Uses the system picker (no storage permission needed on Android 13+).
/// file_picker 13: static FilePicker.pickFiles() (multiple) /
/// FilePicker.pickFile() (single), returning PlatformFile(s).
class VideoPickerService {
  Future<List<String>> pickVideos({bool allowMultiple = true}) async {
    if (allowMultiple) {
      final files = await FilePicker.pickFiles(type: FileType.video);
      return files
          .map((f) => f.path)
          .whereType<String>()
          .where((p) => p.isNotEmpty)
          .toList();
    }
    final file = await FilePicker.pickFile(type: FileType.video);
    final path = file?.path;
    return path == null || path.isEmpty ? const [] : [path];
  }

  Future<String?> pickVideo() async {
    final paths = await pickVideos(allowMultiple: false);
    return paths.isEmpty ? null : paths.first;
  }
}
