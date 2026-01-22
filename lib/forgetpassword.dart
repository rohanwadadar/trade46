// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  runApp(const MyApp());
}

final emailController = TextEditingController();
final passController = TextEditingController();
final confirmPassController = TextEditingController();
final firstNameController = TextEditingController();
final middleNameController = TextEditingController();
final lastNameController = TextEditingController();
bool isLogin = true;
final _formKey = GlobalKey<FormState>();

const String baseUrl = 'http://kyoku.poulastaa.shop:9000/api/v1/auth';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.blue,
      ),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  void toggleForm() {
    setState(() => isLogin = !isLogin);
  }

  Future<void> _refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString('refreshToken');
    if (refreshToken == null) return;

    final response = await http.post(
      Uri.parse('$baseUrl/refreshToken'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"refreshToken": refreshToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await prefs.setString('accessToken', data['accessToken']);
      await prefs.setString('refreshToken', data['refreshToken']);
    }
  }

  Future<void> _forgotPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Enter your email to reset password")),
      );
      return;
    }

    final response = await http.get(Uri.parse('$baseUrl/forgotPassword?email=$email'));

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("📧 Password reset link sent!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to send reset link")),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    try {
      final account = await googleSignIn.signIn();
      if (account != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Signed in as ${account.email}")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ScreenerPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Google sign-in error: $e")),
      );
    }
  }

  Future<void> _loginSignup() async {
    final email = emailController.text.trim();
    final password = passController.text;
    final confirmPassword = confirmPassController.text;

    try {
      http.Response response;

      if (isLogin) {
        response = await http.post(
          Uri.parse('$baseUrl/authEmail'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"email": email, "password": password}),
        );
      } else {
        final fullName = '${firstNameController.text} '
            '${middleNameController.text.isNotEmpty ? '${middleNameController.text} ' : ''}'
            '${lastNameController.text}';

        if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty || fullName.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("⚠️ Please fill all fields")),
          );
          return;
        }

        if (password != confirmPassword) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Passwords do not match")),
          );
          return;
        }

        response = await http.post(
          Uri.parse('$baseUrl/authEmail'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "email": email,
            "password": password,
            "username": fullName,
          }),
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("📩 Please check your email to verify your account")),
        );

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );

        bool isVerified = false;
        String? accessToken;
        String? refreshToken;

        int attempts = 0;
        const maxAttempts = 12;
        const Duration waitBetween = Duration(seconds: 10);

        final verifyUrl = Uri.parse('$baseUrl/verifyAuthenticationMail?email=$email');

        while (!isVerified && attempts < maxAttempts) {
          await Future.delayed(waitBetween);
          final verifyResponse = await http.get(verifyUrl);

          if (verifyResponse.statusCode == 200) {
            final data = jsonDecode(verifyResponse.body);
            if (data['state'] == true) {
              accessToken = data['accessToken'];
              refreshToken = data['refreshToken'];
              isVerified = true;
              break;
            }
          }

          attempts++;
        }

        Navigator.of(context).pop();

        if (isVerified) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('accessToken', accessToken ?? '');
          await prefs.setString('refreshToken', refreshToken ?? '');

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Email verified. Login Successful.")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ScreenerPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Email not verified in time. Try again.")),
          );
        }

        return;
      }

      final errorData = jsonDecode(response.body);
      final type = errorData['type'] ?? 'UNKNOWN_ERROR';
      String message;
      switch (type) {
        case 'USER_NOT_FOUND':
          message = "❌ No user found. Try signing up.";
          break;
        case 'EMAIL_ALREADY_IN_USE':
          message = "⚠️ Email already in use. Try logging in.";
          break;
        default:
          message = "❗ Error: $type";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❗ Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isLogin ? 'Welcome Back' : 'Create Account'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TextFormField(
                controller: emailController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Email Address',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),
              TextButton(
                onPressed: _forgotPassword,
                child: const Text('Forgot Password?'),
              ),
              TextButton.icon(
                icon: const Icon(Icons.g_mobiledata),
                label: const Text("Google Sign-In"),
                onPressed: _signInWithGoogle,
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ScreenerPage extends StatelessWidget {
  const ScreenerPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Screener Page")),
      body: const Center(child: Text("You are now logged in!")),
    );
  }
}
