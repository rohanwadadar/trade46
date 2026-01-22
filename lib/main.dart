// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'form3.dart';
// void main() {
//   runApp(const MyApp());
// }

// final emailController = TextEditingController();
// final passController = TextEditingController();
// final confirmPassController = TextEditingController();
// final firstNameController = TextEditingController();
// final middleNameController = TextEditingController();
// final lastNameController = TextEditingController();
// bool isLogin = true;
// final _formKey = GlobalKey<FormState>();

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Auth App',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: const Color(0xFF121212),
//         primaryColor: Colors.blue,
//       ),
//       home: const AuthPage(),
//     );
//   }
// }

// class AuthPage extends StatefulWidget {
//   const AuthPage({super.key});

//   @override
//   State<AuthPage> createState() => _AuthPageState();
// }

// class _AuthPageState extends State<AuthPage> {
//   final Uri apiUrl = Uri.parse("http://kyoku.poulastaa.shop:8080/api/v1/auth/email/signup");
//   bool _passwordVisible = false;
//   bool _confirmPasswordVisible = false;

//   void toggleForm() {
//     setState(() => isLogin = !isLogin);
//   }

//   Future<void> _loginSignup() async {
//     final email = emailController.text.trim();
//     final password = passController.text;
//     final confirmPassword = confirmPassController.text;

//     try {
//       http.Response response;

//       if (isLogin) {
//         response = await http.post(
//           apiUrl,
//           headers: {"Content-Type": "application/json"},
//           body: jsonEncode({"email": email, "password": password}),
//         );
//       } else {
//         final fullName = '${firstNameController.text} '
//             '${middleNameController.text.isNotEmpty ? '${middleNameController.text} ' : ''}'
//             '${lastNameController.text}';

//         if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty || fullName.trim().isEmpty) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("⚠️ Please fill all fields")),
//           );
//           return;
//         }

//         if (password != confirmPassword) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("❌ Passwords do not match")),
//           );
//           return;
//         }

//         response = await http.post(
//           apiUrl,
//           headers: {"Content-Type": "application/json"},
//           body: jsonEncode({
//             "email": email,
//             "password": password,
//             "username": fullName,
//           }),
//         );
//       }

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("📩 Please check your email to verify your account")),
//         );

//         showDialog(
//           context: context,
//           barrierDismissible: false,
//           builder: (_) => const Center(child: CircularProgressIndicator()),
//         );

//         bool isVerified = false;
//         String? accessToken;
//         String? refreshToken;

//         int attempts = 0;
//         const maxAttempts = 10;
//         const Duration waitBetween = Duration(seconds: 10);

//         final verifyUrl = Uri.parse(
//           "http://kyoku.poulastaa.shop:8080/api/v1/auth/verifyAuthenticationMail?email=$email",
//         );

//         while (!isVerified && attempts < maxAttempts) {
//           await Future.delayed(waitBetween);
//           final verifyResponse = await http.get(verifyUrl);

//           if (verifyResponse.statusCode == 200) {
//             final data = jsonDecode(verifyResponse.body);

//             if (data['state'] == true) {
//               accessToken = data['accessToken'];
//               refreshToken = data['refreshToken'];
//               isVerified = true;
//               break;
//             }
//           }

//           attempts++;
//         }

//         Navigator.of(context).pop();

//         if (isVerified) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("✅ Email verified. Login Successful.")),
//           );

//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) =>  KycForm()),
//           );
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("❌ Email not verified in time. Try again.")),
//           );
//         }

//         return;
//       }

