import 'package:filemanager/feature/auth/bloc/auth_bloc.dart';
import 'package:filemanager/feature/auth/bloc/auth_event.dart';
import 'package:filemanager/feature/auth/bloc/auth_state.dart';
import 'package:filemanager/feature/auth/screen/forgot_password_screen.dart';
import 'package:filemanager/feature/auth/screen/signup_screen.dart';
import 'package:filemanager/feature/file/bloc/file_bloc.dart';
import 'package:filemanager/feature/file/repo/file_repository.dart';
import 'package:filemanager/feature/file/screen/home_screen.dart';
import 'package:filemanager/feature/file/service/supabase_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  String? emailErrorText;
  String? passwordErrorText;

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: Colors.black, width: 2.0),
  );

  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: Colors.red, width: 2.0),
  );

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isValidate() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() {
      emailErrorText = email.isEmpty ? 'Please enter your email' : null;
      passwordErrorText = password.isEmpty
          ? 'Please enter your password'
          : null;
    });

    return emailErrorText == null && passwordErrorText == null;
  }

  void login() {
    if (!isValidate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthBloc>().add(
      LoginEvent(emailController.text.trim(), passwordController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login'),
        centerTitle: true,
        backgroundColor: Colors.orange[200],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (_) => FileBloc(
                    repository: FileRepository(
                      storageService: SupabaseStorageService(),
                    ),
                  ),
                  child: const HomeScreen(),
                ),
              ),
            );
          }
          if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (BuildContext context, AuthState state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    prefixIcon: Icon(Icons.email),
                    focusedBorder: border,
                    enabledBorder: border,
                    errorText: emailErrorText,
                    errorBorder: errorBorder,
                    focusedErrorBorder: errorBorder,
                    errorStyle: TextStyle(color: Colors.red),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    hintText: 'Enter the password',
                    prefixIcon: Icon(Icons.password),
                    focusedBorder: border,
                    enabledBorder: border,
                    errorText: passwordErrorText,
                    errorBorder: errorBorder,
                    focusedErrorBorder: errorBorder,
                    errorStyle: TextStyle(color: Colors.red),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: obscurePassword
                          ? Icon(Icons.visibility_off)
                          : Icon(Icons.visibility),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentGeometry.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Forgot Password',
                      style: TextStyle(decoration: TextDecoration.underline),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                TextButton(
                  onPressed: login,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.orange[200],
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(10),
                    ),
                  ),
                  child: Text('Login'),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: .center,
                  children: [
                    Text("Don't have an account"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'SignUp',
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
