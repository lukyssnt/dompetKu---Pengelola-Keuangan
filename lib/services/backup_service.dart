import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../repositories/transaction_repository.dart';

/// Service for backing up and restoring data as JSON.
/// Designed to produce a file suitable for uploading to Google Drive or other cloud storage.
class BackupService {
  final TransactionRepository _repo;

  BackupService({TransactionRepository? repository})
      : _repo = repository ?? TransactionRepository();

  /// Export all data to a JSON file and return the file path.
  Future<String> exportToJsonFile() async {
    final data = await _repo.exportToJson();
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final filePath = '${directory.path}/dompet_backup_$timestamp.json';

    final file = File(filePath);
    await file.writeAsString(jsonString);

    return filePath;
  }

  /// Import data from a JSON file path.
  Future<void> importFromJsonFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File tidak ditemukan: $filePath');
    }

    final jsonString = await file.readAsString();
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    // Validate version
    if (data['version'] == null) {
      throw Exception('Format backup tidak valid');
    }

    await _repo.importFromJson(data);
  }

  /// Export and share the JSON file using the system share dialog.
  Future<void> exportAndShare() async {
    final filePath = await exportToJsonFile();
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'Backup Dompet App',
      text: 'Data backup dari aplikasi Pencatat Keuangan',
    );
  }

  /// Get the raw JSON string for preview
  Future<String> getExportPreview() async {
    final data = await _repo.exportToJson();
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