//       final errorData = jsonDecode(response.body);
//       final type = errorData['type'] ?? 'UNKNOWN_ERROR';
//       String message;
//       switch (type) {
//         case 'USER_NOT_FOUND':
//           message = "❌ No user found. Try signing up.";
//           break;
//         case 'EMAIL_ALREADY_IN_USE':
//           message = "⚠️ Email already in use. Try logging in.";
//           break;
//         default:
//           message = "❗ Error: $type";
//       }
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message)),
//       );
//     } catch (e) {
//       Navigator.of(context).pop();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("❗ Error: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(isLogin ? 'Welcome Back' : 'Create Account'),
//         centerTitle: true,
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 400),
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: const Color(0xFF1E1E1E),
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.4),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (!isLogin) ...[
//                     TextFormField(
//                       controller: firstNameController,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: const InputDecoration(
//                         hintText: 'First Name *',
//                         hintStyle: TextStyle(color: Colors.grey),
//                       ),
//                       validator: (value) => value == null || value.isEmpty ? 'First name is required' : null,
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: middleNameController,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: const InputDecoration(
//                         hintText: 'Middle Name (Optional)',
//                         hintStyle: TextStyle(color: Colors.grey),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: lastNameController,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: const InputDecoration(
//                         hintText: 'Last Name *',
//                         hintStyle: TextStyle(color: Colors.grey),
//                       ),
//                       validator: (value) => value == null || value.isEmpty ? 'Last name is required' : null,
//                     ),
//                     const SizedBox(height: 16),
//                   ],
//                   TextFormField(
//                     controller: emailController,
//                     style: const TextStyle(color: Colors.white),
//                     keyboardType: TextInputType.emailAddress,
//                     decoration: const InputDecoration(
//                       hintText: 'Email Address',
//                       hintStyle: TextStyle(color: Colors.grey),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) return 'Email is required';
//                   //    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}\$').hasMatch(value)) return 'Enter a valid email';
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: passController,
//                     obscureText: !_passwordVisible,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: InputDecoration(
//                       hintText: 'Password',
//                       hintStyle: const TextStyle(color: Colors.grey),
//                       suffixIcon: IconButton(
//                         icon: Icon(_passwordVisible ? Icons.visibility : Icons.visibility_off),
//                         onPressed: () {
//                           setState(() => _passwordVisible = !_passwordVisible);
//                         },
//                       ),
//                     ),
//                     validator: (value) => value == null || value.length < 6 ? 'Password must be at least 6 characters' : null,
//                   ),
//                   if (!isLogin) ...[
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: confirmPassController,
//                       obscureText: !_confirmPasswordVisible,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: InputDecoration(
//                         hintText: 'Confirm Password',
//                         hintStyle: const TextStyle(color: Colors.grey),
//                         suffixIcon: IconButton(
//                           icon: Icon(_confirmPasswordVisible ? Icons.visibility : Icons.visibility_off),
//                           onPressed: () {
//                             setState(() => _confirmPasswordVisible = !_confirmPasswordVisible);
//                           },
//                         ),
//                       ),
//                       validator: (value) => value != passController.text ? 'Passwords do not match' : null,
//                     ),
//                   ],
//                   const SizedBox(height: 24),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         if (_formKey.currentState!.validate()) {
//                           _loginSignup();
//                         }
//                       },
//                       child: Text(isLogin ? 'Login' : 'Sign Up'),
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   TextButton(
//                     onPressed: toggleForm,
//                     child: Text(
//                       isLogin ? "Don't have an account? Sign up" : "Already have an account? Log in",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ),
//                   if (isLogin)
//                     TextButton(
//                       onPressed: () {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("🔐 Forgot Password functionality not implemented")),
//                         );
//                       },
//                       child: const Text('Forgot Password?'),
//                     ),
//                   const Divider(height: 32, color: Colors.white24),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: () {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text("🔒 Google Sign-In not implemented yet"),
//                           ),
//                         );
//                       },
//                       icon: const Icon(Icons.account_circle, color: Colors.white),
//                       label: const Text("Sign in with Google"),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF333333),
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // class ScreenerPage extends StatelessWidget {
// //   const ScreenerPage({super.key});
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Screener Page")),
// //       body: const Center(child: Text("You are now logged in!")),
// //     );
// //   }
// // // }

// // // // form

// // // Import necessary packages
// // import 'dart:async';
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;

// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: KycForm(),
// //   ));
// // }

// // // Replace with your base URL and token
// // const String baseUrl = "http://kyoku.poulastaa.shop:9002";
// // const String bearerToken = "YOUR_JWT_TOKEN_HERE";

// // class KycForm extends StatefulWidget {
// //   const KycForm({super.key});

// //   @override
// //   State<KycForm> createState() => _KycFormState();
// // }

// // class _KycFormState extends State<KycForm> {
// //   final _formKey = GlobalKey<FormState>();

// //   // Controllers for text fields
// //   final phoneController = TextEditingController();
// //   final identityNumberController = TextEditingController();

// //   // Dropdown selected values
// //   int? phoneTypeId;
// //   int? occupationTypeId;
// //   int? sourceOfFundTypeId;
// //   int? investmentExperienceTypeId;
// //   int? productTypeId;
// //   int? tradingFrequencyTypeId;
// //   int? investmentObjectiveTypeId;
// //   int? genderTypeId;
// //   int? incomeRangeTypeId;
// //   int? maritalStatusTypeId;
// //   int? addressTypeId1;
// //   int? addressTypeId2;
// //   int? citizenShipId;
// //   int? identityTypeId;

// //   // Date of Birth
// //   DateTime? selectedDOB;

// //   // Static data from API
// //   Map<String, List<dynamic>> staticData = {};
// //   bool isLoading = true;
// //   String responseMessage = '';

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchStaticData();
// //   }

// //   Future<void> fetchStaticData() async {
// //     setState(() => isLoading = true);
// //     try {
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
// //         headers: {'Authorization': 'Bearer $bearerToken'},
// //       ).timeout(const Duration(seconds: 20));
// // print('StaticKYC API response: ${response.statusCode}');
// // print('Response body: ${response.body}');

// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         setState(() {
// //           staticData = {
// //             'gender': data['genderList'],
// //             'incomeRange': data['incomeRangeList'],
// //             'maritalStatus': data['maritalStatusList'],
// //             'phoneType': data['phoneTypeList'],
// //             'occupation': data['occupationList'],
// //             'sourceOfFund': data['sourceOfIncomeTypeList'],
// //             'investmentExperience': data['investmentExperienceTypeList'],
// //             'investmentObjective': data['investmentObjectiveTypeList'],
// //             'productType': data['productTypeList'],
// //             'tradingFrequency': data['tradingFrequencyList'],
// //             'identityType': data['identificationTypeList'],
// //             'citizenShip': data['citizenShipList'],
// //             'addressType': data['addressTypeList'],
// //           };
// //           isLoading = false;
// //         });
// //       } else {
// //         handleErrorResponse(response);
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }
// //     setState(() => isLoading = false);
// //   }

// //   Future<void> submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;

// //     setState(() => isLoading = true);

// //     final body = {
// //       "phone": {
// //         "phoneTypeId": phoneTypeId,
// //         "phoneNumber": phoneController.text,
// //       },
// //       "userInfo": {
// //         "occupationType": {"typeId": occupationTypeId},
// //         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
// //         "investmentExperienceTypeId": investmentExperienceTypeId,
// //         "productTypeId": productTypeId,
// //         "tradingFrequencyTypeId": tradingFrequencyTypeId,
// //         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
// //         "bDate": selectedDOB?.millisecondsSinceEpoch,
// //         "genderTypeId": genderTypeId,
// //         "incomeRangeTypeId": incomeRangeTypeId,
// //         "maritalStatusTypeId": maritalStatusTypeId,
// //       },
// //       "address": [
// //         {
// //           "typeId": addressTypeId1,
// //           "citizenShipId": citizenShipId,
// //           "houseNumber": "123",
// //           "street": "Main St",
// //           "city": "Kolkata",
// //           "zipCode": 122334,
// //           "state": "West Bengal",
// //           "country": "India",
// //         },
// //         {
// //           "typeId": addressTypeId2,
// //           "citizenShipId": citizenShipId,
// //           "houseNumber": "123",
// //           "street": "Main St",
// //           "city": "Kolkata",
// //           "zipCode": 122334,
// //           "state": "West Bengal",
// //           "country": "India",
// //         }
// //       ],
// //       "identity": {
// //         "typeId": identityTypeId,
// //         "number": identityNumberController.text,
// //       }
// //     };

// //     try {
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
// //         headers: {
// //           'Authorization': 'Bearer $bearerToken',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode(body),
// //       ).timeout(const Duration(seconds: 20));

// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         showSnackbar('✅ KYC Submitted Successfully');
// //         setState(() => responseMessage = 'Success! ${response.body}');
// //       } else {
// //         handleErrorResponse(response);
// //         setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }

// //     setState(() => isLoading = false);
// //   }

// //   void handleErrorResponse(http.Response response) {
// //     showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}');
// //   }

// //   void showSnackbar(String message) {
// //   WidgetsBinding.instance.addPostFrameCallback((_) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
// //     );
// //   });
// // }

// //   Widget buildDropdown({
// //     required String label,
// //     required List items,
// //     required int? selectedValue,
// //     required Function(int?) onChanged,
// //   }) {
// //     if (items.isEmpty) {
// //       return Text('No options for $label available', style: const TextStyle(color: Colors.red));
// //     }

// //     return DropdownButtonFormField<int>(
// //       decoration: InputDecoration(
// //         labelText: label,
// //         border: const OutlineInputBorder(),
// //       ),
// //       value: selectedValue,
// //       items: items.map<DropdownMenuItem<int>>((item) {
// //         final id = item['id'];
// //         final name = item['type'];
// //         return DropdownMenuItem<int>(
// //           value: id,
// //           child: Text(name),
// //         );
// //       }).toList(),
// //       onChanged: onChanged,
// //       validator: (value) => value == null ? 'Please select $label' : null,
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return isLoading
// //         ? const Center(child: CircularProgressIndicator())
// //         : Scaffold(
// //             appBar: AppBar(
// //               title: const Text('KYC Form'),
// //               backgroundColor: Colors.green,
// //             ),
// //             body: SingleChildScrollView(
// //               padding: const EdgeInsets.all(16),
// //               child: Form(
// //                 key: _formKey,
// //                 child: Column(
// //                   children: [
// //                     buildDropdown(
// //                       label: 'Phone Type',
// //                       items: staticData['phoneType'] ?? [],
// //                       selectedValue: phoneTypeId,
// //                       onChanged: (v) => setState(() => phoneTypeId = v),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     buildDropdown(
// //                       label: 'Occupation',
// //                       items: staticData['occupation'] ?? [],
// //                       selectedValue: occupationTypeId,
// //                       onChanged: (v) => setState(() => occupationTypeId = v),
// //                     ),
// //                     const SizedBox(height: 10),
// //                     // Add more dropdowns following same pattern
// //                     ElevatedButton(
// //                       onPressed: isLoading ? null : submitForm,
// //                       style: ElevatedButton.styleFrom(
// //                         minimumSize: const Size(double.infinity, 50),
// //                         backgroundColor: Colors.green,
// //                       ),
// //                       child: isLoading
// //                           ? const CircularProgressIndicator(color: Colors.white)
// //                           : const Text('Submit KYC'),
// //                     ),
// //                     const SizedBox(height: 20),
// //                     if (responseMessage.isNotEmpty)
// //                       SelectableText(
// //                         responseMessage,
// //                         style: const TextStyle(color: Colors.blueGrey),
// //                       ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           );
// //   }
// // }

// // //final
// // //original part2 runnbale but in beta

// // import 'dart:async';
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;

// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: KycForm(),
// //   ));
// // }

// // const String baseUrl = "http://kyoku.poulastaa.shop:8080";
// // const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJBVVRIX0FDQ0VTUyIsImlzcyI6ImF1dGgtbWljcm9zZXJ2aWNlIiwiYXVkIjpbImF1dGhvcml6ZWQtbWljcm9zZXJ2aWNlIl0sIkFDQ0VTU19UT0tFTl9LRVkiOiJ7XCJlbWFpbFwiOlwicG91bGFzdGFhZGFzMkBnbWFpbC5jb21cIixcInR5cGVcIjpcIkVNQUlMXCJ9IiwiaWF0IjoxNzUzMjkyNDUyLCJleHAiOjE3NTQxNTY0NTJ9.f5e4xLnMwQe1eygGVbEYgggvid5nqAF_AC8Sd3iLnD4";

// // class KycForm extends StatefulWidget {
// //   const KycForm({super.key});

// //   @override
// //   State<KycForm> createState() => _KycFormState();
// // }

// // class _KycFormState extends State<KycForm> {
// //   final _formKey = GlobalKey<FormState>();

// //   // Controllers for text fields
// //   final TextEditingController phoneController = TextEditingController();
// //   final TextEditingController identityNumberController = TextEditingController();
// //   final TextEditingController houseNumber1Controller = TextEditingController();
// //   final TextEditingController street1Controller = TextEditingController();
// //   final TextEditingController city1Controller = TextEditingController();
// //   final TextEditingController zipCode1Controller = TextEditingController();
// //   final TextEditingController state1Controller = TextEditingController();
// //   final TextEditingController country1Controller = TextEditingController();
// //   final TextEditingController houseNumber2Controller = TextEditingController();
// //   final TextEditingController street2Controller = TextEditingController();
// //   final TextEditingController city2Controller = TextEditingController();
// //   final TextEditingController zipCode2Controller = TextEditingController();
// //   final TextEditingController state2Controller = TextEditingController();
// //   final TextEditingController country2Controller = TextEditingController();
// //   final TextEditingController dobController = TextEditingController();

// //   // Date of Birth
// //   DateTime? selectedDOB;

// //   // Dropdown selected values (IDs from static data)
// //   int? phoneTypeId;
// //   int? occupationTypeId;
// //   int? sourceOfFundTypeId;
// //   int? investmentExperienceTypeId;
// //   int? productTypeId;
// //   int? tradingFrequencyTypeId;
// //   int? investmentObjectiveTypeId;
// //   int? genderTypeId;
// //   int? incomeRangeTypeId;
// //   int? maritalStatusTypeId;
// //   int? addressTypeId1;
// //   int? addressTypeId2;
// //   int? citizenShipId1;
// //   int? citizenShipId2;
// //   int? identityTypeId;

// //   // Static data from API
// //   Map<String, List<dynamic>> staticData = {};
// //   bool isLoading = true;
// //   String responseMessage = '';

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchStaticData();
// //     // Set default address values
// //     houseNumber1Controller.text = "123";
// //     street1Controller.text = "Main St";
// //     city1Controller.text = "Kolkata";
// //     zipCode1Controller.text = "122334";
// //     state1Controller.text = "West Bengal";
// //     country1Controller.text = "India";
// //     houseNumber2Controller.text = "123";
// //     street2Controller.text = "Main St";
// //     city2Controller.text = "Kolkata";
// //     zipCode2Controller.text = "122334";
// //     state2Controller.text = "West Bengal";
// //     country2Controller.text = "India";
// //   }

// //   Future<void> fetchStaticData() async {
// //     setState(() => isLoading = true);
// //     try {
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
// //        headers: {'Authorization': 'Bearer $bearerToken'}, // if needed
// //       ).timeout(const Duration(seconds: 20));
// // print(response.body);
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         setState(() {
// //           staticData = {
// //             'gender': data['genderList'] ?? [],
// //             'incomeRange': data['incomeRangeList'] ?? [],
// //             'maritalStatus': data['maritalStatusList'] ?? [],
// //             'phoneType': data['phoneTypeList'] ?? [],
// //             'occupation': data['occupationList'] ?? [],
// //             'sourceOfFund': data['sourceOfIncomeTypeList'] ?? [],
// //             'investmentExperience': data['investmentExperienceTypeList'] ?? [],
// //             'investmentObjective': data['investmentObjectiveTypeList'] ?? [],
// //             'productType': data['productTypeList'] ?? [],
// //             'tradingFrequency': data['tradingFrequencyList'] ?? [],
// //             'identityType': data['identificationTypeList'] ?? [],
// //             'citizenShip': data['citizenShipList'] ?? [],
// //             'addressType': data['addressTypeList'] ?? [],
// //           };
// //           isLoading = false;
// //         });
// //       } else {
// //         handleErrorResponse(response);
// //         setState(() => isLoading = false);
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //       setState(() => isLoading = false);
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //       setState(() => isLoading = false);
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //       setState(() => isLoading = false);
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   Future<void> submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;

// //     setState(() => isLoading = true);
// // print("called");
// // print("called");
// // print("called");
// // print("called");
// // print("called");
// //     final payload = {
// //       "phone": {
// //         "phoneTypeId": phoneTypeId,
// //         "phoneNumber": phoneController.text,
// //       },
// //       "userInfo": {
// //         "occupationType": {"typeId": occupationTypeId},
// //         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
// //         "investmentExperienceTypeId": investmentExperienceTypeId,
// //         "productTypeId": productTypeId,
// //         "tradingFrequencyTypeId": tradingFrequencyTypeId,
// //         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
// //         "bDate": selectedDOB?.millisecondsSinceEpoch,
// //         "genderTypeId": genderTypeId,
// //         "incomeRangeTypeId": incomeRangeTypeId,
// //         "maritalStatusTypeId": maritalStatusTypeId,
// //       },
// //       "address": [
// //         {
// //           "typeId": addressTypeId1,
// //           "citizenShipId": citizenShipId1,
// //           "houseNumber": houseNumber1Controller.text,
// //           "street": street1Controller.text,
// //           "city": city1Controller.text,
// //           "zipCode": int.tryParse(zipCode1Controller.text) ?? 0,
// //           "state": state1Controller.text,
// //           "country": country1Controller.text,
// //         },
// //         {
// //           "typeId": addressTypeId2,
// //           "citizenShipId": citizenShipId2,
// //           "houseNumber": houseNumber2Controller.text,
// //           "street": street2Controller.text,
// //           "city": city2Controller.text,
// //           "zipCode": int.tryParse(zipCode2Controller.text) ?? 0,
// //           "state": state2Controller.text,
// //           "country": country2Controller.text,
// //         }
// //       ],
// //       "identity": {
// //         "typeId": identityTypeId,
// //         "number": identityNumberController.text,
// //       }
// //     };

// //     try {
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
// //         headers: {
// //           'Authorization': 'Bearer $bearerToken',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode(payload),
// //       ).timeout(const Duration(seconds: 20));

// //   print(response.body);
// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         showSnackbar('✅ KYC Submitted Successfully');
// //         setState(() => responseMessage = 'Success! ${response.body}');
// //       } else {
// //         handleErrorResponse(response);
// //         setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }

// //     setState(() => isLoading = false);
// //   }

// //   void handleErrorResponse(http.Response response) {
// //     showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}');
// //   }

// //   void showSnackbar(String message) {
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
// //       );
// //     });
// //   }

// //   // UI styling methods (dark theme style)
// //   Widget buildTextField({
// //     required String label,
// //     required TextEditingController controller,
// //     bool isRequired = true,
// //     TextInputType keyboardType = TextInputType.text,
// //   }) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: TextFormField(
// //         controller: controller,
// //         style: const TextStyle(color: Colors.white),
// //         keyboardType: keyboardType,
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         validator: isRequired
// //             ? (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null
// //             : null,
// //       ),
// //     );
// //   }

// //   Widget buildDropdownField({
// //     required String label,
// //     required List<dynamic> items,
// //     required int? selectedValue,
// //     required Function(int?) onChanged,
// //   }) {
// //     if (items.isEmpty) {
// //       return Padding(
// //         padding: const EdgeInsets.symmetric(vertical: 8),
// //         child: Text('No options for $label available', style: const TextStyle(color: Colors.red)),
// //       );
// //     }
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: DropdownButtonFormField<int>(
// //         value: selectedValue,
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         dropdownColor: const Color(0xFF2A2A2A),
// //         style: const TextStyle(color: Colors.white),
// //         icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
// //         items: items.map<DropdownMenuItem<int>>((item) {
// //           final id = item['id'];
// //           final name = item['type'];
// //           return DropdownMenuItem<int>(
// //             value: id,
// //             child: Text(
// //               name,
// //               style: const TextStyle(color: Colors.white),
// //             ),
// //           );
// //         }).toList(),
// //         onChanged: onChanged,
// //         validator: (value) => value == null ? 'Please select $label' : null,
// //       ),
// //     );
// //   }

// //   Future<void> _pickDate() async {
// //     final DateTime now = DateTime.now();
// //     final DateTime? picked = await showDatePicker(
// //       context: context,
// //       initialDate: selectedDOB ?? DateTime(1990),
// //       firstDate: DateTime(1900),
// //       lastDate: now,
// //       builder: (context, child) {
// //         return Theme(
// //           data: Theme.of(context).copyWith(
// //             colorScheme: const ColorScheme.dark(
// //               primary: Colors.blueAccent,
// //               onPrimary: Colors.white,
// //               surface: Color(0xFF1E1E1E),
// //               onSurface: Colors.white,
// //             ),
// //             dialogBackgroundColor: const Color(0xFF121212),
// //           ),
// //           child: child!,
// //         );
// //       },
// //     );
// //     if (picked != null) {
// //       setState(() {
// //         selectedDOB = picked;
// //         dobController.text = "${picked.day}/${picked.month}/${picked.year}";
// //       });
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (isLoading) {
// //       return const Scaffold(
// //         backgroundColor: Color(0xFF121212),
// //         body: Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
// //       );
// //     }

// //     return Scaffold(
// //       backgroundColor: const Color(0xFF121212),
// //       appBar: AppBar(
// //         title: const Text('KYC Verification'),
// //         centerTitle: true,
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //       ),
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(20),
// //         child: Center(
// //           child: Container(
// //             constraints: const BoxConstraints(maxWidth: 600),
// //             child: Form(
// //               key: _formKey,
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   const Text(
// //                     "Information Required for KYC Process",
// //                     style: TextStyle(
// //                       fontSize: 22,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 16),

// //                   // Personal Information Section
// //                   const Text(
// //                     'Personal Information',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Gender
// //                         buildDropdownField(
// //                           label: 'Gender',
// //                           items: staticData['gender'] ?? [],
// //                           selectedValue: genderTypeId,
// //                           onChanged: (v) => setState(() => genderTypeId = v),
// //                         ),
// //                         // Date of Birth
// //                         GestureDetector(
// //                           onTap: _pickDate,
// //                           child: AbsorbPointer(
// //                             child: TextFormField(
// //                               controller: dobController,
// //                               style: const TextStyle(color: Colors.white),
// //                               decoration: InputDecoration(
// //                                 labelText: 'Date of Birth',
// //                                 labelStyle: const TextStyle(color: Colors.white60),
// //                                 suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
// //                                 filled: true,
// //                                 fillColor: const Color(0xFF2A2A2A),
// //                                 border: OutlineInputBorder(
// //                                   borderRadius: BorderRadius.circular(10),
// //                                   borderSide: BorderSide.none,
// //                                 ),
// //                                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //                               ),
// //                               validator: (value) {
// //                                 if (value == null || value.isEmpty) {
// //                                   return 'Please select Date of Birth';
// //                                 }
// //                                 return null;
// //                               },
// //                             ),
// //                           ),
// //                         ),
// //                         // Marital Status
// //                         buildDropdownField(
// //                           label: 'Marital Status',
// //                           items: staticData['maritalStatus'] ?? [],
// //                           selectedValue: maritalStatusTypeId,
// //                           onChanged: (v) => setState(() => maritalStatusTypeId = v),
// //                         ),
// //                         // Income Range
// //                         buildDropdownField(
// //                           label: 'Income Range',
// //                           items: staticData['incomeRange'] ?? [],
// //                           selectedValue: incomeRangeTypeId,
// //                           onChanged: (v) => setState(() => incomeRangeTypeId = v),
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Contact Information Section
// //                   const Text(
// //                     'Contact Information',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Phone Type
// //                         buildDropdownField(
// //                           label: 'Phone Type',
// //                           items: staticData['phoneType'] ?? [],
// //                           selectedValue: phoneTypeId,
// //                           onChanged: (v) => setState(() => phoneTypeId = v),
// //                         ),
// //                         // Phone Number
// //                         buildTextField(
// //                           label: 'Phone Number',
// //                           controller: phoneController,
// //                           keyboardType: TextInputType.phone,
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Professional Information Section
// //                   const Text(
// //                     'Professional Information',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Occupation
// //                         buildDropdownField(
// //                           label: 'Occupation',
// //                           items: staticData['occupation'] ?? [],
// //                           selectedValue: occupationTypeId,
// //                           onChanged: (v) => setState(() => occupationTypeId = v),
// //                         ),
// //                         // Source of Fund
// //                         buildDropdownField(
// //                           label: 'Source of Fund',
// //                           items: staticData['sourceOfFund'] ?? [],
// //                           selectedValue: sourceOfFundTypeId,
// //                           onChanged: (v) => setState(() => sourceOfFundTypeId = v),
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Investment Information Section
// //                   const Text(
// //                     'Investment Information',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Investment Experience
// //                         buildDropdownField(
// //                           label: 'Investment Experience',
// //                           items: staticData['investmentExperience'] ?? [],
// //                           selectedValue: investmentExperienceTypeId,
// //                           onChanged: (v) => setState(() => investmentExperienceTypeId = v),
// //                         ),
// //                         // Product Type
// //                         buildDropdownField(
// //                           label: 'Product Type',
// //                           items: staticData['productType'] ?? [],
// //                           selectedValue: productTypeId,
// //                           onChanged: (v) => setState(() => productTypeId = v),
// //                         ),
// //                         // Trading Frequency
// //                         buildDropdownField(
// //                           label: 'Trading Frequency',
// //                           items: staticData['tradingFrequency'] ?? [],
// //                           selectedValue: tradingFrequencyTypeId,
// //                           onChanged: (v) => setState(() => tradingFrequencyTypeId = v),
// //                         ),
// //                         // Investment Objective
// //                         buildDropdownField(
// //                           label: 'Investment Objective',
// //                           items: staticData['investmentObjective'] ?? [],
// //                           selectedValue: investmentObjectiveTypeId,
// //                           onChanged: (v) => setState(() => investmentObjectiveTypeId = v),
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Primary Address Section
// //                   const Text(
// //                     'Primary Address',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Primary Address Type
// //                         buildDropdownField(
// //                           label: 'Address Type',
// //                           items: staticData['addressType'] ?? [],
// //                           selectedValue: addressTypeId1,
// //                           onChanged: (v) => setState(() => addressTypeId1 = v),
// //                         ),
// //                         // Primary Citizenship
// //                         buildDropdownField(
// //                           label: 'Citizenship',
// //                           items: staticData['citizenShip'] ?? [],
// //                           selectedValue: citizenShipId1,
// //                           onChanged: (v) => setState(() => citizenShipId1 = v),
// //                         ),
// //                         // House Number 1
// //                         buildTextField(
// //                           label: 'House Number',
// //                           controller: houseNumber1Controller,
// //                         ),
// //                         // Street 1
// //                         buildTextField(
// //                           label: 'Street',
// //                           controller: street1Controller,
// //                         ),
// //                         // City 1
// //                         buildTextField(
// //                           label: 'City',
// //                           controller: city1Controller,
// //                         ),
// //                         // ZIP Code 1
// //                         buildTextField(
// //                           label: 'ZIP Code',
// //                           controller: zipCode1Controller,
// //                           keyboardType: TextInputType.number,
// //                         ),
// //                         // State 1
// //                         buildTextField(
// //                           label: 'State',
// //                           controller: state1Controller,
// //                         ),
// //                         // Country 1
// //                         buildTextField(
// //                           label: 'Country',
// //                           controller: country1Controller,
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Secondary Address Section
// //                   const Text(
// //                     'Secondary Address',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Secondary Address Type
// //                         buildDropdownField(
// //                           label: 'Address Type',
// //                           items: staticData['addressType'] ?? [],
// //                           selectedValue: addressTypeId2,
// //                           onChanged: (v) => setState(() => addressTypeId2 = v),
// //                         ),
// //                         // Secondary Citizenship
// //                         buildDropdownField(
// //                           label: 'Citizenship',
// //                           items: staticData['citizenShip'] ?? [],
// //                           selectedValue: citizenShipId2,
// //                           onChanged: (v) => setState(() => citizenShipId2 = v),
// //                         ),
// //                         // House Number 2
// //                         buildTextField(
// //                           label: 'House Number',
// //                           controller: houseNumber2Controller,
// //                         ),
// //                         // Street 2
// //                         buildTextField(
// //                           label: 'Street',
// //                           controller: street2Controller,
// //                         ),
// //                         // City 2
// //                         buildTextField(
// //                           label: 'City',
// //                           controller: city2Controller,
// //                         ),
// //                         // ZIP Code 2
// //                         buildTextField(
// //                           label: 'ZIP Code',
// //                           controller: zipCode2Controller,
// //                           keyboardType: TextInputType.number,
// //                         ),
// //                         // State 2
// //                         buildTextField(
// //                           label: 'State',
// //                           controller: state2Controller,
// //                         ),
// //                         // Country 2
// //                         buildTextField(
// //                           label: 'Country',
// //                           controller: country2Controller,
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Identity Section
// //                   const Text(
// //                     'Identity Information',
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Identity Type
// //                         buildDropdownField(
// //                           label: 'Identity Type',
// //                           items: staticData['identityType'] ?? [],
// //                           selectedValue: identityTypeId,
// //                           onChanged: (v) => setState(() => identityTypeId = v),
// //                         ),
// //                         // Identity Number
// //                         buildTextField(
// //                           label: 'Identity Number',
// //                           controller: identityNumberController,
// //                         ),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 30),
// //                   SizedBox(
// //                 width: double.infinity,
// //                 child: ElevatedButton(
// //                   onPressed: isLoading ? null : submitForm,
// //                   style: ElevatedButton.styleFrom(
// //                     minimumSize: const Size(double.infinity, 50),
// //                     backgroundColor: Colors.green,
// //                     foregroundColor: Colors.white,
// //                   ),
// //                   child: isLoading
// //                       ? const CircularProgressIndicator(color: Colors.white)
// //                       : const Text('Submit KYC', style: TextStyle(fontSize: 16)),
// //                 ),
// //               ),
// //               const SizedBox(height: 20),

// //               // Response Message
// //               if (responseMessage.isNotEmpty)
// //                 Card(
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(16),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         const Text(
// //                           'Response:',
// //                           style: TextStyle(fontWeight: FontWeight.bold),
// //                         ),
// //                         const SizedBox(height: 8),
// //                         SelectableText(
// //                           responseMessage,
// //                           style: const TextStyle(color: Colors.blueGrey),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //                   // Center(
// //                   //   child: SizedBox(
// //                   //     width: 200,
// //                   //     child: ElevatedButton.icon(
// //                   //       onPressed: isLoading ? null : submitForm,
// //                   //       icon: const Icon(Icons.check_circle),
// //                   //       label: const Text('Submit KYC'),
// //                   //       style: ElevatedButton.styleFrom(
// //                   //         backgroundColor: Colors.blueAccent,
// //                   //         foregroundColor: Colors.white,
// //                   //         padding: const EdgeInsets.symmetric(vertical: 14),
// //                   //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //                   //       ),
// //                   //     ),
// //                   //   ),
// //                   // ),
// //                   // const SizedBox(height: 20),

// //                   // // Response Message
// //                   // if (responseMessage.isNotEmpty)
// //                   //   Card(
// //                   //     color: Colors.grey[850],
// //                   //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //                   //     child: Padding(
// //                   //       padding: const EdgeInsets.all(16),
// //                   //       child: Column(
// //                   //         crossAxisAlignment: CrossAxisAlignment.start,
// //                   //         children: [
// //                   //           const Text(
// //                   //             'Response:',
// //                   //             style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
// //                   //           ),
// //                   //           const SizedBox(height: 8),
// //                   //           SelectableText(
// //                   //             responseMessage,
// //                   //             style: const TextStyle(color: Colors.blueGrey),
// //                   //           ),
// //                   //         ],
// //                   //       ),
// //                   //     ),
// //                   //   ),

// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     phoneController.dispose();
// //     identityNumberController.dispose();
// //     houseNumber1Controller.dispose();
// //     street1Controller.dispose();
// //     city1Controller.dispose();
// //     zipCode1Controller.dispose();
// //     state1Controller.dispose();
// //     country1Controller.dispose();
// //     houseNumber2Controller.dispose();

// //     street2Controller.dispose();
// //     city2Controller.dispose();
// //     zipCode2Controller.dispose();
// //     state2Controller.dispose();
// //     country2Controller.dispose();
// //     dobController.dispose();
// //     super.dispose();
// //   }
// // }

// //orginal one runable

// // import 'dart:async';
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;

// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: KycForm(),
// //   ));
// // }

// // // Replace with your base URL and token
// // const String baseUrl = "http://kyoku.poulastaa.shop:9002";
// // const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVUJKRUNUX1NFUlZFUl9BVVRIRU5USUNBVElPTiIsImlzcyI6InNlbmRlci1taWNyb3NlcnZpY2UiLCJhdWQiOlsicmVjZWl2ZXItbWljcm9zZXJ2aWNlIl0sIkNMQUlNX0tFWSI6IntcInVzZXJJZFwiOjEsXCJ1c2VybmFtZVwiOlwiUG91bGFzdGFhIERhc1wiLFwiZW1haWxcIjpcInBvdWxhc3RhYWRhczJAZ21haWwuY29tXCIsXCJ1c2VyVHlwZVwiOlwiRU1BSUxcIn0iLCJpYXQiOjE3NTE1NTk2NzYsImV4cCI6MTc1MTY0NjA3Nn0.hiKpudwrjWsW1DbtUdcU9ZoV_ZxHqqtZR_UDu6Ox6tk";
// // class KycForm extends StatefulWidget {
// //   const KycForm({super.key});

// //   @override
// //   State<KycForm> createState() => _KycFormState();
// // }

// // class _KycFormState extends State<KycForm> {
// //   final _formKey = GlobalKey<FormState>();

// //   // Controllers for text fields
// //   final phoneController = TextEditingController();
// //   final identityNumberController = TextEditingController();
// //   final houseNumber1Controller = TextEditingController();
// //   final street1Controller = TextEditingController();
// //   final city1Controller = TextEditingController();
// //   final zipCode1Controller = TextEditingController();
// //   final state1Controller = TextEditingController();
// //   final country1Controller = TextEditingController();
// //   final houseNumber2Controller = TextEditingController();
// //   final street2Controller = TextEditingController();
// //   final city2Controller = TextEditingController();
// //   final zipCode2Controller = TextEditingController();
// //   final state2Controller = TextEditingController();
// //   final country2Controller = TextEditingController();

// //   // Dropdown selected values
// //   int? phoneTypeId;
// //   int? occupationTypeId;
// //   int? sourceOfFundTypeId;
// //   int? investmentExperienceTypeId;
// //   int? productTypeId;
// //   int? tradingFrequencyTypeId;
// //   int? investmentObjectiveTypeId;
// //   int? genderTypeId;
// //   int? incomeRangeTypeId;
// //   int? maritalStatusTypeId;
// //   int? addressTypeId1;
// //   int? addressTypeId2;
// //   int? citizenShipId1;
// //   int? citizenShipId2;
// //   int? identityTypeId;

// //   // Date of Birth
// //   DateTime? selectedDOB;

// //   // Static data from API
// //   Map<String, List<dynamic>> staticData = {};
// //   bool isLoading = true;
// //   String responseMessage = '';

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchStaticData();
// //     // Set default values
// //     houseNumber1Controller.text = "123";
// //     street1Controller.text = "Main St";
// //     city1Controller.text = "Kolkata";
// //     zipCode1Controller.text = "122334";
// //     state1Controller.text = "West Bengal";
// //     country1Controller.text = "India";
// //     houseNumber2Controller.text = "123";
// //     street2Controller.text = "Main St";
// //     city2Controller.text = "Kolkata";
// //     zipCode2Controller.text = "122334";
// //     state2Controller.text = "West Bengal";
// //     country2Controller.text = "India";
// //   }

// //   Future<void> fetchStaticData() async {
// //     setState(() => isLoading = true);

// //     try {

// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
// //        // headers: {'Authorization': 'Bearer $bearerToken'},
// //       ).timeout(const Duration(seconds: 20));

// //   print(response);
// //     print(response.reasonPhrase);
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         setState(() {
// //           staticData = {
// //             'gender': data['genderList'] ?? [],
// //             'incomeRange': data['incomeRangeList'] ?? [],
// //             'maritalStatus': data['maritalStatusList'] ?? [],
// //             'phoneType': data['phoneTypeList'] ?? [],
// //             'occupation': data['occupationList'] ?? [],
// //             'sourceOfFund': data['sourceOfIncomeTypeList'] ?? [],
// //             'investmentExperience': data['investmentExperienceTypeList'] ?? [],
// //             'investmentObjective': data['investmentObjectiveTypeList'] ?? [],
// //             'productType': data['productTypeList'] ?? [],
// //             'tradingFrequency': data['tradingFrequencyList'] ?? [],
// //             'identityType': data['identificationTypeList'] ?? [],
// //             'citizenShip': data['citizenShipList'] ?? [],
// //             'addressType': data['addressTypeList'] ?? [],
// //           };
// //           isLoading = false;
// //         });
// //       } else {
// //         handleErrorResponse(response);
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }
// //     setState(() => isLoading = false);
// //   }

// //   Future<void> submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;

// //     setState(() => isLoading = true);

// //     final payload = {
// //       "phone": {
// //         "phoneTypeId": phoneTypeId,
// //         "phoneNumber": phoneController.text,
// //       },
// //       "userInfo": {
// //         "occupationType": {"typeId": occupationTypeId},
// //         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
// //         "investmentExperienceTypeId": investmentExperienceTypeId,
// //         "productTypeId": productTypeId,
// //         "tradingFrequencyTypeId": tradingFrequencyTypeId,
// //         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
// //         "bDate": selectedDOB?.millisecondsSinceEpoch,
// //         "genderTypeId": genderTypeId,
// //         "incomeRangeTypeId": incomeRangeTypeId,
// //         "maritalStatusTypeId": maritalStatusTypeId,
// //       },
// //       "address": [
// //         {
// //           "typeId": addressTypeId1,
// //           "citizenShipId": citizenShipId1,
// //           "houseNumber": houseNumber1Controller.text,
// //           "street": street1Controller.text,
// //           "city": city1Controller.text,
// //           "zipCode": int.tryParse(zipCode1Controller.text) ?? 0,
// //           "state": state1Controller.text,
// //           "country": country1Controller.text,
// //         },
// //         {
// //           "typeId": addressTypeId2,
// //           "citizenShipId": citizenShipId2,
// //           "houseNumber": houseNumber2Controller.text,
// //           "street": street2Controller.text,
// //           "city": city2Controller.text,
// //           "zipCode": int.tryParse(zipCode2Controller.text) ?? 0,
// //           "state": state2Controller.text,
// //           "country": country2Controller.text,
// //         }
// //       ],
// //       "identity": {
// //         "typeId": identityTypeId,
// //         "number": identityNumberController.text,
// //       }
// //     };

// //     final body = {
// //       "token": bearerToken,
// //       "payload": payload,
// //     };

// //     try {
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
// //         headers: {
// //           'Authorization': 'Bearer $bearerToken',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode(body),
// //       ).timeout(const Duration(seconds: 20));

// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         showSnackbar('✅ KYC Submitted Successfully');
// //         setState(() => responseMessage = 'Success! ${response.body}');
// //       } else {
// //         handleErrorResponse(response);
// //         setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }

// //     setState(() => isLoading = false);
// //   }

// //   void handleErrorResponse(http.Response response) {
// //     showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}');
// //   }

// //   void showSnackbar(String message) {
// //   WidgetsBinding.instance.addPostFrameCallback((_) {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
// //     );
// //   });
// // }

// //   Widget buildDropdown({
// //     required String label,
// //     required List items,
// //     required int? selectedValue,
// //     required Function(int?) onChanged,
// //   }) {
// //     if (items.isEmpty) {
// //       return Container(
// //         padding: const EdgeInsets.all(16),
// //         decoration: BoxDecoration(
// //           border: Border.all(color: Colors.red),
// //           borderRadius: BorderRadius.circular(4),
// //         ),
// //         child: Text('No options for $label available', style: const TextStyle(color: Colors.red)),
// //       );
// //     }

// //     return DropdownButtonFormField<int>(
// //       decoration: InputDecoration(
// //         labelText: label,
// //         border: const OutlineInputBorder(),
// //       ),
// //       value: selectedValue,
// //       items: items.map<DropdownMenuItem<int>>((item) {
// //         final id = item['id'];
// //         final name = item['type'];
// //         return DropdownMenuItem<int>(
// //           value: id,
// //           child: Text(name),
// //         );
// //       }).toList(),
// //       onChanged: onChanged,
// //       validator: (value) => value == null ? 'Please select $label' : null,
// //     );
// //   }

// //   Widget buildTextField({
// //     required String label,
// //     required TextEditingController controller,
// //     TextInputType keyboardType = TextInputType.text,
// //     bool isRequired = true,
// //   }) {
// //     return TextFormField(
// //       controller: controller,
// //       keyboardType: keyboardType,
// //       decoration: InputDecoration(
// //         labelText: label,
// //         border: const OutlineInputBorder(),
// //       ),
// //       validator: isRequired
// //           ? (value) => value == null || value.isEmpty ? 'Please enter $label' : null
// //           : null,
// //     );
// //   }

// //   Widget buildDatePicker() {
// //     return InkWell(
// //       onTap: () async {
// //         final DateTime? picked = await showDatePicker(
// //           context: context,
// //           initialDate: selectedDOB ?? DateTime(1990, 1, 1),
// //           firstDate: DateTime(1900),
// //           lastDate: DateTime.now(),
// //         );
// //         if (picked != null) {
// //           setState(() {
// //             selectedDOB = picked;
// //           });
// //         }
// //       },
// //       child: Container(
// //         padding: const EdgeInsets.all(16),
// //         decoration: BoxDecoration(
// //           border: Border.all(color: Colors.grey),
// //           borderRadius: BorderRadius.circular(4),
// //         ),
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //           children: [
// //             Text(
// //               selectedDOB != null
// //                   ? '${selectedDOB!.day}/${selectedDOB!.month}/${selectedDOB!.year}'
// //                   : 'Select Date of Birth',
// //               style: TextStyle(
// //                 color: selectedDOB != null ? Colors.black : Colors.grey[600],
// //               ),
// //             ),
// //             const Icon(Icons.calendar_today),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (isLoading) {
// //       return const Scaffold(
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('KYC Form'),
// //         backgroundColor: Colors.green,
// //         foregroundColor: Colors.white,
// //       ),
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(16),
// //         child: Form(
// //           key: _formKey,
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               // Personal Information Section
// //               const Text(
// //                 'Personal Information',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Gender',
// //                 items: staticData['gender'] ?? [],
// //                 selectedValue: genderTypeId,
// //                 onChanged: (v) => setState(() => genderTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDatePicker(),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Marital Status',
// //                 items: staticData['maritalStatus'] ?? [],
// //                 selectedValue: maritalStatusTypeId,
// //                 onChanged: (v) => setState(() => maritalStatusTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Income Range',
// //                 items: staticData['incomeRange'] ?? [],
// //                 selectedValue: incomeRangeTypeId,
// //                 onChanged: (v) => setState(() => incomeRangeTypeId = v),
// //               ),
// //               const SizedBox(height: 24),

// //               // Contact Information Section
// //               const Text(
// //                 'Contact Information',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Phone Type',
// //                 items: staticData['phoneType'] ?? [],
// //                 selectedValue: phoneTypeId,
// //                 onChanged: (v) => setState(() => phoneTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Phone Number',
// //                 controller: phoneController,
// //                 keyboardType: TextInputType.phone,
// //               ),
// //               const SizedBox(height: 24),

// //               // Professional Information Section
// //               const Text(
// //                 'Professional Information',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Occupation',
// //                 items: staticData['occupation'] ?? [],
// //                 selectedValue: occupationTypeId,
// //                 onChanged: (v) => setState(() => occupationTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Source of Fund',
// //                 items: staticData['sourceOfFund'] ?? [],
// //                 selectedValue: sourceOfFundTypeId,
// //                 onChanged: (v) => setState(() => sourceOfFundTypeId = v),
// //               ),
// //               const SizedBox(height: 24),

// //               // Investment Information Section
// //               const Text(
// //                 'Investment Information',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Investment Experience',
// //                 items: staticData['investmentExperience'] ?? [],
// //                 selectedValue: investmentExperienceTypeId,
// //                 onChanged: (v) => setState(() => investmentExperienceTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Product Type',
// //                 items: staticData['productType'] ?? [],
// //                 selectedValue: productTypeId,
// //                 onChanged: (v) => setState(() => productTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Trading Frequency',
// //                 items: staticData['tradingFrequency'] ?? [],
// //                 selectedValue: tradingFrequencyTypeId,
// //                 onChanged: (v) => setState(() => tradingFrequencyTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Investment Objective',
// //                 items: staticData['investmentObjective'] ?? [],
// //                 selectedValue: investmentObjectiveTypeId,
// //                 onChanged: (v) => setState(() => investmentObjectiveTypeId = v),
// //               ),
// //               const SizedBox(height: 24),

// //               // Address 1 Section
// //               const Text(
// //                 'Primary Address',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Primary Address Type',
// //                 items: staticData['addressType'] ?? [],
// //                 selectedValue: addressTypeId1,
// //                 onChanged: (v) => setState(() => addressTypeId1 = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Primary Citizenship',
// //                 items: staticData['citizenShip'] ?? [],
// //                 selectedValue: citizenShipId1,
// //                 onChanged: (v) => setState(() => citizenShipId1 = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'House Number',
// //                 controller: houseNumber1Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Street',
// //                 controller: street1Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'City',
// //                 controller: city1Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'ZIP Code',
// //                 controller: zipCode1Controller,
// //                 keyboardType: TextInputType.number,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'State',
// //                 controller: state1Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Country',
// //                 controller: country1Controller,
// //               ),
// //               const SizedBox(height: 24),

// //               // Address 2 Section
// //               const Text(
// //                 'Secondary Address',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Secondary Address Type',
// //                 items: staticData['addressType'] ?? [],
// //                 selectedValue: addressTypeId2,
// //                 onChanged: (v) => setState(() => addressTypeId2 = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Secondary Citizenship',
// //                 items: staticData['citizenShip'] ?? [],
// //                 selectedValue: citizenShipId2,
// //                 onChanged: (v) => setState(() => citizenShipId2 = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'House Number',
// //                 controller: houseNumber2Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Street',
// //                 controller: street2Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'City',
// //                 controller: city2Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'ZIP Code',
// //                 controller: zipCode2Controller,
// //                 keyboardType: TextInputType.number,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'State',
// //                 controller: state2Controller,
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Country',
// //                 controller: country2Controller,
// //               ),
// //               const SizedBox(height: 24),

// //               // Identity Section
// //               const Text(
// //                 'Identity Information',
// //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               const SizedBox(height: 16),

// //               buildDropdown(
// //                 label: 'Identity Type',
// //                 items: staticData['identityType'] ?? [],
// //                 selectedValue: identityTypeId,
// //                 onChanged: (v) => setState(() => identityTypeId = v),
// //               ),
// //               const SizedBox(height: 16),

// //               buildTextField(
// //                 label: 'Identity Number',
// //                 controller: identityNumberController,
// //               ),
// //               const SizedBox(height: 32),

// //               // Submit Button
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: ElevatedButton(
// //                   onPressed: isLoading ? null : submitForm,
// //                   style: ElevatedButton.styleFrom(
// //                     minimumSize: const Size(double.infinity, 50),
// //                     backgroundColor: Colors.green,
// //                     foregroundColor: Colors.white,
// //                   ),
// //                   child: isLoading
// //                       ? const CircularProgressIndicator(color: Colors.white)
// //                       : const Text('Submit KYC', style: TextStyle(fontSize: 16)),
// //                 ),
// //               ),
// //               const SizedBox(height: 20),

// //               // Response Message
// //               if (responseMessage.isNotEmpty)
// //                 Card(
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(16),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         const Text(
// //                           'Response:',
// //                           style: TextStyle(fontWeight: FontWeight.bold),
// //                         ),
// //                         const SizedBox(height: 8),
// //                         SelectableText(
// //                           responseMessage,
// //                           style: const TextStyle(color: Colors.blueGrey),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     phoneController.dispose();
// //     identityNumberController.dispose();
// //     houseNumber1Controller.dispose();
// //     street1Controller.dispose();
// //     city1Controller.dispose();
// //     zipCode1Controller.dispose();
// //     state1Controller.dispose();
// //     country1Controller.dispose();
// //     houseNumber2Controller.dispose();
// //     street2Controller.dispose();
// //     city2Controller.dispose();
// //     zipCode2Controller.dispose();
// //     state2Controller.dispose();
// //     country2Controller.dispose();
// //     super.dispose();
// //   }
// // }

// // //form hybrid 2
// // // Import necessary packages
// // import 'dart:async';
// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:intl/intl.dart';
// // import 'package:file_picker/file_picker.dart';
// // import 'package:flutter/services.dart';
// // import 'screener.dart';

// // // Replace with your base URL and token
// // const String baseUrl = "http://kyoku.poulastaa.shop:9002";
// // const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVUJKRUNUX1NFUlZFUl9BVVRIRU5USUNBVElPTiIsImlzcyI6InNlbmRlci1taWNyb3NlcnZpY2UiLCJhdWQiOlsicmVjZWl2ZXIgbWljcm9zZXJ2aWNlIl0sIkNMQUlNX0tFWSI6IntcInVzZXJJZFwiOjEsXCJ1c2VybmFtZVwiOlwiUG91bGFzdGFhIERhc1wiLFwiZW1haWxcIjpcInBvdWxhc3RhYWRhczJAZ21haWwuY29tXCIsXCJ1c2VyVHlwZVwiOlwiRU1BSUxcIn0iLCJpYXQiOjE3NTE1NTk2NzYsImV4cCI6MTc1MTY0NjA3Nn0.hiKpudwrjWsW1DbtUdcU9ZoV_ZxHqqtZR_UDu6Ox6tk";

// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: FormPage(),
// //   ));
// // }

// // class FormPage extends StatefulWidget {
// //   const FormPage({super.key});

// //   @override
// //   State<FormPage> createState() => _FormPageState();
// // }

// // class _FormPageState extends State<FormPage> {
// //   final _formKey = GlobalKey<FormState>();

// //   // Controllers for text fields (personal info)
// //   final TextEditingController fullNameController = TextEditingController();
// //   final TextEditingController dobController = TextEditingController();
// //   final TextEditingController pincodeController = TextEditingController();
// //   final TextEditingController countryController = TextEditingController();
// //   final TextEditingController cityController = TextEditingController();
// //   final TextEditingController nearbyLocationController = TextEditingController();
// //   final TextEditingController pincode2Controller = TextEditingController();
// //   final TextEditingController country2Controller = TextEditingController();
// //   final TextEditingController city2Controller = TextEditingController();
// //   final TextEditingController nearby2Controller = TextEditingController();
// //   final TextEditingController citizenshipController = TextEditingController();
// //   final TextEditingController ssnController = TextEditingController();
// //   final TextEditingController phoneController = TextEditingController();
// //   final TextEditingController emailController = TextEditingController();
// //   final TextEditingController identityNumberController = TextEditingController();
// //   final TextEditingController otherIncomeObjectiveController = TextEditingController();
// //   final TextEditingController otherIncomeExperienceController = TextEditingController();

// //   // State variables
// //   String realSSN = '';
// //   String? selectedCountryCode = '+1';
// //   DateTime? selectedDOB;
// //   int? age;
// //   String maskedSSN = "";

// //   String? capturedSSN;
// //   // Dropdown selected values (from staticData)
// //   String? selectedGender;
// //   String? selectedIncomeRange;
// //   String? selectedMaritalStatus;
// //   String? selectedOccupationType;
// //   String? selectedJobRole;
// //   String? selectedSourceOfFund;
// //   String? selectedIdentificationType;
// //   String? selectedCitizenshipType;
// //   String? selectedIncomeObjective;
// //   String? selectedIncomeExperience;

// //   // Show/hide Other text fields
// //   bool showOtherIncomeObjective = false;
// //   bool showOtherIncomeExperience = false;

// //   // Uploaded files map
// //   Map<String, String> uploadedFiles = {
// //     "Government-issued ID": "",
// //     "Photo Upload": "",
// //     "Proof of Address": "",
// //     "Income Certificate": "",
// //   };

// //   // Static lists for fallback
// //   final List<String> genderOptionsFallback = ['MALE', 'FEMALE', 'OTHER'];
// //   final List<String> maritalStatusOptionsFallback = ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'];
// //   final List<String> identificationTypeOptionsFallback = ['PASSPORT', 'DRIVING_LICENSE', 'VOTER_ID', 'PAN_CARD', 'ADHAAR_CARD'];
// //   final List<String> citizenshipTypeOptionsFallback = ['DOMESTIC_CITIZEN', 'RESIDENT_FOREIGNER', 'NON_RESIDENT_CITIZEN', 'NON_RESIDENT_FOREIGNER', 'DUAL_CITIZEN', 'STATELESS_PERSON', 'DIPLOMAT_EMBASSY_PERSONNEL'];
// //   final List<String> occupationTypeOptionsFallback = ['EMPLOYED_PRIVATE_SECTOR', 'EMPLOYED_PUBLIC_SECTOR', 'SELF_EMPLOYED', 'PROFESSIONAL', 'RETIRED', 'UNEMPLOYED_NOT_WORKING', 'SKILLED_SEMI_SKILLED_WORKER', 'AGRICULTURE_ALLIED', 'OTHERS'];
// //   final List<String> jobRoleOptionsFallback = [
// //     'SOFTWARE_ENGINEER_IT_PROFESSIONAL', 'ACCOUNTANT_AUDITOR', 'MARKETING_SALES_EXECUTIVE',
// //     'HUMAN_RESOURCES_PROFESSIONAL', 'OPERATIONS_MANAGER', 'CUSTOMER_SERVICE_REPRESENTATIVE',
// //     'ANALYST_CONSULTANT', 'CIVIL_SERVANT', 'POLICE_OFFICER', 'MILITARY_PERSONNEL',
// //     'PUBLIC_SCHOOL_TEACHER', 'GOVERNMENT_HEALTH_WORKER', 'BUSINESS_OWNER_ENTREPRENEUR',
// //     'CONSULTANT_FREELANCER', 'TRADER_MERCHANT', 'REAL_ESTATE_AGENT', 'INDEPENDENT_CONTRACTOR',
// //     'DOCTOR_PHYSICIAN', 'LAWYER_ADVOCATE', 'ARCHITECT', 'ENGINEER_CERTIFIED',
// //     'CHARTERED_ACCOUNTANT', 'PHARMACIST', 'RETIRED_GOVERNMENT', 'RETIRED_PRIVATE_SECTOR',
// //     'UNEMPLOYED', 'HOMEMAKER', 'STUDENT', 'DEPENDENT', 'ELECTRICIAN', 'PLUMBER', 'CARPENTER',
// //     'MECHANIC', 'DRIVER', 'SECURITY_GUARD', 'FARMER', 'FISHERMAN', 'LIVESTOCK_RAISER',
// //     'RELIGIOUS_WORKER', 'ARTIST', 'ACTOR', 'MUSICIAN', 'NGO_SOCIAL_WORKER', 'JOURNALIST_MEDIA_PROFESSIONAL'
// //   ];
// //   final List<String> incomeRangeOptionsFallback = [
// //     'LESS_THAN_50K', 'BETWEEN_50K_AND_100K', 'BETWEEN_100K_AND_150K', 'BETWEEN_150K_AND_200K', 'MORE_THAN_200K'
// //   ];
// //   final List<String> sourceOfFundOptionsFallback = [
// //     'SALARY_EMPLOYMENT_INCOME', 'BUSINESS_INCOME_PROFITS', 'SAVINGS_PERSONAL_SAVINGS',
// //     'INVESTMENT_INCOME_DIVIDENDS', 'INVESTMENT_INCOME_INTEREST', 'INVESTMENT_INCOME_CAPITAL_GAINS',
// //     'INHERITANCE', 'GIFT_DONATION', 'RENTAL_INCOME', 'SALE_OF_PROPERTY_ASSETS',
// //     'PENSION_RETIREMENT_INCOME', 'LOAN_CREDIT_FACILITY', 'INSURANCE_PAYOUT', 'GAMBLING_LOTTERY_WINNINGS',
// //     'TRUST_FUND', 'GOVERNMENT_BENEFITS_GRANTS', 'CRYPTO_ASSET_SALES', 'ROYALTIES_LICENSING_FEES',
// //     'ALIMONY_SPOUSAL_SUPPORT', 'OTHER'
// //   ];
// //   final List<String> incomeObjectiveOptionsFallback = ['Retirement', 'Education', 'Business', 'Other'];
// //   final List<String> incomeExperienceOptionsFallback = ['Beginner', 'Intermediate', 'Advanced', 'Other'];

// //   // Dropdown options (dynamic data from API)
// //   Map<String, List<dynamic>> staticData = {};
// //   bool isLoading = true;
// //   String responseMessage = '';

// //   // Selected IDs (for payload)
// //   int? phoneTypeId;
// //   int? occupationTypeId;
// //   int? sourceOfFundTypeId;
// //   int? investmentExperienceTypeId;
// //   int? productTypeId;
// //   int? tradingFrequencyTypeId;
// //   int? investmentObjectiveTypeId;
// //   int? genderTypeId;
// //   int? incomeRangeTypeId;
// //   int? maritalStatusTypeId;
// //   int? addressTypeId1;
// //   int? addressTypeId2;
// //   int? citizenShipId1;
// //   int? citizenShipId2;
// //   int? identityTypeId;

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchStaticData();
// //   }

// //   // Fetch static KYC data for dropdowns
// //   Future<void> fetchStaticData() async {
// //     setState(() => isLoading = true);

// //     try {
// //       final response = await http.get(
// //         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
// //         headers: {'Authorization': 'Bearer $bearerToken'},
// //       ).timeout(const Duration(seconds: 20));

// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         setState(() {
// //           staticData = {
// //             'gender': data['genderList'] ?? [],
// //             'incomeRange': data['incomeRangeList'] ?? [],
// //             'maritalStatus': data['maritalStatusList'] ?? [],
// //             'phoneType': data['phoneTypeList'] ?? [],
// //             'occupation': data['occupationList'] ?? [],
// //             'sourceOfFund': data['sourceOfIncomeTypeList'] ?? [],
// //             'investmentExperience': data['investmentExperienceTypeList'] ?? [],
// //             'investmentObjective': data['investmentObjectiveTypeList'] ?? [],
// //             'productType': data['productTypeList'] ?? [],
// //             'tradingFrequency': data['tradingFrequencyList'] ?? [],
// //             'identityType': data['identificationTypeList'] ?? [],
// //             'citizenShip': data['citizenShipList'] ?? [],
// //             'addressType': data['addressTypeList'] ?? [],
// //           };
// //           // Set default IDs if available
// //           if (staticData['addressType'] != null && staticData['addressType']!.isNotEmpty) {
// //             addressTypeId1 = staticData['addressType']![0]['id'];
// //             addressTypeId2 = staticData['addressType']!.length > 1
// //                 ? staticData['addressType']![1]['id']
// //                 : staticData['addressType']![0]['id'];
// //           }
// //           if (staticData['phoneType'] != null && staticData['phoneType']!.isNotEmpty) {
// //             phoneTypeId = staticData['phoneType']![0]['id'];
// //           }
// //           isLoading = false;
// //         });
// //       } else {
// //         handleErrorResponse(response);
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }
// //     setState(() => isLoading = false);
// //   }

// //   // Submit form data to API
// //   Future<void> submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;

// //     // Validate SSN
// //     if (realSSN.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('❗Please enter your Social Security Number'), backgroundColor: Colors.redAccent),
// //       );
// //       return;
// //     }
// //     // Validate uploaded files
// //     bool allUploaded = uploadedFiles.values.every((file) => file.isNotEmpty);
// //     if (!allUploaded) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('❗Please upload all required documents'), backgroundColor: Colors.redAccent),
// //       );
// //       return;
// //     }

// //     setState(() => isLoading = true);

// //     // Map selected string values to IDs for payload
// //     genderTypeId = staticData['gender']?.firstWhere((e) => e['type'] == selectedGender, orElse: () => null)?['id'];
// //     maritalStatusTypeId = staticData['maritalStatus']?.firstWhere((e) => e['type'] == selectedMaritalStatus, orElse: () => null)?['id'];
// //     incomeRangeTypeId = staticData['incomeRange']?.firstWhere((e) => e['type'] == selectedIncomeRange, orElse: () => null)?['id'];
// //     occupationTypeId = staticData['occupation']?.firstWhere((e) => e['type'] == selectedOccupationType, orElse: () => null)?['id'];
// //     sourceOfFundTypeId = staticData['sourceOfFund']?.firstWhere((e) => e['type'] == selectedSourceOfFund, orElse: () => null)?['id'];
// //     investmentExperienceTypeId = staticData['investmentExperience']?.firstWhere((e) => e['type'] == selectedIncomeExperience, orElse: () => null)?['id'];
// //     investmentObjectiveTypeId = staticData['investmentObjective']?.firstWhere((e) => e['type'] == selectedIncomeObjective, orElse: () => null)?['id'];
// //     identityTypeId = staticData['identityType']?.firstWhere((e) => e['type'] == selectedIdentificationType, orElse: () => null)?['id'];
// //     // Citizenship type from UI for both addresses
// //     if (selectedCitizenshipType != null) {
// //       int citizenId = staticData['citizenShip']?.firstWhere((e) => e['type'] == selectedCitizenshipType, orElse: () => null)?['id'];
// //       citizenShipId1 = citizenShipId2 = citizenId;
// //     }

// //     final payload = {
// //       "phone": {
// //         "phoneTypeId": phoneTypeId,
// //         "phoneNumber": phoneController.text.replaceAll(RegExp(r'[^0-9]'), ''),
// //       },
// //       "userInfo": {
// //         "occupationType": {"typeId": occupationTypeId},
// //         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
// //         "investmentExperienceTypeId": investmentExperienceTypeId,
// //         "productTypeId": productTypeId,
// //         "tradingFrequencyTypeId": tradingFrequencyTypeId,
// //         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
// //         "bDate": selectedDOB?.millisecondsSinceEpoch,
// //         "genderTypeId": genderTypeId,
// //         "incomeRangeTypeId": incomeRangeTypeId,
// //         "maritalStatusTypeId": maritalStatusTypeId,
// //       },
// //       "address": [
// //         {
// //           "typeId": addressTypeId1,
// //           "citizenShipId": citizenShipId1,
// //           "houseNumber": "",
// //           "street": "",
// //           "city": cityController.text,
// //           "zipCode": int.tryParse(pincodeController.text) ?? 0,
// //           "state": "",
// //           "country": countryController.text,
// //         },
// //         {
// //           "typeId": addressTypeId2,
// //           "citizenShipId": citizenShipId2,
// //           "houseNumber": "",
// //           "street": "",
// //           "city": city2Controller.text,
// //           "zipCode": int.tryParse(pincode2Controller.text) ?? 0,
// //           "state": "",
// //           "country": country2Controller.text,
// //         }
// //       ],
// //       "identity": {
// //         "typeId": identityTypeId,
// //         "number": identityNumberController.text,
// //       }
// //     };

// //     final body = {
// //       "token": bearerToken,
// //       "payload": payload,
// //     };

// //     try {
// //       final response = await http.post(
// //         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
// //         headers: {
// //           'Authorization': 'Bearer $bearerToken',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode(body),
// //       ).timeout(const Duration(seconds: 20));

// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         showSnackbar('✅ KYC Submitted Successfully');
// //         setState(() => responseMessage = 'Success! ${response.body}');
// //         // Navigate to next page (e.g., ScreenerPage) after a delay
// //         Future.delayed(const Duration(seconds: 2), () {
// //           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) =>  StockScreenerApp()));
// //         });
// //       } else {
// //         showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}');
// //         setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
// //       }
// //     } on SocketException {
// //       showSnackbar('❌ No Internet Connection');
// //     } on TimeoutException {
// //       showSnackbar('❌ Connection Timeout');
// //     } on FormatException {
// //       showSnackbar('❌ Invalid Response Format');
// //     } catch (e) {
// //       showSnackbar('❌ Unknown error: $e');
// //     }

// //     setState(() => isLoading = false);
// //   }

// //   void showSnackbar(String message) {
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
// //       );
// //     });
// //   }

// //   void _pickDate() async {
// //     final now = DateTime.now();
// //     final DateTime? picked = await showDatePicker(
// //       context: context,
// //       initialDate: DateTime(2000),
// //       firstDate: DateTime(1900),
// //       lastDate: now,
// //       builder: (context, child) {
// //         return Theme(
// //           data: Theme.of(context).copyWith(
// //             colorScheme: const ColorScheme.dark(
// //               primary: Colors.blueAccent,
// //               onPrimary: Colors.white,
// //               surface: Color(0xFF1E1E1E),
// //               onSurface: Colors.white,
// //             ),
// //             dialogBackgroundColor: const Color(0xFF121212),
// //           ),
// //           child: child!,
// //         );
// //       },
// //     );

// //     if (picked != null) {
// //       setState(() {
// //         selectedDOB = picked;
// //         dobController.text = DateFormat('yyyy-MM-dd').format(picked);
// //         calculateAge(picked);
// //       });
// //     }
// //   }

// //   void calculateAge(DateTime dob) {
// //     final today = DateTime.now();
// //     int calculatedAge = today.year - dob.year;
// //     if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
// //       calculatedAge--;
// //     }
// //     setState(() {
// //       age = calculatedAge;
// //     });
// //   }

// //   Future<void> _pickFile(String label) async {
// //     FilePickerResult? result = await FilePicker.platform.pickFiles();

// //     if (result != null) {
// //       setState(() {
// //         uploadedFiles[label] = result.files.single.name;
// //       });

// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(
// //             content: Text('📤 $label uploaded: ${result.files.single.name}'),
// //             backgroundColor: Colors.blueAccent,
// //           ),
// //         );
// //       }
// //     }
// //   }
// // void handleErrorResponse(http.Response response) {
// //   String message = "An error occurred";

// //   try {
// //     final data = jsonDecode(response.body);
// //     if (data['message'] != null) {
// //       message = data['message'];
// //     }
// //   } catch (_) {
// //     // fallback message stays
// //   }

// //   ScaffoldMessenger.of(context).showSnackBar(
// //     SnackBar(
// //       content: Text(message),
// //       backgroundColor: Colors.red,
// //     ),
// //   );
// // }

// //   void _showSSNDialog() {
// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (BuildContext context) {
// //         return SSNInputDialog(
// //           onSSNEntered: (ssn) {
// //             setState(() {
// //               realSSN = ssn;
// //               capturedSSN = ssn;
// //               // Update the display field with masked SSN
// //               if (ssn.length >= 4) {
// //                 maskedSSN = "*** *** ${ssn.substring(ssn.length - 4)}";
// //               } else {
// //                 maskedSSN = "*** *** ****";
// //               }
// //             });
// //           },
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     fullNameController.dispose();
// //     dobController.dispose();
// //     pincodeController.dispose();
// //     countryController.dispose();
// //     cityController.dispose();
// //     nearbyLocationController.dispose();
// //     pincode2Controller.dispose();
// //     country2Controller.dispose();
// //     city2Controller.dispose();
// //     nearby2Controller.dispose();
// //     citizenshipController.dispose();
// //     ssnController.dispose();
// //     phoneController.dispose();
// //     emailController.dispose();
// //     identityNumberController.dispose();
// //     otherIncomeObjectiveController.dispose();
// //     otherIncomeExperienceController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (isLoading) {
// //       return const Scaffold(
// //         backgroundColor: Color(0xFF121212),
// //         body: Center(child: CircularProgressIndicator()),
// //       );
// //     }
// //     // Prepare dynamic dropdown options or fallback
// //     List<String> genderList = staticData['gender']?.map((e) => e['type'].toString()).toList() ?? genderOptionsFallback;
// //     List<String> maritalList = staticData['maritalStatus']?.map((e) => e['type'].toString()).toList() ?? maritalStatusOptionsFallback;
// //     List<String> identificationList = staticData['identityType']?.map((e) => e['type'].toString()).toList() ?? identificationTypeOptionsFallback;
// //     List<String> citizenshipList = staticData['citizenShip']?.map((e) => e['type'].toString()).toList() ?? citizenshipTypeOptionsFallback;
// //     List<String> occupationList = staticData['occupation']?.map((e) => e['type'].toString()).toList() ?? occupationTypeOptionsFallback;
// //     List<String> incomeRangeList = staticData['incomeRange']?.map((e) => e['type'].toString()).toList() ?? incomeRangeOptionsFallback;
// //     List<String> sourceOfFundList = staticData['sourceOfFund']?.map((e) => e['type'].toString()).toList() ?? sourceOfFundOptionsFallback;
// //     List<String> experienceList = staticData['investmentExperience']?.map((e) => e['type'].toString()).toList() ?? incomeExperienceOptionsFallback;
// //     List<String> objectiveList = staticData['investmentObjective']?.map((e) => e['type'].toString()).toList() ?? incomeObjectiveOptionsFallback;
// //     // jobRoleList has no staticData; use fallback
// //     List<String> jobRoleList = jobRoleOptionsFallback;

// //     return Scaffold(
// //       backgroundColor: const Color(0xFF121212),
// //       appBar: AppBar(
// //         title: const Text("KYC Verification"),
// //         centerTitle: true,
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //       ),
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(20),
// //         child: Center(
// //           child: Container(
// //             constraints: const BoxConstraints(maxWidth: 600),
// //             child: Form(
// //               key: _formKey,
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   const Text(
// //                     "Information Required for KYC Process",
// //                     style: TextStyle(
// //                       fontSize: 22,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 16),

// //                   // Personal Information Section
// //                   const Text(
// //                     "Personal Information",
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 16),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         _buildTextField("Full Name", fullNameController),
// //                         _buildDOBField(),
// //                         if (age != null)
// //                           Padding(
// //                             padding: const EdgeInsets.symmetric(vertical: 4),
// //                             child: Text(
// //                               "Calculated Age: $age years",
// //                               style: const TextStyle(fontSize: 16, color: Colors.white70),
// //                             ),
// //                           ),
// //                         _buildDropdownField("Gender", selectedGender, genderList, (value) {
// //                           setState(() {
// //                             selectedGender = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Marital Status", selectedMaritalStatus, maritalList, (value) {
// //                           setState(() {
// //                             selectedMaritalStatus = value;
// //                           });
// //                         }),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(height: 24),

// //                   // Current Address Information
// //                   const Text(
// //                     "Current Address Information",
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Card(
// //                     color: Colors.grey[900],
// //                     elevation: 4,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                       side: const BorderSide(color: Colors.tealAccent, width: 1),
// //                     ),
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(16.0),
// //                       child: Column(
// //                         children: [
// //                           TextFormField(
// //                             controller: pincodeController,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Pincode',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.location_on),
// //                             ),
// //                             keyboardType: TextInputType.number,
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your pincode';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: countryController,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Country',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.public),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your country';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: cityController,
// //                             decoration: const InputDecoration(
// //                               labelText: 'City',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.location_city),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your city';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: nearbyLocationController,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Nearby Location',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.map),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter a nearby location';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),

// //                   // Permanent Address Information
// //                   const Text(
// //                     "Permanent Address Information",
// //                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Card(
// //                     color: Colors.grey[900],
// //                     elevation: 4,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                       side: const BorderSide(color: Colors.tealAccent, width: 1),
// //                     ),
// //                     child: Padding(
// //                       padding: const EdgeInsets.all(16.0),
// //                       child: Column(
// //                         children: [
// //                           TextFormField(
// //                             controller: pincode2Controller,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Pincode',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.location_on),
// //                             ),
// //                             keyboardType: TextInputType.number,
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your pincode';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: country2Controller,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Country',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.public),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your country';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: city2Controller,
// //                             decoration: const InputDecoration(
// //                               labelText: 'City',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.location_city),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter your city';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                           const SizedBox(height: 12),
// //                           TextFormField(
// //                             controller: nearby2Controller,
// //                             decoration: const InputDecoration(
// //                               labelText: 'Nearby Location',
// //                               border: OutlineInputBorder(),
// //                               prefixIcon: Icon(Icons.map),
// //                             ),
// //                             validator: (value) {
// //                               if (value == null || value.isEmpty) {
// //                                 return 'Please enter a nearby location';
// //                               }
// //                               return null;
// //                             },
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),

// //                   _buildDropdownField("Citizenship Type", selectedCitizenshipType, citizenshipList, (value) {
// //                     setState(() {
// //                       selectedCitizenshipType = value;
// //                     });
// //                   }),
// //                   _buildDropdownField("Identification Type", selectedIdentificationType, identificationList, (value) {
// //                     setState(() {
// //                       selectedIdentificationType = value;
// //                     });
// //                   }),
// //                   _buildTextField("Identification Number", identityNumberController),
// //                   _buildSSNDisplayField(),
// //                   _buildPhoneField(),
// //                   _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
// //                   _buildIncomeObjectiveSection(incomeObjectiveOptionsFallback),
// //                   _buildIncomeExperienceSection(incomeExperienceOptionsFallback),
// //                   const SizedBox(height: 24),

// //                   // Employment & Financial Information Section
// //                   const Text(
// //                     "Employment & Financial Information",
// //                     style: TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         _buildDropdownField("Occupation Type", selectedOccupationType, occupationList, (value) {
// //                           setState(() {
// //                             selectedOccupationType = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Job Role", selectedJobRole, jobRoleList, (value) {
// //                           setState(() {
// //                             selectedJobRole = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Income Range", selectedIncomeRange, incomeRangeList, (value) {
// //                           setState(() {
// //                             selectedIncomeRange = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Source of Funds", selectedSourceOfFund, sourceOfFundList, (value) {
// //                           setState(() {
// //                             selectedSourceOfFund = value;
// //                           });
// //                         }),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(height: 24),

// //                   // Upload Documents Section
// //                   const Text(
// //                     "Upload Documents",
// //                     style: TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         _buildUploadSection("Government-issued ID"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Photo Upload"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Proof of Address"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Income Certificate"),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 30),
// //                   Center(
// //                     child: SizedBox(
// //                       width: 200,
// //                       child: ElevatedButton.icon(
// //                         onPressed: isLoading ? null : submitForm,
// //                         icon: isLoading
// //                           ? const SizedBox(
// //                               width: 24, height: 24,
// //                               child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
// //                             )
// //                           : const Icon(Icons.check_circle),
// //                         label: Text(isLoading ? "Submitting..." : "Submit KYC"),
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.blueAccent,
// //                           foregroundColor: Colors.white,
// //                           padding: const EdgeInsets.symmetric(vertical: 14),
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(10),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 20),
// //                   if (responseMessage.isNotEmpty)
// //                     Card(
// //                       color: Colors.white,
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(16),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             const Text('Response:', style: TextStyle(fontWeight: FontWeight.bold)),
// //                             const SizedBox(height: 8),
// //                             SelectableText(responseMessage, style: const TextStyle(color: Colors.blueGrey)),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: TextFormField(
// //         controller: controller,
// //         keyboardType: keyboardType,
// //         style: const TextStyle(color: Colors.white),
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         validator: (value) {
// //           if (label != "Identification Number" && (value == null || value.isEmpty)) return 'Required';
// //           return null;
// //         },
// //       ),
// //     );
// //   }

// //   Widget _buildDropdownField(String label, String? selectedValue, List<String> options, Function(String?) onChanged) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: DropdownButtonFormField<String>(
// //         value: selectedValue,
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         dropdownColor: const Color(0xFF2A2A2A),
// //         style: const TextStyle(color: Colors.white),
// //         icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
// //         items: options.map((option) {
// //           return DropdownMenuItem<String>(
// //             value: option,
// //             child: Text(
// //               option.replaceAll('_', ' ').split(' ').map((word) =>
// //                 word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : ''
// //               ).join(' '),
// //               style: const TextStyle(color: Colors.white),
// //             ),
// //           );
// //         }).toList(),
// //         onChanged: onChanged,
// //         validator: (value) => value == null || value.isEmpty ? 'Please select $label' : null,
// //       ),
// //     );
// //   }

// //   Widget _buildDOBField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: GestureDetector(
// //         onTap: _pickDate,
// //         child: AbsorbPointer(
// //           child: TextFormField(
// //             controller: dobController,
// //             style: const TextStyle(color: Colors.white),
// //             decoration: InputDecoration(
// //               labelText: 'Date of Birth',
// //               labelStyle: const TextStyle(color: Colors.white60),
// //               filled: true,
// //               fillColor: const Color(0xFF2A2A2A),
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //               suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
// //             ),
// //             validator: (value) {
// //               if (value == null || value.isEmpty) return 'Please select DOB';
// //               return null;
// //             },
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSSNDisplayField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: GestureDetector(
// //         onTap: _showSSNDialog,
// //         child: Container(
// //           decoration: BoxDecoration(
// //             color: const Color(0xFF2A2A2A),
// //             borderRadius: BorderRadius.circular(10),
// //           ),
// //           child: Row(
// //             children: [
// //               Expanded(
// //                 child: Container(
// //                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //                   child: Text(
// //                     maskedSSN.isEmpty ? "Social Security Number" : maskedSSN,
// //                     style: TextStyle(
// //                       color: maskedSSN.isEmpty ? Colors.white60 : Colors.white,
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.all(12),
// //                 child: GestureDetector(
// //                   onTap: () {
// //                     showDialog(
// //                       context: context,
// //                       builder: (context) => AlertDialog(
// //                         backgroundColor: const Color(0xFF2A2A2A),
// //                         title: const Text('SSN Information', style: TextStyle(color: Colors.white)),
// //                         content: const Text(
// //                           'Your Social Security Number is encrypted and securely stored. Only the last 4 digits are displayed for security purposes.',
// //                           style: TextStyle(color: Colors.white70),
// //                         ),
// //                         actions: [
// //                           TextButton(
// //                             onPressed: () => Navigator.of(context).pop(),
// //                             child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                   child: const Icon(Icons.info_outline, color: Colors.blueAccent, size: 20),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildPhoneField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: const Color(0xFF2A2A2A),
// //           borderRadius: BorderRadius.circular(10),
// //         ),
// //         child: Row(
// //           children: [
// //             // Country Code Dropdown (fixed codes)
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
// //               decoration: const BoxDecoration(
// //                 border: Border(right: BorderSide(color: Colors.white24, width: 1)),
// //               ),
// //               child: DropdownButton<String>(
// //                 value: selectedCountryCode,
// //                 dropdownColor: const Color(0xFF2A2A2A),
// //                 style: const TextStyle(color: Colors.white, fontSize: 16),
// //                 underline: const SizedBox(),
// //                 icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 20),
// //                 items: [
// //                   {'code': '+1', 'flag': '🇺🇸'},
// //                   {'code': '+44', 'flag': '🇬🇧'},
// //                   {'code': '+91', 'flag': '🇮🇳'},
// //                   {'code': '+61', 'flag': '🇦🇺'},
// //                   {'code': '+49', 'flag': '🇩🇪'},
// //                   {'code': '+33', 'flag': '🇫🇷'},
// //                   {'code': '+86', 'flag': '🇨🇳'},
// //                   {'code': '+81', 'flag': '🇯🇵'},
// //                 ].map((country) {
// //                   return DropdownMenuItem<String>(
// //                     value: country['code'],
// //                     child: Row(
// //                       children: [
// //                         Text(country['flag']!, style: const TextStyle(fontSize: 18)),
// //                         const SizedBox(width: 8),
// //                         Text(country['code']!, style: const TextStyle(color: Colors.white)),
// //                       ],
// //                     ),
// //                   );
// //                 }).toList(),
// //                 onChanged: (value) {
// //                   setState(() {
// //                     selectedCountryCode = value;
// //                   });
// //                 },
// //               ),
// //             ),
// //             // Phone Number Input
// //             Expanded(
// //               child: TextFormField(
// //                 controller: phoneController,
// //                 keyboardType: TextInputType.phone,
// //                 style: const TextStyle(color: Colors.white, fontSize: 16),
// //                 decoration: const InputDecoration(
// //                   hintText: '(555) 123-4567',
// //                   hintStyle: TextStyle(color: Colors.white54),
// //                   border: InputBorder.none,
// //                   contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //                 ),
// //                 inputFormatters: [
// //                   FilteringTextInputFormatter.digitsOnly,
// //                   _PhoneNumberFormatter(),
// //                 ],
// //                 validator: (value) {
// //                   if (value == null || value.isEmpty) return 'Enter phone number';
// //                   String digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
// //                   if (digitsOnly.length < 10) return 'Phone number too short';
// //                   return null;
// //                 },
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildIncomeObjectiveSection(List<String> fallbackOptions) {
// //     List<String> options = staticData['investmentObjective']?.map((e) => e['type'].toString()).toList() ?? fallbackOptions;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         _buildDropdownField("Income Objective", selectedIncomeObjective, options, (value) {
// //           setState(() {
// //             selectedIncomeObjective = value;
// //             showOtherIncomeObjective = value == 'OTHER';
// //           });
// //         }),
// //         if (showOtherIncomeObjective)
// //           _buildTextField("Other Income Objective", otherIncomeObjectiveController),
// //       ],
// //     );
// //   }

// //   Widget _buildIncomeExperienceSection(List<String> fallbackOptions) {
// //     List<String> options = staticData['investmentExperience']?.map((e) => e['type'].toString()).toList() ?? fallbackOptions;
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         _buildDropdownField("Income Experience", selectedIncomeExperience, options, (value) {
// //           setState(() {
// //             selectedIncomeExperience = value;
// //             showOtherIncomeExperience = value == 'OTHER';
// //           });
// //         }),
// //         if (showOtherIncomeExperience)
// //           _buildTextField("Other Income Experience", otherIncomeExperienceController),
// //       ],
// //     );
// //   }

// //   Widget _buildUploadSection(String label) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             child: Text(
// //               uploadedFiles[label]!.isNotEmpty
// //                   ? "$label: ${uploadedFiles[label]}"
// //                   : label,
// //               style: const TextStyle(fontSize: 16, color: Colors.white),
// //             ),
// //           ),
// //           ElevatedButton(
// //             onPressed: () => _pickFile(label),
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: const Color(0xFF333333),
// //               foregroundColor: Colors.white,
// //               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
// //             ),
// //             child: const Text("Upload"),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // Phone Number Formatter
// // class _PhoneNumberFormatter extends TextInputFormatter {
// //   @override
// //   TextEditingValue formatEditUpdate(
// //     TextEditingValue oldValue,
// //     TextEditingValue newValue,
// //   ) {
// //     final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
// //     if (digitsOnly.length <= 3) {
// //       return TextEditingValue(
// //         text: '($digitsOnly',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
// //       );
// //     } else if (digitsOnly.length <= 6) {
// //       return TextEditingValue(
// //         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 3),
// //       );
// //     } else if (digitsOnly.length <= 10) {
// //       return TextEditingValue(
// //         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 4),
// //       );
// //     } else {
// //       final truncated = digitsOnly.substring(0, 10);
// //       return TextEditingValue(
// //         text: '(${truncated.substring(0, 3)}) ${truncated.substring(3, 6)}-${truncated.substring(6)}',
// //         selection: const TextSelection.collapsed(offset: 14),
// //       );
// //     }
// //   }
// // }

// // // SSN Input Dialog
// // class SSNInputDialog extends StatefulWidget {
// //   final void Function(String) onSSNEntered;

// //   const SSNInputDialog({Key? key, required this.onSSNEntered}) : super(key: key);

// //   @override
// //   _SSNInputDialogState createState() => _SSNInputDialogState();
// // }

// // class _SSNInputDialogState extends State<SSNInputDialog> {
// //   final TextEditingController _hiddenSSNController = TextEditingController();
// //   bool _isValidSSN = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _hiddenSSNController.addListener(_validateSSN);
// //   }

// //   void _validateSSN() {
// //     String input = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
// //     setState(() {
// //       _isValidSSN = input.length == 9;
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _hiddenSSNController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return AlertDialog(
// //       backgroundColor: const Color(0xFF1E1E1E),
// //       title: const Text(
// //         'Social Security Number',
// //         style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
// //       ),
// //       content: SizedBox(
// //         width: 400,
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text(
// //               'Please enter your 9-digit Social Security Number',
// //               style: TextStyle(color: Colors.white70, fontSize: 16),
// //             ),
// //             const SizedBox(height: 20),
// //             Container(
// //               decoration: BoxDecoration(
// //                 color: const Color(0xFF2A2A2A),
// //                 borderRadius: BorderRadius.circular(12),
// //                 border: Border.all(
// //                   color: _isValidSSN ? Colors.green : Colors.white24,
// //                   width: 2,
// //                 ),
// //               ),
// //               child: TextFormField(
// //                 controller: _hiddenSSNController,
// //                 keyboardType: TextInputType.number,
// //                 obscureText: true,
// //                 style: const TextStyle(
// //                   color: Colors.white,
// //                   fontSize: 18,
// //                   letterSpacing: 2.0,
// //                 ),
// //                 inputFormatters: [
// //                   FilteringTextInputFormatter.digitsOnly,
// //                   LengthLimitingTextInputFormatter(9),
// //                   _SSNFormatter(),
// //                 ],
// //                 decoration: const InputDecoration(
// //                   hintText: '123-45-6789',
// //                   hintStyle: TextStyle(color: Colors.white38),
// //                   border: InputBorder.none,
// //                   contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
// //                   prefixIcon: Icon(Icons.security, color: Colors.white60),
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //             Container(
// //               padding: const EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: Colors.blue.withOpacity(0.1),
// //                 borderRadius: BorderRadius.circular(8),
// //                 border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Icon(Icons.info, color: Colors.blueAccent, size: 20),
// //                   const SizedBox(width: 12),
// //                   Expanded(
// //                     child: const Text(
// //                       'Your SSN is encrypted and securely stored. Only the last 4 digits will be displayed.',
// //                       style: TextStyle(color: Colors.white70, fontSize: 14),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //       actions: [
// //         TextButton(
// //           onPressed: () => Navigator.of(context).pop(),
// //           child: const Text('Cancel', style: TextStyle(color: Colors.white54, fontSize: 16)),
// //         ),
// //         ElevatedButton(
// //           onPressed: _isValidSSN
// //               ? () {
// //                   String cleanSSN = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
// //                   widget.onSSNEntered(cleanSSN);
// //                   Navigator.of(context).pop();
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(
// //                       content: Text('🔒 SSN securely captured'),
// //                       backgroundColor: Colors.green,
// //                       duration: Duration(seconds: 2),
// //                     ),
// //                   );
// //                 }
// //               : null,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: _isValidSSN ? Colors.blueAccent : Colors.grey,
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //           ),
// //           child: const Text('Confirm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // // SSN Formatter
// // class _SSNFormatter extends TextInputFormatter {
// //   @override
// //   TextEditingValue formatEditUpdate(
// //     TextEditingValue oldValue,
// //     TextEditingValue newValue,
// //   ) {
// //     final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
// //     if (digitsOnly.length <= 3) {
// //       return TextEditingValue(
// //         text: digitsOnly,
// //         selection: TextSelection.collapsed(offset: digitsOnly.length),
// //       );
// //     } else if (digitsOnly.length <= 5) {
// //       return TextEditingValue(
// //         text: '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
// //       );
// //     } else if (digitsOnly.length <= 9) {
// //       return TextEditingValue(
// //         text: '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 5)}-${digitsOnly.substring(5)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 2),
// //       );
// //     } else {
// //       final truncated = digitsOnly.substring(0, 9);
// //       return TextEditingValue(
// //         text: '${truncated.substring(0, 3)}-${truncated.substring(3, 5)}-${truncated.substring(5)}',
// //         selection: const TextSelection.collapsed(offset: 11),
// //       );
// //     }
// //   }
// // }

// // // Import necessary packages
// // import 'dart:convert';
// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:intl/intl.dart';
// // import 'package:file_picker/file_picker.dart';

// // const String baseUrl = "http://kyoku.poulastaa.shop:9002";
// // const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVUJKRUNUX1NFUlZFUl9BVVRIRU5USUNBVElPTiIsImlzcyI6InNlbmRlci1taWNyb3NlcnZpY2UiLCJhdWQiOlsicmVjZWl2ZXItbWljcm9zZXJ2aWNlIl0sIkNMQUlNX0tFWSI6IntcInVzZXJJZFwiOjEsXCJ1c2VybmFtZVwiOlwiUG91bGFzdGFhIERhc1wiLFwiZW1haWxcIjpcInBvdWxhc3RhYWRhczJAZ21haWwuY29tXCIsXCJ1c2VyVHlwZVwiOlwiRU1BSUxcIn0iLCJpYXQiOjE3NTEzODc0NDYsImV4cCI6MTc1MTQ3Mzg0Nn0.8OhBEO6GdF4uJ43-vc4AimgXOL2C_WjWAjooxFhYwMg";

// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: KycForm(),
// //   ));
// // }

// // class KycForm extends StatefulWidget {
// //   const KycForm({super.key});

// //   @override
// //   State<KycForm> createState() => _KycFormState();
// // }

// // class _KycFormState extends State<KycForm> {
// //   final _formKey = GlobalKey<FormState>();
// //   bool isLoading = false;

// //   Map<String, dynamic> dropdownData = {};
// //   final TextEditingController phoneController = TextEditingController();
// //   final TextEditingController dobController = TextEditingController();
// //   final TextEditingController identityNumberController = TextEditingController();
// //   final TextEditingController houseNumberController = TextEditingController();
// //   final TextEditingController streetController = TextEditingController();
// //   final TextEditingController cityController = TextEditingController();
// //   final TextEditingController zipController = TextEditingController();
// //   final TextEditingController stateController = TextEditingController();
// //   final TextEditingController countryController = TextEditingController();

// //   int? occupationTypeId, sourceOfFundTypeId, investmentExperienceTypeId, productTypeId, tradingFrequencyTypeId;
// //   int? investmentObjectiveTypeId, genderTypeId, incomeRangeTypeId, maritalStatusTypeId, citizenShipId, identityTypeId;

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchStaticKYCData();
// //   }

// //   Future<void> fetchStaticKYCData() async {
// //     setState(() => isLoading = true);
// //     try {
// //       final response = await http.get(
// //         Uri.parse("$baseUrl/api/v1/user/staticKYC"),
// //         headers: {'Authorization': 'Bearer $bearerToken'},
// //       );
// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         print("GET staticKYC success: $data");
// //         setState(() => dropdownData = data['payload'] ?? {});
// //       } else {
// //         print("GET staticKYC failed: ${response.body}");
// //         showSnackBar("Failed to fetch dropdown data.");
// //       }
// //     } catch (e) {
// //       print("GET staticKYC error: $e");
// //       showSnackBar("Error fetching dropdown data.");
// //     } finally {
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   void showSnackBar(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

// //   Future<void> submitForm() async {
// //     if (!_formKey.currentState!.validate()) return;
// //     final payload = {
// //       "phone": {
// //         "phoneTypeId": 2,
// //         "phoneNumber": phoneController.text
// //       },
// //       "userInfo": {
// //         "occupationType": {"typeId": occupationTypeId},
// //         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
// //         "investmentExperienceTypeId": investmentExperienceTypeId,
// //         "productTypeId": productTypeId,
// //         "tradingFrequencyTypeId": tradingFrequencyTypeId,
// //         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
// //         "bDate": DateTime.tryParse(dobController.text)?.millisecondsSinceEpoch ?? 0,
// //         "genderTypeId": genderTypeId,
// //         "incomeRangeTypeId": incomeRangeTypeId,
// //         "maritalStatusTypeId": maritalStatusTypeId
// //       },
// //       "address": [
// //         {
// //           "typeId": 1,
// //           "citizenShipId": citizenShipId,
// //           "houseNumber": houseNumberController.text,
// //           "street": streetController.text,
// //           "city": cityController.text,
// //           "zipCode": int.tryParse(zipController.text),
// //           "state": stateController.text,
// //           "country": countryController.text
// //         },
// //         {
// //           "typeId": 2,
// //           "citizenShipId": citizenShipId,
// //           "houseNumber": houseNumberController.text,
// //           "street": streetController.text,
// //           "city": cityController.text,
// //           "zipCode": int.tryParse(zipController.text),
// //           "state": stateController.text,
// //           "country": countryController.text
// //         }
// //       ],
// //       "identity": {
// //         "typeId": identityTypeId,
// //         "number": identityNumberController.text
// //       }
// //     };

// //     try {
// //       final response = await http.post(
// //         Uri.parse("http://localhost:9003/api/v1/user/setupKYC"),
// //         headers: {
// //           'Authorization': 'Bearer $bearerToken',
// //           'Content-Type': 'application/json'
// //         },
// //         body: jsonEncode(payload),
// //       );
// //       print("POST setupKYC response: ${response.statusCode} ${response.body}");
// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         showSnackBar("KYC submitted successfully!");
// //       } else {
// //         showSnackBar("Failed to submit KYC.");
// //       }
// //     } catch (e) {
// //       print("POST setupKYC error: $e");
// //       showSnackBar("Error submitting KYC.");
// //     }
// //   }

// //   Widget buildDropdown(String label, List<dynamic>? options, int? selectedValue, Function(int?) onChanged) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: DropdownButtonFormField<int>(
// //         value: selectedValue,
// //         isExpanded: true,
// //         decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
// //         items: options?.map((item) {
// //           return DropdownMenuItem<int>(
// //             value: item['typeId'],
// //             child: Text(item['typeName']),
// //           );
// //         }).toList(),
// //         onChanged: onChanged,
// //         validator: (value) => value == null ? 'Please select $label' : null,
// //       ),
// //     );
// //   }

// //   Widget buildTextField(String label, TextEditingController controller) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: TextFormField(
// //         controller: controller,
// //         decoration: InputDecoration(labelText: label, border: OutlineInputBorder()),
// //         validator: (value) => value == null || value.isEmpty ? 'Required' : null,
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text("KYC Form")),
// //       body: isLoading
// //           ? const Center(child: CircularProgressIndicator())
// //           : SingleChildScrollView(
// //               padding: const EdgeInsets.all(16),
// //               child: Form(
// //                 key: _formKey,
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     const Text("Personal Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                     buildTextField("Phone Number", phoneController),
// //                     buildTextField("Date of Birth (YYYY-MM-DD)", dobController),
// //                     buildDropdown("Gender", dropdownData['genderType'], genderTypeId, (val) => setState(() => genderTypeId = val)),
// //                     buildDropdown("Marital Status", dropdownData['maritalStatusType'], maritalStatusTypeId, (val) => setState(() => maritalStatusTypeId = val)),
// //                     buildDropdown("Income Range", dropdownData['incomeRangeType'], incomeRangeTypeId, (val) => setState(() => incomeRangeTypeId = val)),
// //                     buildDropdown("Occupation", dropdownData['occupationType'], occupationTypeId, (val) => setState(() => occupationTypeId = val)),
// //                     buildDropdown("Source of Fund", dropdownData['sourceOfFundType'], sourceOfFundTypeId, (val) => setState(() => sourceOfFundTypeId = val)),
// //                     buildDropdown("Investment Experience", dropdownData['investmentExperienceType'], investmentExperienceTypeId, (val) => setState(() => investmentExperienceTypeId = val)),
// //                     buildDropdown("Product Type", dropdownData['productType'], productTypeId, (val) => setState(() => productTypeId = val)),
// //                     buildDropdown("Trading Frequency", dropdownData['tradingFrequencyType'], tradingFrequencyTypeId, (val) => setState(() => tradingFrequencyTypeId = val)),
// //                     buildDropdown("Investment Objective", dropdownData['investmentObjectiveType'], investmentObjectiveTypeId, (val) => setState(() => investmentObjectiveTypeId = val)),

// //                     const SizedBox(height: 20),
// //                     const Text("Address Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                     buildDropdown("Citizenship", dropdownData['citizenshipType'], citizenShipId, (val) => setState(() => citizenShipId = val)),
// //                     buildTextField("House Number", houseNumberController),
// //                     buildTextField("Street", streetController),
// //                     buildTextField("City", cityController),
// //                     buildTextField("Zip Code", zipController),
// //                     buildTextField("State", stateController),
// //                     buildTextField("Country", countryController),

// //                     const SizedBox(height: 20),
// //                     const Text("Identity Information", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                     buildDropdown("Identity Type", dropdownData['identityType'], identityTypeId, (val) => setState(() => identityTypeId = val)),
// //                     buildTextField("Identity Number", identityNumberController),

// //                     const SizedBox(height: 20),
// //                     Center(
// //                       child: ElevatedButton(
// //                         onPressed: submitForm,
// //                         child: const Text("Submit KYC"),
// //                       ),
// //                     )
// //                   ],
// //                 ),
// //               ),
// //             ),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:intl/intl.dart';
// // import 'package:file_picker/file_picker.dart';

// // void main() {
// //   runApp(MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: KYCVerificationScreen(),
// //   ));
// // }

// // class KYCVerificationScreen extends StatefulWidget {
// //   @override
// //   _KYCVerificationScreenState createState() => _KYCVerificationScreenState();
// // }

// // class _KYCVerificationScreenState extends State<KYCVerificationScreen> {
// //   final _formKey = GlobalKey<FormState>();

// //   // Controllers for text fields
// //   final TextEditingController fullNameController = TextEditingController();
// //   final TextEditingController dobController = TextEditingController();
// //   final TextEditingController currentPincodeController = TextEditingController();
// //   final TextEditingController currentCountryController = TextEditingController();
// //   final TextEditingController currentCityController = TextEditingController();
// //   final TextEditingController currentNearbyController = TextEditingController();
// //   final TextEditingController permanentPincodeController = TextEditingController();
// //   final TextEditingController permanentCountryController = TextEditingController();
// //   final TextEditingController permanentCityController = TextEditingController();
// //   final TextEditingController permanentNearbyController = TextEditingController();
// //   final TextEditingController emailController = TextEditingController();
// //   final TextEditingController phoneController = TextEditingController();
// //   final TextEditingController otherIncomeObjectiveController = TextEditingController();
// //   final TextEditingController otherIncomeExperienceController = TextEditingController();

// //   // Dropdown selections
// //   String? selectedGender;
// //   String? selectedMaritalStatus;
// //   String? selectedCitizenshipType;
// //   String? selectedIdentificationType;
// //   String? selectedIncomeObjective;
// //   String? selectedIncomeExperience;
// //   String? selectedOccupationType;
// //   String? selectedJobRole;
// //   String? selectedIncomeRange;
// //   String? selectedSourceOfFund;

// //   // Country code for phone
// //   String selectedCountryCode = '+1';
// //   final List<Map<String, String>> countryCodes = [
// //     {'flag': '🇺🇸', 'code': '+1'},
// //     {'flag': '🇬🇧', 'code': '+44'},
// //     {'flag': '🇮🇳', 'code': '+91'},
// //   ];

// //   // Options for dropdowns
// //   final List<String> genderOptions = ['male', 'female', 'other'];
// //   final List<String> maritalStatusOptions = ['single', 'married', 'divorced', 'widowed', 'other'];
// //   final List<String> citizenshipTypeOptions = ['citizen', 'permanent_resident', 'non_resident'];
// //   final List<String> identificationTypeOptions = ['passport', 'driver_license', 'national_id'];
// //   final List<String> incomeObjectiveOptions = ['Investment', 'Savings', 'Other'];
// //   final List<String> incomeExperienceOptions = ['Beginner', 'Intermediate', 'Expert', 'Other'];
// //   final List<String> occupationTypeOptions = ['Salaried', 'Self_employed', 'Student', 'Retired'];
// //   final List<String> jobRoleOptions = ['Engineer', 'Doctor', 'Teacher', 'Manager', 'Other'];
// //   final List<String> incomeRangeOptions = ['< \$20,000', '\$20,000 - \$50,000', '\$50,000 - \$100,000', '>\$100,000'];
// //   final List<String> sourceOfFundOptions = ['Salary', 'Business', 'Inheritance', 'Investments', 'Other'];

// //   bool showOtherIncomeObjective = false;
// //   bool showOtherIncomeExperience = false;

// //   int? age;
// //   String maskedSSN = '';
// //   String fullSSN = '';

// //   // Track uploaded file names
// //   Map<String, String> uploadedFiles = {
// //     'Government-issued ID': '',
// //     'Photo Upload': '',
// //     'Proof of Address': '',
// //     'Income Certificate': '',
// //   };

// //   @override
// //   void dispose() {
// //     fullNameController.dispose();
// //     dobController.dispose();
// //     currentPincodeController.dispose();
// //     currentCountryController.dispose();
// //     currentCityController.dispose();
// //     currentNearbyController.dispose();
// //     permanentPincodeController.dispose();
// //     permanentCountryController.dispose();
// //     permanentCityController.dispose();
// //     permanentNearbyController.dispose();
// //     emailController.dispose();
// //     phoneController.dispose();
// //     otherIncomeObjectiveController.dispose();
// //     otherIncomeExperienceController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _pickDate() async {
// //     DateTime initialDate = DateTime.now().subtract(Duration(days: 365 * 20));
// //     DateTime firstDate = DateTime(1900);
// //     DateTime lastDate = DateTime.now();
// //     DateTime? pickedDate = await showDatePicker(
// //       context: context,
// //       initialDate: initialDate,
// //       firstDate: firstDate,
// //       lastDate: lastDate,
// //     );
// //     if (pickedDate != null) {
// //       String formatted = DateFormat('yyyy-MM-dd').format(pickedDate);
// //       setState(() {
// //         dobController.text = formatted;
// //         DateTime today = DateTime.now();
// //         int calculatedAge = today.year - pickedDate.year;
// //         if (today.month < pickedDate.month || (today.month == pickedDate.month && today.day < pickedDate.day)) {
// //           calculatedAge--;
// //         }
// //         age = calculatedAge;
// //       });
// //     }
// //   }

// //   Future<void> _pickFile(String label) async {
// //     FilePickerResult? result = await FilePicker.platform.pickFiles(
// //       type: FileType.custom,
// //       allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
// //     );
// //     if (result != null) {
// //       PlatformFile file = result.files.first;
// //       setState(() {
// //         uploadedFiles[label] = file.name;
// //       });
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('$label selected: ${file.name}'), duration: Duration(seconds: 2)),
// //       );
// //     }
// //   }

// //   void _showSSNDialog() {
// //     showDialog(
// //       context: context,
// //       builder: (context) => SSNInputDialog(
// //         onSSNEntered: (String ssn) {
// //           setState(() {
// //             fullSSN = ssn;
// //             maskedSSN = '***-**-${ssn.substring(5)}';
// //           });
// //         },
// //       ),
// //     );
// //   }

// //   void _submitForm() {
// //     if (_formKey.currentState!.validate()) {
// //       // Gather form data or send to backend
// //       print('Full Name: ${fullNameController.text}');
// //       print('DOB: ${dobController.text}');
// //       print('Age: $age');
// //       print('Gender: $selectedGender');
// //       print('Marital Status: $selectedMaritalStatus');
// //       print('Current Address: ${currentCityController.text}, ${currentCountryController.text}, ${currentPincodeController.text}, Nearby: ${currentNearbyController.text}');
// //       print('Permanent Address: ${permanentCityController.text}, ${permanentCountryController.text}, ${permanentPincodeController.text}, Nearby: ${permanentNearbyController.text}');
// //       print('Citizenship Type: $selectedCitizenshipType');
// //       print('Identification Type: $selectedIdentificationType');
// //       print('SSN (last4): $maskedSSN');
// //       print('Email: ${emailController.text}');
// //       print('Country Code: $selectedCountryCode, Phone: ${phoneController.text}');
// //       print('Income Objective: $selectedIncomeObjective, Other: ${otherIncomeObjectiveController.text}');
// //       print('Income Experience: $selectedIncomeExperience, Other: ${otherIncomeExperienceController.text}');
// //       print('Occupation Type: $selectedOccupationType, Job Role: $selectedJobRole');
// //       print('Income Range: $selectedIncomeRange');
// //       print('Source of Funds: $selectedSourceOfFund');
// //       uploadedFiles.forEach((key, value) {
// //         print('$key: $value');
// //       });

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('KYC Form submitted successfully!'), backgroundColor: Colors.green),
// //       );
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFF121212),
// //       appBar: AppBar(
// //         title: const Text("KYC Verification"),
// //         centerTitle: true,
// //         backgroundColor: Colors.transparent,
// //         elevation: 0,
// //       ),
// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(20),
// //         child: Center(
// //           child: Container(
// //             constraints: const BoxConstraints(maxWidth: 600),
// //             child: Form(
// //               key: _formKey,
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   const Text(
// //                     "Information Required for KYC Process",
// //                     style: TextStyle(
// //                       fontSize: 22,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 16),

// //                   // Personal Information Section
// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         _buildTextField("Full Name", fullNameController),
// //                         _buildDOBField(),
// //                         if (age != null)
// //                           Padding(
// //                             padding: const EdgeInsets.symmetric(vertical: 4),
// //                             child: Text(
// //                               "Calculated Age: $age years",
// //                               style: const TextStyle(
// //                                 fontSize: 16,
// //                                 color: Colors.white70,
// //                               ),
// //                             ),
// //                           ),
// //                         _buildDropdownField("Gender", selectedGender, genderOptions, (value) {
// //                           setState(() {
// //                             selectedGender = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Marital Status", selectedMaritalStatus, maritalStatusOptions, (value) {
// //                           setState(() {
// //                             selectedMaritalStatus = value;
// //                           });
// //                         }),

// //                         const SizedBox(height: 20),
// //                         const Text(
// //                           "Current Address Information",
// //                           style: TextStyle(
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.white,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         Card(
// //                           color: Colors.grey[900],
// //                           elevation: 4,
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             side: BorderSide(color: Colors.tealAccent, width: 1),
// //                           ),
// //                           child: Padding(
// //                             padding: const EdgeInsets.all(16.0),
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 TextFormField(
// //                                   controller: currentPincodeController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Pincode',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.location_on),
// //                                   ),
// //                                   keyboardType: TextInputType.number,
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your pincode';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: currentCountryController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Country',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.public),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your country';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: currentCityController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'City',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.location_city),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your city';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: currentNearbyController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Nearby Location',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.map),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter a nearby location';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ),
// //                         const SizedBox(height: 20),

// //                         const Text(
// //                           "Permanent Address Information",
// //                           style: TextStyle(
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: Colors.white,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 10),
// //                         Card(
// //                           color: Colors.grey[900],
// //                           elevation: 4,
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             side: BorderSide(color: Colors.tealAccent, width: 1),
// //                           ),
// //                           child: Padding(
// //                             padding: const EdgeInsets.all(16.0),
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 TextFormField(
// //                                   controller: permanentPincodeController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Pincode',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.location_on),
// //                                   ),
// //                                   keyboardType: TextInputType.number,
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your pincode';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: permanentCountryController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Country',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.public),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your country';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: permanentCityController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'City',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.location_city),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter your city';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                                 const SizedBox(height: 12),

// //                                 TextFormField(
// //                                   controller: permanentNearbyController,
// //                                   decoration: InputDecoration(
// //                                     labelText: 'Nearby Location',
// //                                     border: OutlineInputBorder(),
// //                                     prefixIcon: Icon(Icons.map),
// //                                   ),
// //                                   validator: (value) {
// //                                     if (value == null || value.isEmpty) {
// //                                       return 'Please enter a nearby location';
// //                                     }
// //                                     return null;
// //                                   },
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ),
// //                         const SizedBox(height: 20),

// //                         _buildDropdownField("Citizenship Type", selectedCitizenshipType, citizenshipTypeOptions, (value) {
// //                           setState(() {
// //                             selectedCitizenshipType = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Identification Type", selectedIdentificationType, identificationTypeOptions, (value) {
// //                           setState(() {
// //                             selectedIdentificationType = value;
// //                           });
// //                         }),

// //                         // SSN Display Field
// //                         _buildSSNDisplayField(),

// //                         // Phone Field
// //                         _buildPhoneField(),

// //                         _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
// //                         _buildIncomeObjectiveSection(),
// //                         _buildIncomeExperienceSection(),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),

// //                   // Employment & Financial Information Section
// //                   const Text(
// //                     "Employment & Financial Information",
// //                     style: TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),

// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         _buildDropdownField("Occupation Type", selectedOccupationType, occupationTypeOptions, (value) {
// //                           setState(() {
// //                             selectedOccupationType = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Job Role", selectedJobRole, jobRoleOptions, (value) {
// //                           setState(() {
// //                             selectedJobRole = value;
// //                           });
// //                         }),
// //                         _buildDropdownField("Income Range", selectedIncomeRange, incomeRangeOptions, (value) {
// //                           setState(() {
// //                             selectedIncomeRange = value;
// //                           });
// //                         }),

// //                         _buildDropdownField("Source of Funds", selectedSourceOfFund, sourceOfFundOptions, (value) {
// //                           setState(() {
// //                             selectedSourceOfFund = value;
// //                           });
// //                         }),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 24),
// //                   const Text(
// //                     "Upload Documents",
// //                     style: TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),

// //                   Container(
// //                     padding: const EdgeInsets.all(20),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF1E1E1E),
// //                       borderRadius: BorderRadius.circular(12),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.4),
// //                           blurRadius: 10,
// //                           offset: const Offset(0, 4),
// //                         ),
// //                       ],
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         _buildUploadSection("Government-issued ID"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Photo Upload"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Proof of Address"),
// //                         const Divider(height: 20, color: Colors.white24),
// //                         _buildUploadSection("Income Certificate"),
// //                       ],
// //                     ),
// //                   ),

// //                   const SizedBox(height: 30),
// //                   Center(
// //                     child: SizedBox(
// //                       width: 200,
// //                       child: ElevatedButton.icon(
// //                         onPressed: _submitForm,
// //                         icon: const Icon(Icons.check_circle),
// //                         label: const Text("Submit KYC"),
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: Colors.blueAccent,
// //                           foregroundColor: Colors.white,
// //                           padding: const EdgeInsets.symmetric(vertical: 14),
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(10),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 40),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildIncomeObjectiveSection() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             "Income Objective",
// //             style: TextStyle(
// //               fontWeight: FontWeight.bold,
// //               color: Colors.white60,
// //               fontSize: 16,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           DropdownButtonFormField<String>(
// //             value: selectedIncomeObjective,
// //             decoration: InputDecoration(
// //               filled: true,
// //               fillColor: const Color(0xFF2A2A2A),
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //             ),
// //             dropdownColor: const Color(0xFF2A2A2A),
// //             style: const TextStyle(color: Colors.white),
// //             icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
// //             items: incomeObjectiveOptions
// //                 .map((label) => DropdownMenuItem<String>(
// //                       value: label,
// //                       child: Text(
// //                         label,
// //                         style: const TextStyle(color: Colors.white),
// //                       ),
// //                     ))
// //                 .toList(),
// //             onChanged: (value) {
// //               setState(() {
// //                 selectedIncomeObjective = value;
// //                 showOtherIncomeObjective = (selectedIncomeObjective == 'Other');
// //               });
// //             },
// //             validator: (value) {
// //               if (value == null || value.isEmpty) return 'Please select income objective';
// //               return null;
// //             },
// //           ),
// //           if (showOtherIncomeObjective) ...[
// //             const SizedBox(height: 8.0),
// //             TextFormField(
// //               controller: otherIncomeObjectiveController,
// //               style: const TextStyle(color: Colors.white),
// //               decoration: InputDecoration(
// //                 labelText: "Please specify",
// //                 labelStyle: const TextStyle(color: Colors.white60),
// //                 filled: true,
// //                 fillColor: const Color(0xFF2A2A2A),
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(10),
// //                   borderSide: BorderSide.none,
// //                 ),
// //                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //               ),
// //               validator: (value) {
// //                 if (showOtherIncomeObjective && (value == null || value.isEmpty)) {
// //                   return 'Please specify income objective';
// //                 }
// //                 return null;
// //               },
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildIncomeExperienceSection() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             "Income Experience",
// //             style: TextStyle(
// //               fontWeight: FontWeight.bold,
// //               color: Colors.white60,
// //               fontSize: 16,
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           DropdownButtonFormField<String>(
// //             value: selectedIncomeExperience,
// //             decoration: InputDecoration(
// //               filled: true,
// //               fillColor: const Color(0xFF2A2A2A),
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //             ),
// //             dropdownColor: const Color(0xFF2A2A2A),
// //             style: const TextStyle(color: Colors.white),
// //             icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
// //             items: incomeExperienceOptions
// //                 .map((label) => DropdownMenuItem<String>(
// //                       value: label,
// //                       child: Text(
// //                         label,
// //                         style: const TextStyle(color: Colors.white),
// //                       ),
// //                     ))
// //                 .toList(),
// //             onChanged: (value) {
// //               setState(() {
// //                 selectedIncomeExperience = value;
// //                 showOtherIncomeExperience = (selectedIncomeExperience == 'Other');
// //               });
// //             },
// //             validator: (value) {
// //               if (value == null || value.isEmpty) return 'Please select income experience';
// //               return null;
// //             },
// //           ),
// //           if (showOtherIncomeExperience) ...[
// //             const SizedBox(height: 8.0),
// //             TextFormField(
// //               controller: otherIncomeExperienceController,
// //               style: const TextStyle(color: Colors.white),
// //               decoration: InputDecoration(
// //                 labelText: "Please specify",
// //                 labelStyle: const TextStyle(color: Colors.white60),
// //                 filled: true,
// //                 fillColor: const Color(0xFF2A2A2A),
// //                 border: OutlineInputBorder(
// //                   borderRadius: BorderRadius.circular(10),
// //                   borderSide: BorderSide.none,
// //                 ),
// //                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //               ),
// //               validator: (value) {
// //                 if (showOtherIncomeExperience && (value == null || value.isEmpty)) {
// //                   return 'Please specify income experience';
// //                 }
// //                 return null;
// //               },
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTextField(String label, TextEditingController controller,
// //       {TextInputType keyboardType = TextInputType.text}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: TextFormField(
// //         controller: controller,
// //         keyboardType: keyboardType,
// //         style: const TextStyle(color: Colors.white),
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         validator: (value) {
// //           if (value == null || value.isEmpty) return 'Required';
// //           return null;
// //         },
// //       ),
// //     );
// //   }

// //   Widget _buildDropdownField(String label, String? selectedValue, List<String> options, Function(String?) onChanged) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: DropdownButtonFormField<String>(
// //         value: selectedValue,
// //         decoration: InputDecoration(
// //           labelText: label,
// //           labelStyle: const TextStyle(color: Colors.white60),
// //           filled: true,
// //           fillColor: const Color(0xFF2A2A2A),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(10),
// //             borderSide: BorderSide.none,
// //           ),
// //           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         ),
// //         dropdownColor: const Color(0xFF2A2A2A),
// //         style: const TextStyle(color: Colors.white),
// //         icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
// //         items: options.map((option) {
// //           String text = option.replaceAll('_', ' ').toLowerCase().split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
// //           return DropdownMenuItem<String>(
// //             value: option,
// //             child: Text(text, style: const TextStyle(color: Colors.white)),
// //           );
// //         }).toList(),
// //         onChanged: onChanged,
// //         validator: (value) {
// //           if (value == null || value.isEmpty) return 'Please select $label';
// //           return null;
// //         },
// //       ),
// //     );
// //   }

// //   Widget _buildDOBField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: GestureDetector(
// //         onTap: _pickDate,
// //         child: AbsorbPointer(
// //           child: TextFormField(
// //             controller: dobController,
// //             style: const TextStyle(color: Colors.white),
// //             decoration: InputDecoration(
// //               labelText: 'Date of Birth',
// //               labelStyle: const TextStyle(color: Colors.white60),
// //               filled: true,
// //               fillColor: const Color(0xFF2A2A2A),
// //               border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //                 borderSide: BorderSide.none,
// //               ),
// //               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //               suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
// //             ),
// //             validator: (value) {
// //               if (value == null || value.isEmpty) return 'Please select DOB';
// //               return null;
// //             },
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSSNDisplayField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: GestureDetector(
// //         onTap: _showSSNDialog,
// //         child: Container(
// //           decoration: BoxDecoration(
// //             color: const Color(0xFF2A2A2A),
// //             borderRadius: BorderRadius.circular(10),
// //           ),
// //           child: Row(
// //             children: [
// //               Expanded(
// //                 child: Container(
// //                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //                   child: Text(
// //                     maskedSSN.isEmpty ? "Social Security Number" : maskedSSN,
// //                     style: TextStyle(
// //                       color: maskedSSN.isEmpty ? Colors.white60 : Colors.white,
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.all(12),
// //                 child: GestureDetector(
// //                   onTap: () {
// //                     showDialog(
// //                       context: context,
// //                       builder: (context) => AlertDialog(
// //                         backgroundColor: const Color(0xFF2A2A2A),
// //                         title: const Text(
// //                           'SSN Information',
// //                           style: TextStyle(color: Colors.white),
// //                         ),
// //                         content: const Text(
// //                           'Your Social Security Number is encrypted and securely stored. Only the last 4 digits are displayed for security purposes.',
// //                           style: TextStyle(color: Colors.white70),
// //                         ),
// //                         actions: [
// //                           TextButton(
// //                             onPressed: () => Navigator.of(context).pop(),
// //                             child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                   child: const Icon(
// //                     Icons.info_outline,
// //                     color: Colors.blueAccent,
// //                     size: 20,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildPhoneField() {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: Container(
// //         decoration: BoxDecoration(
// //           color: const Color(0xFF2A2A2A),
// //           borderRadius: BorderRadius.circular(10),
// //         ),
// //         child: Row(
// //           children: [
// //             // Country Code Dropdown
// //             Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
// //               decoration: const BoxDecoration(
// //                 border: Border(
// //                   right: BorderSide(color: Colors.white24, width: 1),
// //                 ),
// //               ),
// //               child: DropdownButton<String>(
// //                 value: selectedCountryCode,
// //                 dropdownColor: const Color(0xFF2A2A2A),
// //                 style: const TextStyle(color: Colors.white, fontSize: 16),
// //                 underline: const SizedBox(),
// //                 icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 20),
// //                 items: countryCodes.map((country) {
// //                   return DropdownMenuItem<String>(
// //                     value: country['code'],
// //                     child: Row(
// //                       mainAxisSize: MainAxisSize.min,
// //                       children: [
// //                         Text(
// //                           country['flag']!,
// //                           style: const TextStyle(fontSize: 18),
// //                         ),
// //                         const SizedBox(width: 8),
// //                         Text(
// //                           country['code']!,
// //                           style: const TextStyle(color: Colors.white),
// //                         ),
// //                       ],
// //                     ),
// //                   );
// //                 }).toList(),
// //                 onChanged: (value) {
// //                   setState(() {
// //                     selectedCountryCode = value!;
// //                   });
// //                 },
// //               ),
// //             ),

// //             // Phone Number Input
// //             Expanded(
// //               child: TextFormField(
// //                 controller: phoneController,
// //                 keyboardType: TextInputType.phone,
// //                 style: const TextStyle(color: Colors.white, fontSize: 16),
// //                 decoration: const InputDecoration(
// //                   hintText: '(555) 123-4567',
// //                   hintStyle: TextStyle(color: Colors.white54),
// //                   border: InputBorder.none,
// //                   contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //                 ),
// //                 inputFormatters: [
// //                   FilteringTextInputFormatter.digitsOnly,
// //                   _PhoneNumberFormatter(),
// //                 ],
// //                 validator: (value) {
// //                   if (value == null || value.isEmpty) return 'Enter phone number';
// //                   String digitsOnly = value.replaceAll(RegExp(r'\D'), '');
// //                   if (digitsOnly.length < 10) return 'Phone number too short';
// //                   return null;
// //                 },
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildUploadSection(String label) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             child: Text(
// //               uploadedFiles[label]!.isNotEmpty
// //                   ? "$label: ${uploadedFiles[label]}"
// //                   : label,
// //               style: const TextStyle(
// //                 fontSize: 16,
// //                 color: Colors.white,
// //               ),
// //             ),
// //           ),
// //           ElevatedButton(
// //             onPressed: () => _pickFile(label),
// //             style: ElevatedButton.styleFrom(
// //               backgroundColor: const Color(0xFF333333),
// //               foregroundColor: Colors.white,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(10),
// //               ),
// //             ),
// //             child: const Text("Upload"),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // Phone Number Formatter
// // class _PhoneNumberFormatter extends TextInputFormatter {
// //   @override
// //   TextEditingValue formatEditUpdate(
// //     TextEditingValue oldValue,
// //     TextEditingValue newValue,
// //   ) {
// //     final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
// //     if (digitsOnly.length <= 3) {
// //       return TextEditingValue(
// //         text: '($digitsOnly',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
// //       );
// //     } else if (digitsOnly.length <= 6) {
// //       return TextEditingValue(
// //         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 3),
// //       );
// //     } else if (digitsOnly.length <= 10) {
// //       return TextEditingValue(
// //         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}',
// //         selection: TextSelection.collapsed(offset: digitsOnly.length + 4),
// //       );
// //     } else {
// //       final truncated = digitsOnly.substring(0, 10);
// //       return TextEditingValue(
// //         text: '(${truncated.substring(0, 3)}) ${truncated.substring(3, 6)}-${truncated.substring(6)}',
// //         selection: TextSelection.collapsed(offset: 14),
// //       );
// //     }
// //   }
// // }

// // // SSN Input Dialog
// // class SSNInputDialog extends StatefulWidget {
// //   final void Function(String) onSSNEntered;

// //   const SSNInputDialog({Key? key, required this.onSSNEntered}) : super(key: key);

// //   @override
// //   _SSNInputDialogState createState() => _SSNInputDialogState();
// // }

// // class _SSNInputDialogState extends State<SSNInputDialog> {
// //   final TextEditingController _hiddenSSNController = TextEditingController();
// //   bool _isValidSSN = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _hiddenSSNController.addListener(_validateSSN);
// //   }

// //   void _validateSSN() {
// //     String input = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
// //     setState(() {
// //       _isValidSSN = input.length == 9;
// //     });
// //   }

// //   @override
// //   void dispose() {
// //     _hiddenSSNController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return AlertDialog(
// //       backgroundColor: const Color(0xFF1E1E1E),
// //       title: const Text(
// //         'Social Security Number',
// //         style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
// //       ),
// //       content: SizedBox(
// //         width: 400,
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text(
// //               'Please enter your 9-digit Social Security Number',
// //               style: TextStyle(color: Colors.white70, fontSize: 16),
// //             ),
// //             const SizedBox(height: 20),

// //             // Hidden SSN Input Field
// //             Container(
// //               decoration: BoxDecoration(
// //                 color: const Color(0xFF2A2A2A),
// //                 borderRadius: BorderRadius.circular(12),
// //                 border: Border.all(
// //                   color: _isValidSSN ? Colors.green : Colors.white24,
// //                   width: 2,
// //                 ),
// //               ),
// //               child: TextFormField(
// //                 controller: _hiddenSSNController,
// //                 keyboardType: TextInputType.number,
// //                 obscureText: true,
// //                 style: const TextStyle(
// //                   color: Colors.white,
// //                   fontSize: 18,
// //                   letterSpacing: 2.0,
// //                 ),
// //                 inputFormatters: [
// //                   FilteringTextInputFormatter.digitsOnly,
// //                   LengthLimitingTextInputFormatter(9),
// //                   _SSNFormatter(),
// //                 ],
// //                 decoration: const InputDecoration(
// //                   hintText: '123-45-6789',
// //                   hintStyle: TextStyle(color: Colors.white38),
// //                   border: InputBorder.none,
// //                   contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
// //                   prefixIcon: Icon(Icons.security, color: Colors.white60),
// //                 ),
// //               ),
// //             ),

// //             const SizedBox(height: 16),

// //             // Security Notice
// //             Container(
// //               padding: const EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: Colors.blue.withOpacity(0.1),
// //                 borderRadius: BorderRadius.circular(8),
// //                 border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
// //               ),
// //               child: Row(
// //                 children: [
// //                   const Icon(Icons.info, color: Colors.blueAccent, size: 20),
// //                   const SizedBox(width: 12),
// //                   Expanded(
// //                     child: const Text(
// //                       'Your SSN is encrypted and securely stored. Only the last 4 digits will be displayed.',
// //                       style: TextStyle(color: Colors.white70, fontSize: 14),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //       actions: [
// //         TextButton(
// //           onPressed: () => Navigator.of(context).pop(),
// //           child: const Text(
// //             'Cancel',
// //             style: TextStyle(color: Colors.white54, fontSize: 16),
// //           ),
// //         ),
// //         ElevatedButton(
// //           onPressed: _isValidSSN
// //               ? () {
// //                   String cleanSSN = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
// //                   widget.onSSNEntered(cleanSSN);
// //                   Navigator.of(context).pop();

// //                   // Show confirmation
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     const SnackBar(
// //                       content: Text('🔒 SSN securely captured'),
// //                       backgroundColor: Colors.green,
// //                       duration: Duration(seconds: 2),
// //                     ),
// //                   );
// //                 }
// //               : null,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: _isValidSSN ? Colors.blueAccent : Colors.grey,
// //             foregroundColor: Colors.white,
// //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //           ),
// //           child: const Text(
// //             'Confirm',
// //             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// // // SSN Formatter
// // class _SSNFormatter extends TextInputFormatter {
// //   @override
// //   TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
// //     final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\\d]'), '');
// //     String text = digitsOnly;
// //     if (digitsOnly.length > 3) {
// //       text = digitsOnly.substring(0, 3) + '-' + digitsOnly.substring(3);
// //     }
// //     if (digitsOnly.length > 5) {
// //       text = digitsOnly.substring(0, 3) + '-' + digitsOnly.substring(3, 5) + '-' + digitsOnly.substring(5);
// //     }
// //     if (text.length > 11) {
// //       text = text.substring(0, 11);
// //     }
// //     return TextEditingValue(
// //       text: text,
// //       selection: TextSelection.collapsed(offset: text.length),
// //     );
// //   }
// // }

// // screerner

// // import 'package:flutter/material.dart';

// // void main() {
// //   runApp(StockScreenerApp());
// // }

// // class StockScreenerApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Stock Screener',
// //       theme: ThemeData.dark().copyWith(
// //         colorScheme: ColorScheme.dark(
// //           primary: Colors.blue,
// //           secondary: Colors.blueAccent,
// //         ),
// //         scaffoldBackgroundColor: Colors.black,
// //       ),
// //       home: StockScreenerPage(),
// //       debugShowCheckedModeBanner: false,
// //     );
// //   }
// // }

// // class StockScreenerPage extends StatefulWidget {
// //   @override
// //   _StockScreenerPageState createState() => _StockScreenerPageState();
// // }

// // class _StockScreenerPageState extends State<StockScreenerPage> {
// //   TextEditingController searchController = TextEditingController();
// //   bool isSearching = false;
// //   List<Map<String, dynamic>> filteredStocks = [];

// //   // Filter states
// //   Map<String, bool> selectedFilters = {};
// //   Map<String, dynamic> filterValues = {};

// //   // Enhanced stock data with more financial metrics
// //   final List<Map<String, dynamic>> allStocks = [
// //     {
// //       "name": "AAPL", "fullName": "Apple Inc", "price": 173.50, "change": 2.34,
// //       "volume": 45230000, "avgVolume": 52000000, "marketCap": 2800000000000,
// //       "peRatio": 28.5, "dividendYield": 0.52, "earningsDate": "2024-01-25",
// //       "exDividendDate": "2024-02-09", "sector": "Technology", "analystRating": "Buy",
// //       "weekHigh52": 198.23, "weekLow52": 124.17, "optionsVolume": 125000,
// //       "impliedVolatility": 0.32, "sharesOutstanding": 15728000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 0.87
// //     },
// //     {
// //       "name": "MSFT", "fullName": "Microsoft Corporation", "price": 378.85, "change": 1.45,
// //       "volume": 28450000, "avgVolume": 32000000, "marketCap": 2820000000000,
// //       "peRatio": 32.1, "dividendYield": 0.73, "earningsDate": "2024-01-24",
// //       "exDividendDate": "2024-02-15", "sector": "Technology", "analystRating": "Buy",
// //       "weekHigh52": 384.30, "weekLow52": 213.43, "optionsVolume": 98000,
// //       "impliedVolatility": 0.28, "sharesOutstanding": 7430000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 0.89
// //     },
// //     {
// //       "name": "GOOGL", "fullName": "Alphabet Inc", "price": 140.93, "change": -0.87,
// //       "volume": 25670000, "avgVolume": 28000000, "marketCap": 1750000000000,
// //       "peRatio": 26.8, "dividendYield": 0.0, "earningsDate": "2024-01-30",
// //       "exDividendDate": null, "sector": "Technology", "analystRating": "Buy",
// //       "weekHigh52": 151.55, "weekLow52": 83.45, "optionsVolume": 78000,
// //       "impliedVolatility": 0.35, "sharesOutstanding": 12440000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 0.92
// //     },
// //     {
// //       "name": "TSLA", "fullName": "Tesla Inc", "price": 248.42, "change": 3.21,
// //       "volume": 89450000, "avgVolume": 95000000, "marketCap": 789000000000,
// //       "peRatio": 45.2, "dividendYield": 0.0, "earningsDate": "2024-01-24",
// //       "exDividendDate": null, "sector": "Consumer Cyclical", "analystRating": "Hold",
// //       "weekHigh52": 299.29, "weekLow52": 138.80, "optionsVolume": 234000,
// //       "impliedVolatility": 0.52, "sharesOutstanding": 3178000000,
// //       "maintenanceReq": 40.0, "relativeVolume": 0.94
// //     },
// //     {
// //       "name": "NVDA", "fullName": "Nvidia Corporation", "price": 875.28, "change": 2.89,
// //       "volume": 35670000, "avgVolume": 42000000, "marketCap": 2170000000000,
// //       "peRatio": 65.3, "dividendYield": 0.03, "earningsDate": "2024-02-21",
// //       "exDividendDate": "2024-02-28", "sector": "Technology", "analystRating": "Buy",
// //       "weekHigh52": 974.00, "weekLow52": 180.96, "optionsVolume": 189000,
// //       "impliedVolatility": 0.48, "sharesOutstanding": 2480000000,
// //       "maintenanceReq": 30.0, "relativeVolume": 0.85
// //     },
// //     {
// //       "name": "AMZN", "fullName": "Amazon Inc", "price": 153.40, "change": 1.67,
// //       "volume": 42340000, "avgVolume": 38000000, "marketCap": 1590000000000,
// //       "peRatio": 58.7, "dividendYield": 0.0, "earningsDate": "2024-02-01",
// //       "exDividendDate": null, "sector": "Consumer Cyclical", "analystRating": "Buy",
// //       "weekHigh52": 170.00, "weekLow52": 81.43, "optionsVolume": 145000,
// //       "impliedVolatility": 0.41, "sharesOutstanding": 10360000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 1.11
// //     },
// //     {
// //       "name": "META", "fullName": "Meta Platforms", "price": 484.49, "change": -1.23,
// //       "volume": 18970000, "avgVolume": 22000000, "marketCap": 1230000000000,
// //       "peRatio": 24.1, "dividendYield": 0.35, "earningsDate": "2024-01-31",
// //       "exDividendDate": "2024-03-08", "sector": "Communication Services", "analystRating": "Buy",
// //       "weekHigh52": 531.49, "weekLow52": 88.09, "optionsVolume": 167000,
// //       "impliedVolatility": 0.44, "sharesOutstanding": 2540000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 0.86
// //     },
// //     {
// //       "name": "NFLX", "fullName": "Netflix Inc", "price": 597.37, "change": 0.89,
// //       "volume": 3450000, "avgVolume": 4200000, "marketCap": 265000000000,
// //       "peRatio": 41.8, "dividendYield": 0.0, "earningsDate": "2024-01-23",
// //       "exDividendDate": null, "sector": "Communication Services", "analystRating": "Hold",
// //       "weekHigh52": 700.99, "weekLow52": 271.56, "optionsVolume": 89000,
// //       "impliedVolatility": 0.39, "sharesOutstanding": 443000000,
// //       "maintenanceReq": 25.0, "relativeVolume": 0.82
// //     }
// //   ];

// //   // Filter categories and options
// //   final Map<String, List<Map<String, dynamic>>> filterCategories = {
// //     "Financial": [
// //       {"key": "analystRating", "title": "Analyst Ratings", "type": "select", "options": ["Buy", "Hold", "Sell"]},
// //       {"key": "dividendYield", "title": "Dividend yield", "type": "range", "min": 0.0, "max": 5.0},
// //       {"key": "earningsDate", "title": "Earnings date", "type": "date"},
// //       {"key": "exDividendDate", "title": "Ex-dividend date", "type": "date"},
// //       {"key": "peRatio", "title": "Price-to-earnings ratio", "type": "range", "min": 0.0, "max": 100.0},
// //     ],
// //     "Price": [
// //       {"key": "price", "title": "Share price", "type": "range", "min": 0.0, "max": 1000.0},
// //       {"key": "dailyChange", "title": "Daily % change", "type": "range", "min": -10.0, "max": 10.0},
// //       {"key": "weeklyChange", "title": "Weekly % change", "type": "range", "min": -20.0, "max": 20.0},
// //       {"key": "monthlyChange", "title": "Monthly % change", "type": "range", "min": -50.0, "max": 50.0},
// //       {"key": "yearlyChange", "title": "Yearly % change", "type": "range", "min": -80.0, "max": 200.0},
// //     ],
// //     "Market": [
// //       {"key": "marketCap", "title": "Market cap", "type": "select", "options": ["Small Cap", "Mid Cap", "Large Cap", "Mega Cap"]},
// //       {"key": "sector", "title": "Sector", "type": "select", "options": ["Technology", "Consumer Cyclical", "Communication Services", "Healthcare", "Financial"]},
// //       {"key": "sharesOutstanding", "title": "Shares outstanding", "type": "range", "min": 0.0, "max": 20000000000.0},
// //     ],
// //     "Options": [
// //       {"key": "optionsVolume", "title": "Highest options volume", "type": "range", "min": 0.0, "max": 500000.0},
// //       {"key": "impliedVolatility", "title": "Implied volatility", "type": "range", "min": 0.0, "max": 1.0},
// //       {"key": "optionsAvailable", "title": "Options availability", "type": "toggle"},
// //     ],
// //     "Technical": [
// //       {"key": "avgVolume", "title": "Average volume", "type": "range", "min": 0.0, "max": 100000000.0},
// //       {"key": "volume", "title": "Today's volume", "type": "range", "min": 0.0, "max": 200000000.0},
// //       {"key": "relativeVolume", "title": "Relative volume", "type": "range", "min": 0.0, "max": 2.0},
// //       {"key": "weekHigh52", "title": "52-week high/low", "type": "range", "min": 0.0, "max": 1000.0},
// //     ],
// //     "Margin": [
// //       {"key": "maintenanceReq", "title": "Maintenance requirement ratio", "type": "range", "min": 0.0, "max": 100.0},
// //     ],
// //   };

// //   @override
// //   void initState() {
// //     super.initState();
// //     filteredStocks = List.from(allStocks);
// //   }

// //   void performSearch(String query) {
// //     setState(() {
// //       if (query.isEmpty) {
// //         isSearching = false;
// //         applyFilters();
// //       } else {
// //         isSearching = true;
// //         filteredStocks = allStocks
// //             .where((stock) =>
// //                 stock["name"].toLowerCase().contains(query.toLowerCase()) ||
// //                 stock["fullName"].toLowerCase().contains(query.toLowerCase()))
// //             .toList();
// //       }
// //     });
// //   }

// //   void applyFilters() {
// //     setState(() {
// //       filteredStocks = allStocks.where((stock) {
// //         // Apply all active filters
// //         for (String filterKey in selectedFilters.keys) {
// //           if (selectedFilters[filterKey] == true) {
// //             if (!matchesFilter(stock, filterKey)) {
// //               return false;
// //             }
// //           }
// //         }
// //         return true;
// //       }).toList();
// //     });
// //   }

// //   bool matchesFilter(Map<String, dynamic> stock, String filterKey) {
// //     var filterValue = filterValues[filterKey];
// //     if (filterValue == null) return true;

// //     switch (filterKey) {
// //       case "analystRating":
// //         return stock["analystRating"] == filterValue;
// //       case "sector":
// //         return stock["sector"] == filterValue;
// //       case "marketCap":
// //         double marketCap = stock["marketCap"].toDouble();
// //         switch (filterValue) {
// //           case "Small Cap": return marketCap < 2000000000;
// //           case "Mid Cap": return marketCap >= 2000000000 && marketCap < 10000000000;
// //           case "Large Cap": return marketCap >= 10000000000 && marketCap < 200000000000;
// //           case "Mega Cap": return marketCap >= 200000000000;
// //         }
// //         break;
// //       default:
// //         if (filterValue is RangeValues) {
// //           double value = stock[filterKey]?.toDouble() ?? 0.0;
// //           return value >= filterValue.start && value <= filterValue.end;
// //         }
// //     }
// //     return true;
// //   }

// //   void showFiltersSheet() {
// //     showModalBottomSheet(
// //       context: context,
// //       backgroundColor: Colors.black,
// //       isScrollControlled: true,
// //       builder: (context) => DraggableScrollableSheet(
// //         initialChildSize: 0.9,
// //         maxChildSize: 0.95,
// //         minChildSize: 0.5,
// //         builder: (context, scrollController) => Container(
// //           decoration: BoxDecoration(
// //             color: Colors.black,
// //             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
// //           ),
// //           child: Column(
// //             children: [
// //               // Header
// //               Container(
// //                 padding: EdgeInsets.all(16),
// //                 child: Row(
// //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                   children: [
// //                     GestureDetector(
// //                       onTap: () => Navigator.pop(context),
// //                       child: Icon(Icons.close, color: Colors.white),
// //                     ),
// //                     Text(
// //                       "Filters",
// //                       style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     GestureDetector(
// //                       onTap: () {
// //                         setState(() {
// //                           selectedFilters.clear();
// //                           filterValues.clear();
// //                         });
// //                         applyFilters();
// //                       },
// //                       child: Text(
// //                         "Clear all",
// //                         style: TextStyle(color: Colors.grey, fontSize: 16),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               // Filter content
// //               Expanded(
// //                 child: ListView(
// //                   controller: scrollController,
// //                   children: filterCategories.entries.map((category) {
// //                     return Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Padding(
// //                           padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //                           child: Text(
// //                             category.key,
// //                             style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
// //                           ),
// //                         ),
// //                         ...category.value.map((filter) => _buildFilterItem(filter)).toList(),
// //                         SizedBox(height: 20),
// //                       ],
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               // Bottom button
// //               Container(
// //                 padding: EdgeInsets.all(16),
// //                 child: ElevatedButton(
// //                   onPressed: () {
// //                     Navigator.pop(context);
// //                     applyFilters();
// //                   },
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: Colors.white,
// //                     minimumSize: Size(double.infinity, 50),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(25),
// //                     ),
// //                   ),
// //                   child: Text(
// //                     "Show ${filteredStocks.length} items",
// //                     style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildFilterItem(Map<String, dynamic> filter) {
// //     bool isSelected = selectedFilters[filter["key"]] == true;

// //     return Container(
// //       margin: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
// //       child: ListTile(
// //         title: Text(
// //           filter["title"],
// //           style: TextStyle(color: Colors.white, fontSize: 16),
// //         ),
// //         trailing: Icon(
// //           Icons.chevron_right,
// //           color: Colors.grey,
// //         ),
// //         onTap: () => _showFilterOptions(filter),
// //       ),
// //     );
// //   }

// //   void _showFilterOptions(Map<String, dynamic> filter) {
// //     if (filter["type"] == "select") {
// //       _showSelectFilter(filter);
// //     } else if (filter["type"] == "range") {
// //       _showRangeFilter(filter);
// //     } else if (filter["type"] == "toggle") {
// //       _showToggleFilter(filter);
// //     }
// //   }

// //   void _showSelectFilter(Map<String, dynamic> filter) {
// //     showModalBottomSheet(
// //       context: context,
// //       backgroundColor: Colors.black,
// //       builder: (context) => Container(
// //         padding: EdgeInsets.all(16),
// //         child: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Text(
// //               filter["title"],
// //               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
// //             ),
// //             SizedBox(height: 16),
// //             ...filter["options"].map<Widget>((option) => ListTile(
// //               title: Text(option, style: TextStyle(color: Colors.white)),
// //               trailing: filterValues[filter["key"]] == option
// //                   ? Icon(Icons.check, color: Colors.blue)
// //                   : null,
// //               onTap: () {
// //                 setState(() {
// //                   selectedFilters[filter["key"]] = true;
// //                   filterValues[filter["key"]] = option;
// //                 });
// //                 Navigator.pop(context);
// //               },
// //             )).toList(),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   void _showRangeFilter(Map<String, dynamic> filter) {
// //     RangeValues currentRange = filterValues[filter["key"]] ??
// //         RangeValues(filter["min"], filter["max"]);

// //     showModalBottomSheet(
// //       context: context,
// //       backgroundColor: Colors.black,
// //       builder: (context) => StatefulBuilder(
// //         builder: (context, setModalState) => Container(
// //           padding: EdgeInsets.all(16),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Text(
// //                 filter["title"],
// //                 style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
// //               ),
// //               SizedBox(height: 16),
// //               Text(
// //                 "${currentRange.start.toStringAsFixed(2)} - ${currentRange.end.toStringAsFixed(2)}",
// //                 style: TextStyle(color: Colors.grey, fontSize: 14),
// //               ),
// //               RangeSlider(
// //                 values: currentRange,
// //                 min: filter["min"],
// //                 max: filter["max"],
// //                 divisions: 100,
// //                 activeColor: Colors.blue,
// //                 inactiveColor: Colors.grey,
// //                 onChanged: (values) {
// //                   setModalState(() {
// //                     currentRange = values;
// //                   });
// //                 },
// //               ),
// //               SizedBox(height: 16),
// //               Row(
// //                 children: [
// //                   Expanded(
// //                     child: ElevatedButton(
// //                       onPressed: () => Navigator.pop(context),
// //                       style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
// //                       child: Text("Cancel", style: TextStyle(color: Colors.white)),
// //                     ),
// //                   ),
// //                   SizedBox(width: 16),
// //                   Expanded(
// //                     child: ElevatedButton(
// //                       onPressed: () {
// //                         setState(() {
// //                           selectedFilters[filter["key"]] = true;
// //                           filterValues[filter["key"]] = currentRange;
// //                         });
// //                         Navigator.pop(context);
// //                       },
// //                       style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
// //                       child: Text("Apply", style: TextStyle(color: Colors.white)),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   void _showToggleFilter(Map<String, dynamic> filter) {
// //     setState(() {
// //       selectedFilters[filter["key"]] = !(selectedFilters[filter["key"]] ?? false);
// //       filterValues[filter["key"]] = selectedFilters[filter["key"]];
// //     });
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     int activeFiltersCount = selectedFilters.values.where((v) => v == true).length;

// //     return Scaffold(
// //       backgroundColor: Colors.black,
// //       appBar: AppBar(
// //         backgroundColor: Colors.black,
// //         elevation: 0,
// //         title: Text(
// //           "Stock Screener",
// //           style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
// //         ),
// //         actions: [
// //           if (activeFiltersCount > 0)
// //             Container(
// //               margin: EdgeInsets.only(right: 16),
// //               padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// //               decoration: BoxDecoration(
// //                 color: Colors.blue,
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               child: Text(
// //                 "$activeFiltersCount",
// //                 style: TextStyle(color: Colors.white, fontSize: 12),
// //               ),
// //             ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           // Search Bar
// //           Padding(
// //             padding: const EdgeInsets.all(16.0),
// //             child: Container(
// //               height: 50,
// //               decoration: BoxDecoration(
// //                 color: Color(0xFF2C2C2E),
// //                 borderRadius: BorderRadius.circular(10),
// //               ),
// //               child: TextField(
// //                 controller: searchController,
// //                 style: TextStyle(color: Colors.white),
// //                 decoration: InputDecoration(
// //                   hintText: "Search stocks...",
// //                   hintStyle: TextStyle(color: Colors.grey),
// //                   prefixIcon: Icon(Icons.search, color: Colors.grey),
// //                   border: InputBorder.none,
// //                   contentPadding: EdgeInsets.symmetric(vertical: 15),
// //                 ),
// //                 onChanged: performSearch,
// //               ),
// //             ),
// //           ),

// //           // Filter Button
// //           Padding(
// //             padding: const EdgeInsets.symmetric(horizontal: 16.0),
// //             child: Row(
// //               children: [
// //                 Expanded(
// //                   child: ElevatedButton.icon(
// //                     onPressed: showFiltersSheet,
// //                     icon: Icon(Icons.tune, color: Colors.white),
// //                     label: Text(
// //                       activeFiltersCount > 0
// //                           ? "Filters ($activeFiltersCount)"
// //                           : "Filters",
// //                       style: TextStyle(color: Colors.white),
// //                     ),
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Color(0xFF2C2C2E),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           SizedBox(height: 16),

// //           // Results
// //           Expanded(
// //             child: filteredStocks.isEmpty
// //                 ? Center(
// //                     child: Column(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         Icon(Icons.search_off, color: Colors.grey, size: 48),
// //                         SizedBox(height: 16),
// //                         Text(
// //                           "No stocks match your criteria",
// //                           style: TextStyle(color: Colors.grey, fontSize: 16),
// //                         ),
// //                         Text(
// //                           "Try adjusting your filters",
// //                           style: TextStyle(color: Colors.grey, fontSize: 14),
// //                         ),
// //                       ],
// //                     ),
// //                   )
// //                 : ListView.builder(
// //                     padding: EdgeInsets.symmetric(horizontal: 16),
// //                     itemCount: filteredStocks.length,
// //                     itemBuilder: (context, index) {
// //                       final stock = filteredStocks[index];
// //                       return Container(
// //                         margin: EdgeInsets.only(bottom: 8),
// //                         decoration: BoxDecoration(
// //                           color: Color(0xFF1C1C1E),
// //                           borderRadius: BorderRadius.circular(10),
// //                         ),
// //                         child: ListTile(
// //                           leading: Container(
// //                             width: 40,
// //                             height: 40,
// //                             decoration: BoxDecoration(
// //                               color: Colors.grey[800],
// //                               borderRadius: BorderRadius.circular(8),
// //                             ),
// //                             child: Center(
// //                               child: Text(
// //                                 stock["name"].substring(0, 2),
// //                                 style: TextStyle(
// //                                   color: Colors.white,
// //                                   fontWeight: FontWeight.bold,
// //                                   fontSize: 12,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                           title: Text(
// //                             stock["name"],
// //                             style: TextStyle(
// //                               color: Colors.white,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                           subtitle: Column(
// //                             crossAxisAlignment: CrossAxisAlignment.start,
// //                             children: [
// //                               Text(
// //                                 stock["fullName"],
// //                                 style: TextStyle(color: Colors.grey, fontSize: 12),
// //                               ),
// //                               Text(
// //                                 "P/E: ${stock["peRatio"]} • Vol: ${(stock["volume"] / 1000000).toStringAsFixed(1)}M",
// //                                 style: TextStyle(color: Colors.grey, fontSize: 11),
// //                               ),
// //                             ],
// //                           ),
// //                           trailing: Column(
// //                             mainAxisAlignment: MainAxisAlignment.center,
// //                             crossAxisAlignment: CrossAxisAlignment.end,
// //                             children: [
// //                               Text(
// //                                 "\$${stock["price"].toStringAsFixed(2)}",
// //                                 style: TextStyle(
// //                                   color: Colors.white,
// //                                   fontWeight: FontWeight.bold,
// //                                 ),
// //                               ),
// //                               Container(
// //                                 padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
// //                                 decoration: BoxDecoration(
// //                                   color: stock["change"] >= 0
// //                                       ? Colors.green.withOpacity(0.2)
// //                                       : Colors.red.withOpacity(0.2),
// //                                   borderRadius: BorderRadius.circular(4),
// //                                 ),
// //                                 child: Text(
// //                                   "${stock["change"] >= 0 ? "+" : ""}${stock["change"].toStringAsFixed(2)}%",
// //                                   style: TextStyle(
// //                                     color: stock["change"] >= 0 ? Colors.green : Colors.red,
// //                                     fontSize: 12,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       );
// //                     },
// //                   ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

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
