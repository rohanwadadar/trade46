
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'form3.dart';
import 'token_storage_service.dart'; // Import the token storage service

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
  final Uri apiUrl =
      Uri.parse("http://kyoku.poulastaa.shop:8080/api/v1/auth/email/signup");
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }
// Check if user is already logged in
  Future<void> _checkLoginStatus() async {
    final isLoggedIn = await TokenStorageService.isLoggedIn();
    if (isLoggedIn) {
      // User is already logged in, navigate to KYC form
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const KycForm()),
      );
    }
  }

  void toggleForm() {
    setState(() => isLogin = !isLogin);
  }

  Future<void> _loginSignup() async {
    final email = emailController.text.trim();
    final password = passController.text;
    final confirmPassword = confirmPassController.text;

    if (!isLogin && (email.isEmpty || password.isEmpty || confirmPassword.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields")),
      );
      return;
    }

    if (!isLogin && password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Passwords do not match")),
      );
      return;
    }

    try {
      http.Response response;

      // Start loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      if (isLogin) {
        // Login API call
        final loginUrl = Uri.parse("http://kyoku.poulastaa.shop:8080/api/v1/auth/email/login");
        response = await http.post(
          loginUrl,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"email": email, "password": password}),
        );
      } else {
        // Signup API call
        final fullName = '${firstNameController.text} '
            '${middleNameController.text.isNotEmpty ? '${middleNameController.text} ' : ''}'
            '${lastNameController.text}';

        final signupUrl = Uri.parse("http://kyoku.poulastaa.shop:8080/api/v1/auth/email/signup");
        response = await http.post(
          signupUrl,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "email": email,
            "password": password,
            "username": fullName.trim(),
          }),
        );
      }

      // Parse and print the response
      final data = jsonDecode(response.body);
      debugPrint("Response: ${response.statusCode} => $data");

      // Handle success case (status == "SUCCESS")
      if (data['status'] == "SUCCESS") {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isLogin
                ? "📩 Please wait while we verify your account"
                : "📩 Signup successful. Verify your email."),
          ),
        );

        // Start polling for email verification
        final verifyUrl = Uri.parse(
          "http://kyoku.poulastaa.shop:8080/api/v1/auth/verifyAuthenticationMail?email=$email",
        );

        bool isVerified = false;
        String? accessToken;
        String? refreshToken;

        const maxAttempts = 75;
        const Duration waitBetween = Duration(seconds: 4);

        for (int attempt = 0; attempt < maxAttempts; attempt++) {
          await Future.delayed(waitBetween);
          
          try {
            final verifyResponse = await http.get(verifyUrl);
            debugPrint("Polling #$attempt: ${verifyResponse.statusCode} => ${verifyResponse.body}");

            if (verifyResponse.statusCode == 200) {
              final result = jsonDecode(verifyResponse.body);

              // Check if the response indicates successful verification
              if (result['state'] == true) {
                // Extract tokens from the response
                accessToken = result['accessToken'];
                refreshToken = result['refreshToken'];
                
                isVerified = true;
                break;
              }
            }
          } catch (e) {
            debugPrint("Polling attempt $attempt failed: $e");
            // Continue polling even if one request fails
          }
        }

        if (Navigator.of(context).canPop()) Navigator.of(context).pop(); // Close loading

        if (isVerified) {
          // If tokens are available, save them
          if (accessToken != null && refreshToken != null) {
            await TokenStorageService.saveTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
              userEmail: email,
            );
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Email verified. Login successful!")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const KycForm()),
          );
          return;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("❌ Email not verified in time. Try again.")),
          );
          return;
        }
      }

      // If not SUCCESS, show error
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();

      final type = data['status'] ?? 'UNKNOWN_ERROR';
      String message;
      switch (type) {
        case 'USER_NOT_FOUND':
          message = "❌ No user found. Try signing up.";
          break;
        case 'EMAIL_ALREADY_IN_USE':
          message = "⚠️ Email already in use. Try logging in.";
          break;
        case 'INVALID_CREDENTIALS':
          message = "❌ Invalid email or password.";
          break;
        default:
          message = "❗ Error: $type";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
      debugPrint("Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❗ Error: $e")),
      );
    }
  }

  // Logout function
  Future<void> _logout() async {
    await TokenStorageService.clearTokens();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Logged out successfully")),
    );
    // Reset form
    setState(() {
      isLogin = true;
      emailController.clear();
      passController.clear();
      confirmPassController.clear();
      firstNameController.clear();
      middleNameController.clear();
      lastNameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isLogin ? 'Welcome Back' : 'Create Account'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Add logout button if user is logged in
          FutureBuilder<bool>(
            future: TokenStorageService.isLoggedIn(),
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                  tooltip: 'Logout',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isLogin) ...[
                    TextFormField(
                      controller: firstNameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'First Name *',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'First name is required'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: middleNameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Middle Name (Optional)',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: lastNameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Last Name *',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Last name is required'
                          : null,
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: emailController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Email Address',
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return 'Email is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passController,
                    obscureText: !_passwordVisible,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      hintStyle: const TextStyle(color: Colors.grey),
                      suffixIcon: IconButton(
                        icon: Icon(_passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () {
                          setState(() => _passwordVisible = !_passwordVisible);
                        },
                      ),
                    ),
                    validator: (value) => value == null || value.length < 6
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                  if (!isLogin) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmPassController,
                      obscureText: !_confirmPasswordVisible,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        hintStyle: const TextStyle(color: Colors.grey),
                        suffixIcon: IconButton(
                          icon: Icon(_confirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () {
                            setState(() => _confirmPasswordVisible =
                                !_confirmPasswordVisible);
                          },
                        ),
                      ),
                      validator: (value) => value != passController.text
                          ? 'Passwords do not match'
                          : null,
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          _loginSignup();
                        }
                      },
                      child: Text(isLogin ? 'Login' : 'Sign Up'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: toggleForm,
                    child: Text(
                      isLogin
                          ? "Don't have an account? Sign up"
                          : "Already have an account? Log in",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  if (isLogin)
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  "🔐 Forgot Password functionality not implemented")),
                        );
                      },
                      child: const Text('Forgot Password?'),
                    ),
                  const Divider(height: 32, color: Colors.white24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text("🔒 Google Sign-In not implemented yet"),
                          ),
                        );
                      },
                      icon:
                          const Icon(Icons.account_circle, color: Colors.white),
                      label: const Text("Sign in with Google"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF333333),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
