import 'package:filemanager/core/error/error_message.dart';
import 'package:filemanager/feature/file/bloc/file_event.dart';
import 'package:filemanager/feature/file/bloc/file_state.dart';
import 'package:filemanager/feature/file/repo/file_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FileBloc extends Bloc<FileEvent, FileState> {
  final FileRepository repository;

  FileBloc({required this.repository}) : super(FileInitial()) {
    on<GetAllFiles>((event, emit) async {
      try {
        emit(FileLoading());

        final files = await repository.getFiles();

        emit(FileLoaded(files: files));
      } catch (e) {
        emit(FileError(message: ErrorMessage.file(e)));
      }
    });

    on<FileUploadEvent>((event, emit) async {
      try {
        emit(FileLoading());

        await repository.uploadFile(event.file);

        emit(FileUploadSuccess());

        add(GetAllFiles());
      } catch (e) {
        emit(FileError(message: ErrorMessage.file(e)));
      }
    });

    on<FileDeleteEvent>((event, emit) async {
      try {
        emit(FileLoading());

        await repository.deleteFile(event.file);

        emit(FileDeleteSuccess());

        add(GetAllFiles());
      } catch (e) {
        emit(FileError(message: ErrorMessage.file(e)));
      }
    });

    on<FileDownloadEvent>((event, emit) async {
      try {
        emit(FileLoading());

        final localFile = await repository.downloadFile(event.file);

        emit(FileDownloadSuccess(localPath: localFile.path));
        add(GetAllFiles());
      } catch (e) {
        emit(FileError(message: ErrorMessage.file(e)));
      }
    });

    on<FileOpenEvent>((event, emit) async {
      try {
        emit(FileOpening());

        final localFile = await repository.downloadFile(event.file);

        emit(FileOpenSuccess(localPath: localFile.path));
        add(GetAllFiles());
      } catch (e) {
        emit(FileError(message: ErrorMessage.file(e)));
      }
    });
  }
}
