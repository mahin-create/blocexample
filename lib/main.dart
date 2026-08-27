import 'package:filemanager/feature/auth/bloc/auth_bloc.dart';
import 'package:filemanager/feature/auth/repo/auth_repository.dart';
import 'package:filemanager/feature/auth/screen/splash_screen.dart';
import 'package:filemanager/feature/auth/services/supabase_service.dart';
import 'package:filemanager/feature/file/bloc/file_bloc.dart';
import 'package:filemanager/feature/file/repo/file_repository.dart';
import 'package:filemanager/feature/file/service/supabase_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lvrkyyhsnuuexupmkhrw.supabase.co',
    publishableKey: 'sb_publishable_dxBOfxYnYbPZCc8HldH9UQ_k5Q3HcT-',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(AuthRepository(AppSupabaseService())),
        ),
        BlocProvider(
          create: (_) => FileBloc(
            repository: FileRepository(
              storageService: SupabaseStorageService(),
            ),
          ),
        ),
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      ),
    );
  }
}
