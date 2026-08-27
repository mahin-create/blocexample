import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:filemanager/feature/auth/bloc/auth_bloc.dart';
import 'package:filemanager/feature/auth/bloc/auth_event.dart';
import 'package:filemanager/feature/auth/bloc/auth_state.dart';
import 'package:filemanager/feature/auth/screen/account_screen.dart';
import 'package:filemanager/feature/auth/screen/login_screen.dart';
import 'package:filemanager/feature/file/bloc/file_bloc.dart';
import 'package:filemanager/feature/file/bloc/file_event.dart';
import 'package:filemanager/feature/file/bloc/file_state.dart';
import 'package:filemanager/feature/file/model/file_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';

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

  Future<void> openFile(String filePath) async {
    final result = await OpenFilex.open(filePath);

    debugPrint(result.message);
  }

  Future<void> signOut() async {
    final shouldLogout = await showLogoutDialog(context);

    if (!mounted || shouldLogout != true) return;

    context.read<AuthBloc>().add(SignOutEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Files'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<FileBloc>().add(GetAllFiles());
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 5),
        ],
        backgroundColor: Colors.orange[200],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.orange[200]),
              child: const Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'File Manager',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Account'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () {
                Navigator.pop(context);
                signOut();
              },
            ),
          ],
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitial) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: BlocConsumer<FileBloc, FileState>(
          listener: (context, state) {
            if (state is FileError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
              return;
            }

            if (state is FileUploadSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('File uploaded successfully')),
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                context.read<FileBloc>().add(GetAllFiles());
              });
            }

            if (state is FileOpenSuccess) {
              openFile(state.localPath);
            }

            if (state is FileDownloadSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('File saved for offline use')),
              );
            }

            if (state is FileDeleteSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('File deleted successfully')),
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                context.read<FileBloc>().add(GetAllFiles());
              });
            }
          },
          builder: (context, state) {
            if (state is FileLoading || state is FileOpening) {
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
                      onTap: () {
                        context.read<FileBloc>().add(FileOpenEvent(file: file));
                      },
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
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange[200],
        onPressed: pickFile,
        child: Icon(Icons.file_upload_sharp, size: 30, color: Colors.black),
      ),
    );
  }
}
