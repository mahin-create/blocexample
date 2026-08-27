import 'dart:io';

import 'package:filemanager/feature/file/model/file_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  final SupabaseClient _client = Supabase.instance.client;
  final Map<String, Future<File>> _downloadsInProgress = {};

  static const String bucketName = "files";

  bool _isHiddenOrPlaceholderFile(String fileName) {
    final cleanName = fileName.trim();
    return cleanName.isEmpty ||
        cleanName.startsWith('.') ||
        cleanName == '.emptyFolderPlaceholder';
  }

  // =========================
  // Upload File
  // =========================

  Future<void> uploadFile(File file) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final fileName = file.uri.pathSegments.last;

    if (_isHiddenOrPlaceholderFile(fileName)) {
      throw Exception('Hidden system files are not allowed to upload.');
    }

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

    final dbFiles = (response as List)
        .map((file) => FileModel.fromJson(file))
        .where((file) => !_isHiddenOrPlaceholderFile(file.fileName))
        .toList();

    final storageObjects = await _client.storage
        .from(bucketName)
        .list(path: user.id);
    final storagePaths = <String>{};

    for (final item in storageObjects) {
      final fileName = item.name;
      if (_isHiddenOrPlaceholderFile(fileName)) continue;

      final storagePath = '${user.id}/$fileName';
      storagePaths.add(storagePath);

      final existsInDb = dbFiles.any((file) => file.storagePath == storagePath);
      if (!existsInDb) {
        await _client.from('files').insert({
          'user_id': user.id,
          'file_name': fileName,
          'storage_path': storagePath,
          'size': _getStorageSize(item),
        });
      }
    }

    final validFiles = <FileModel>[];
    for (final file in dbFiles) {
      if (!_isHiddenOrPlaceholderFile(file.fileName) &&
          storagePaths.contains(file.storagePath)) {
        validFiles.add(file);
      } else {
        await _client.from('files').delete().eq('id', file.id);
      }
    }

    if (storagePaths.isNotEmpty) {
      final refreshed = await _client
          .from('files')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (refreshed as List)
          .map((file) => FileModel.fromJson(file))
          .where((file) => !_isHiddenOrPlaceholderFile(file.fileName))
          .where((file) => storagePaths.contains(file.storagePath))
          .toList();
    }

    return validFiles;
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

  Future<File> _getDownloadedFile(FileModel file) async {
    final appDocuments = await getApplicationDocumentsDirectory();
    final downloadDirectory = Directory('${appDocuments.path}/downloads');

    if (!await downloadDirectory.exists()) {
      await downloadDirectory.create(recursive: true);
    }

    final safeName = sanitizeFileName(file.fileName);
    return File('${downloadDirectory.path}/${file.id}_$safeName');
  }

  int _getStorageSize(dynamic item) {
    if (item is Map<String, dynamic>) {
      final metadata = item['metadata'];
      if (metadata is Map) {
        final size = metadata['size'];
        if (size != null) return int.tryParse(size.toString()) ?? 0;
      }
      final size = item['size'];
      if (size != null) return int.tryParse(size.toString()) ?? 0;
    }
    return 0;
  }

  Future<File> downloadFile(FileModel file) async {
    final inProgress = _downloadsInProgress[file.id];
    if (inProgress != null) {
      return inProgress;
    }

    final download = _downloadFile(file);
    _downloadsInProgress[file.id] = download;

    return download.whenComplete(() {
      _downloadsInProgress.remove(file.id);
    });
  }

  Future<File> _downloadFile(FileModel file) async {
    try {
      final localFile = await _getDownloadedFile(file);

      if (await localFile.exists()) {
        return localFile;
      }

      final bytes = await _client.storage
          .from(bucketName)
          .download(file.storagePath);

      final partialFile = File('${localFile.path}.partial');
      await partialFile.writeAsBytes(bytes, flush: true);
      await partialFile.rename(localFile.path);

      return localFile;
    } catch (e) {
      if (e is FileSystemException) {
        rethrow;
      }
      throw Exception('File not found in storage or was already deleted.');
    }
  }

  // =========================
  // Delete File
  // =========================

  Future<void> deleteFile(FileModel file) async {
    await _client.storage.from(bucketName).remove([file.storagePath]);
    await _client.from("files").delete().eq("id", file.id);

    final localFile = await _getDownloadedFile(file);
    if (await localFile.exists()) {
      await localFile.delete();
    }
  }

  // =========================
  // Get File URL
  // =========================

  String getFileUrl(String storagePath) {
    return _client.storage.from(bucketName).getPublicUrl(storagePath);
  }
}
