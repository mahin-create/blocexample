import 'dart:io';
import 'dart:typed_data';

import 'package:filemanager/feature/file/model/file_model.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  final SupabaseClient _client = Supabase.instance.client;

  static const String bucketName = "files";

  // =========================
  // Upload File
  // =========================

  Future<void> uploadFile(File file) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final fileName = basename(file.path);

    final storagePath = "${user.id}/$fileName";

    // Upload actual file

    await _client.storage
        .from(bucketName)
        .upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    // Store file information

    await _client.from("files").insert({
      "user_id": user.id,

      "file_name": fileName,

      "storage_path": storagePath,

      "size": await file.length(),
    });
  }

  // =========================
  // Get User Files
  // =========================

  Future<List<FileModel>> getFiles() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final response = await _client
        .from("files")
        .select()
        .eq("user_id", user.id)
        .order("created_at", ascending: false);

    return (response as List).map((file) => FileModel.fromJson(file)).toList();
  }

  // =========================
  // Download File
  // =========================

  String sanitizeFileName(String name) {
    return name
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();
  }

  Future<File> _getTempFile(String name) async {
    final cacheDir = await getTemporaryDirectory();

    final safeName = sanitizeFileName(name);

    return File('${cacheDir.path}/$safeName');
  }

  Future<Uint8List> downloadFile(String storagePath) async {
    try {
      // Get original file name
      final fileName = basename(storagePath);

      // Download from Supabase
      final bytes = await _client.storage
          .from(bucketName)
          .download(storagePath);

      // Create temporary file
      final tempFile = await _getTempFile(fileName);

      // IMPORTANT: write downloaded bytes
      await tempFile.writeAsBytes(bytes);

      // Open Android/iOS save dialog
      final params = SaveFileDialogParams(
        sourceFilePath: tempFile.path,
        fileName: fileName,
      );

      final savedPath = await FlutterFileDialog.saveFile(params: params);

      print("File saved to: $savedPath");

      // Delete temporary file
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      return bytes;
    } catch (e) {
      print("Download error: $e");
      rethrow;
    }
  }

  // =========================
  // Delete File
  // =========================

  Future<void> deleteFile(FileModel file) async {
    // delete from storage

    await _client.storage.from(bucketName).remove([file.storagePath]);

    // delete metadata

    await _client.from("files").delete().eq("id", file.id);
  }

  // =========================
  // Get File URL
  // =========================

  String getFileUrl(String storagePath) {
    return _client.storage.from(bucketName).getPublicUrl(storagePath);
  }
}
