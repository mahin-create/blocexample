import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:filemanager/feature/auth/boc/auth_bloc.dart';
import 'package:filemanager/feature/auth/boc/auth_event.dart';
import 'package:filemanager/feature/auth/screen/login_screen.dart';
import 'package:filemanager/feature/file/bloc/file_bloc.dart';
import 'package:filemanager/feature/file/bloc/file_event.dart';
import 'package:filemanager/feature/file/bloc/file_state.dart';
import 'package:filemanager/feature/file/model/file_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FileBloc>().add(GetAllFiles());
    });
  }

  Future<void> pickFile() async {
    final bloc = context.read<FileBloc>();
    FilePickerResult? result = await FilePicker.pickFiles();

    if (result != null) {
      File file = File(result.files.single.path!);

      bloc.add(FileUploadEvent(file: file));
    }
  }

  Future<bool?> showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete File"),
          content: const Text("Are you sure you want to delete this file?"),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> showLogoutDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('LogOut'),
          content: Text('Are you sure want to logout from the account.'),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.blue),
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Files'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<FileBloc>().add(GetAllFiles());
            },
            icon: Icon(Icons.refresh),
          ),
          SizedBox(width: 5),
          IconButton(
            onPressed: () async {
              final shouldLogout = await showLogoutDialog(context);

              if (!context.mounted) return;

              if (shouldLogout == true) {
                context.read<AuthBloc>().add(SignOutEvent());

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => LoginScreen()),
                );
              }
            },
            icon: Icon(Icons.logout),
          ),
        ],
        backgroundColor: Colors.orange[200],
      ),
      body: BlocConsumer<FileBloc, FileState>(
        listener: (context, state) {
          if (state is FileError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            return;
          }

          if (state is FileUploadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('File uploaded successfully')),
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<FileBloc>().add(GetAllFiles());
            });
          }

          if (state is FileDeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('File Deleted successfully')),
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<FileBloc>().add(GetAllFiles());
            });
          }
        },
        builder: (context, state) {
          if (state is FileLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is FileLoaded) {
            if (state.files.isEmpty) {
              return const Center(child: Text('No Files Uploaded'));
            }
            return ListView.builder(
              itemCount: state.files.length,
              itemBuilder: (context, index) {
                FileModel file = state.files[index];
                return Card(
                  margin: EdgeInsets.all(10),
                  child: ListTile(
                    leading: Icon(Icons.insert_drive_file),
                    title: Text(file.fileName),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            context.read<FileBloc>().add(
                              FileDownloadEvent(file: file),
                            );
                          },
                          icon: Icon(Icons.download),
                        ),
                        SizedBox(width: 10),
                        IconButton(
                          onPressed: () async {
                            final shouldDelete = await showDeleteDialog(
                              context,
                            );
                            if (!context.mounted) return;
                            if (shouldDelete == true) {
                              context.read<FileBloc>().add(
                                FileDeleteEvent(file: file),
                              );
                            }
                          },
                          icon: Icon(Icons.delete, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          if (state is FileError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }
          return const Center(child: Text('Something Went Wrong'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange[200],
        onPressed: pickFile,
        child: Icon(Icons.file_upload_sharp, size: 30, color: Colors.black),
      ),
    );
  }
}
