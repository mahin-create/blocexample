import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:filemanager/feature/file/model/file_model.dart';

class FileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GetAllFiles extends FileEvent {}

class FileUploadEvent extends FileEvent {
  final File file;
  FileUploadEvent({required this.file});

  @override
  List<Object?> get props => [file];
}

class FileDownloadEvent extends FileEvent {
  final FileModel file;
  FileDownloadEvent({required this.file});

  @override
  List<Object?> get props => [file];
}

class FileDeleteEvent extends FileEvent {
  final FileModel file;
  FileDeleteEvent({required this.file});

  @override
  List<Object?> get props => [file];
}

class FileOpenEvent extends FileEvent {
  final FileModel file;
  FileOpenEvent({required this.file});

  @override
  List<Object?> get props => [file];
}
