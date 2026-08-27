import 'dart:io';

import 'package:filemanager/feature/file/model/file_model.dart';
import 'package:filemanager/feature/file/service/supabase_storage_service.dart';

class FileRepository {
  final SupabaseStorageService storageService;
  FileRepository({required this.storageService});

  // upload file
  Future<void> uploadFile(File file) async {
    await storageService.uploadFile(file);
  }

  //get all files
  Future<List<FileModel>> getFiles() async {
    return await storageService.getFiles();
  }

  // download files
  Future<File> downloadFile(FileModel file) async {
    return storageService.downloadFile(file);
  }

  // delete files
  Future<void> deleteFile(FileModel file) async {
    await storageService.deleteFile(file);
  }
}
