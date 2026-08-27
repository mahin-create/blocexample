import 'package:filemanager/feature/auth/bloc/auth_bloc.dart';
import 'package:filemanager/feature/auth/bloc/auth_event.dart';
import 'package:filemanager/feature/auth/bloc/auth_state.dart';
import 'package:filemanager/feature/file/bloc/file_bloc.dart';
import 'package:filemanager/feature/file/repo/file_repository.dart';
import 'package:filemanager/feature/file/screen/home_screen.dart';
import 'package:filemanager/feature/file/service/supabase_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: Colors.black, width: 2.0),
  );

  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: Colors.red, width: 2.0),
  );

  String? errorNametext;
  String? errorPhoneNumbertext;
  String? errorEmailtext;
  String? errorPasswordtext;

  bool obscurePassword1 = true;

  Widget textField(
    TextEditingController controller,
    String hinttext,
    IconData icon,
    String? errorText,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hinttext,
        prefixIcon: Icon(icon),
        errorBorder: errorBorder,
        focusedBorder: border,
        enabledBorder: border,
        focusedErrorBorder: errorBorder,
        errorText: errorText,
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneNumberController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isValidate() {
    final name = nameController.text.trim();
    final phoneNumber = phoneNumberController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() {
      errorNametext = name.isEmpty ? 'Please enter the name' : null;
      errorPhoneNumbertext = phoneNumber.isEmpty
          ? 'Please enter the phone number'
          : null;
      errorEmailtext = email.isEmpty ? 'Please enter the email' : null;
      errorPasswordtext = password.isEmpty ? 'Please enter the password' : null;
    });

    return errorNametext == null &&
        errorPhoneNumbertext == null &&
        errorEmailtext == null &&
        errorPasswordtext == null;
  }

  void signUp() {
    if (!isValidate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthBloc>().add(
      SignUpEvent(
        nameController.text.trim(),
        phoneNumberController.text.trim(),
        emailController.text.trim(),
        passwordController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SignUp'),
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
              children: [
                textField(
                  nameController,
                  'Enter the name',
                  Icons.person,
                  errorNametext,
                ),
                SizedBox(height: 10),
                textField(
                  phoneNumberController,
                  'Enter the phone number',
                  Icons.phone,
                  errorPhoneNumbertext,
                ),
                SizedBox(height: 10),
                textField(
                  emailController,
                  'Enter the email',
                  Icons.email,
                  errorEmailtext,
                ),
                SizedBox(height: 10),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword1,
                  decoration: InputDecoration(
                    hintText: 'Enter the password',
                    prefixIcon: Icon(Icons.password),
                    focusedBorder: border,
                    enabledBorder: border,
                    errorText: errorPasswordtext,
                    errorBorder: errorBorder,
                    focusedErrorBorder: errorBorder,
                    errorStyle: TextStyle(color: Colors.red),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword1 = !obscurePassword1;
                        });
                      },
                      icon: obscurePassword1
                          ? Icon(Icons.visibility_off)
                          : Icon(Icons.visibility),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextButton(
                  onPressed: signUp,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.orange[200],
                    foregroundColor: Colors.black,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(10),
                    ),
                  ),
                  child: Text('Sign Up'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
