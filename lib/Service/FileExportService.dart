import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Saves raw bytes returned by the backend (PDF / CSV) to a temporary file
/// and opens the OS share sheet so the user can save or send it.
class FileExportService {
  static Future<void> saveAndShare({
    required List<int> bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(Uint8List.fromList(bytes));

    await Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType, name: fileName)],
      subject: fileName,
    );
  }
}
