import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'screener.dart';

// FormPage should be defined separately or within this file
class FormPage extends StatelessWidget {
  const FormPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Welcome")),
      body: const Center(
        child: Text(
          "✅ You are now logged in!",
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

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
  final Uri apiUrl = Uri.parse("http://kyoku.poulastaa.shop:9000/api/v1/auth/authEmail");

  void toggleForm() {
    setState(() => isLogin = !isLogin);
  }Future<void> _loginSignup(BuildContext context) async {
  final email = emailController.text.trim();
  final password = passController.text;
  final confirmPassword = confirmPassController.text;

  try {
    http.Response response;

    if (isLogin) {
      // 🔐 LOGIN REQUEST
      response = await http.post(
        apiUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
    } else {
      // 📝 SIGNUP VALIDATION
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

      // 📝 SIGNUP REQUEST
      response = await http.post(
        apiUrl,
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

      // ⏳ Show loading spinner
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      // 🔄 Polling for verification
      bool isVerified = false;
      String? accessToken;
      String? refreshToken;

      int attempts = 0;
      const maxAttempts = 10;
      const Duration waitBetween = Duration(seconds: 10);

      final verifyUrl = Uri.parse(
        "http://kyoku.poulastaa.shop:9000/api/v1/auth/verifyAuthenticationMail?email=$email",
      );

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

      Navigator.of(context).pop(); // ❌ Close spinner

      if (isVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Email verified. Login Successful.")),
        );

        // TODO: Store tokens securely if needed
        // print("AccessToken: $accessToken");
        // print("RefreshToken: $refreshToken");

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

    // ❌ Handle API errors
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
    Navigator.of(context).pop(); // Close spinner if open
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❗ Error: $e")),
    );
  }
}


  Widget _buildInput(String label, TextEditingController controller, {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey[900],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isLogin ? "Login" : "Signup"),
        actions: [
          TextButton(
            onPressed: toggleForm,
            child: Text(
              isLogin ? "Signup" : "Login",
              style: const TextStyle(color: Colors.white),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!isLogin) _buildInput("First Name", firstNameController),
            if (!isLogin) _buildInput("Middle Name (Optional)", middleNameController),
            if (!isLogin) _buildInput("Last Name", lastNameController),
            _buildInput("Email", emailController),
            _buildInput("Password", passController, obscure: true),
            if (!isLogin) _buildInput("Confirm Password", confirmPassController, obscure: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _loginSignup(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              ),
              child: Text(isLogin ? "Login" : "Signup"),
            )
          ],
        ),
      ),
    );
  }
}
