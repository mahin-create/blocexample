import 'package:equatable/equatable.dart';
import 'package:filemanager/feature/file/model/file_model.dart';

class FileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FileInitial extends FileState {}

class FileLoading extends FileState {}

class FileLoaded extends FileState {
  final List<FileModel> files;
  FileLoaded({required this.files});

  @override
  List<Object?> get props => [files];
}

class FileUploadSuccess extends FileState {}

class FileDownloadSuccess extends FileState {
  final String localPath;
  FileDownloadSuccess({required this.localPath});

  @override
  List<Object?> get props => [localPath];
}

class FileDeleteSuccess extends FileState {}

class FileError extends FileState {
  final String message;

  FileError({required this.message});

  @override
  List<Object?> get props => [message];
}

class FileOpening extends FileState {}

class FileOpenSuccess extends FileState {
  final String localPath;

  FileOpenSuccess({required this.localPath});

  @override
  List<Object?> get props => [localPath];
}
