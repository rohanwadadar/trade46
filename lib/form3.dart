import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'token_storage_service.dart'; // Import the token storage service

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: KycForm(),
  ));
}

const String baseUrl = "http://kyoku.poulastaa.shop:8080";

class KycForm extends StatefulWidget {
  const KycForm({super.key});

  @override
  State<KycForm> createState() => _KycFormState();
}

class _KycFormState extends State<KycForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController identityNumberController = TextEditingController();
  final TextEditingController houseNumber1Controller = TextEditingController();
  final TextEditingController street1Controller = TextEditingController();
  final TextEditingController city1Controller = TextEditingController();
  final TextEditingController zipCode1Controller = TextEditingController();
  final TextEditingController state1Controller = TextEditingController();
  final TextEditingController country1Controller = TextEditingController();
  final TextEditingController houseNumber2Controller = TextEditingController();
  final TextEditingController street2Controller = TextEditingController();
  final TextEditingController city2Controller = TextEditingController();
  final TextEditingController zipCode2Controller = TextEditingController();
  final TextEditingController state2Controller = TextEditingController();
  final TextEditingController country2Controller = TextEditingController();
  final TextEditingController dobController = TextEditingController();

  // Date of Birth
  DateTime? selectedDOB;

  // Dropdown selected values (IDs from static data)
  int? phoneTypeId;
  int? occupationTypeId;
  int? sourceOfFundTypeId;
  int? investmentExperienceTypeId;
  int? productTypeId;
  int? tradingFrequencyTypeId;
  int? investmentObjectiveTypeId;
  int? genderTypeId;
  int? incomeRangeTypeId;
  int? maritalStatusTypeId;
  int? addressTypeId1;
  int? addressTypeId2;
  int? citizenShipId1;
  int? citizenShipId2;
  int? identityTypeId;

  // Dynamic bearer token
  String? bearerToken;

  // Static data from API
  Map<String, List<dynamic>> staticData = {};
  bool isLoading = true;
  String responseMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  // Initialize form with token loading
  Future<void> _initializeForm() async {
    await _loadToken();
    await fetchStaticData();
    _setDefaultAddressValues();
  }

  // Load token from storage
  Future<void> _loadToken() async {
    try {
      final token = await TokenStorageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        setState(() {
          bearerToken = token;
        });
      } else {
        // Handle case where no token is found
        showSnackbar('❌ No authentication token found. Please login again.');
        // Optionally navigate back to login
        Navigator.of(context).pop();
      }
    } catch (e) {
      showSnackbar('❌ Error loading authentication token: $e');
      Navigator.of(context).pop();
    }
  }

  // Set default address values
  void _setDefaultAddressValues() {
    houseNumber1Controller.text = "123";
    street1Controller.text = "Main St";
    city1Controller.text = "Kolkata";
    zipCode1Controller.text = "122334";
    state1Controller.text = "West Bengal";
    country1Controller.text = "India";
    houseNumber2Controller.text = "123";
    street2Controller.text = "Main St";
    city2Controller.text = "Kolkata";
    zipCode2Controller.text = "122334";
    state2Controller.text = "West Bengal";
    country2Controller.text = "India";
  }

  Future<void> fetchStaticData() async {
    if (bearerToken == null) {
      showSnackbar('❌ No authentication token available');
      return;
    }

    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/user/staticKYC'),
        headers: {
          'Authorization': 'Bearer $bearerToken',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 20));

      print('Static Data Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          staticData = {
            'gender': data['genderList'] ?? [],
            'incomeRange': data['incomeRangeList'] ?? [],
            'maritalStatus': data['maritalStatusList'] ?? [],
            'phoneType': data['phoneTypeList'] ?? [],
            'occupation': data['occupationList'] ?? [],
            'sourceOfFund': data['sourceOfIncomeTypeList'] ?? [],
            'investmentExperience': data['investmentExperienceTypeList'] ?? [],
            'investmentObjective': data['investmentObjectiveTypeList'] ?? [],
            'productType': data['productTypeList'] ?? [],
            'tradingFrequency': data['tradingFrequencyList'] ?? [],
            'identityType': data['identificationTypeList'] ?? [],
            'citizenShip': data['citizenShipList'] ?? [],
            'addressType': data['addressTypeList'] ?? [],
          };
          isLoading = false;
        });
      } else if (response.statusCode == 401) {
        // Token might be expired, try to refresh
        await _handleTokenExpiration();
      } else {
        handleErrorResponse(response);
        setState(() => isLoading = false);
      }
    } on SocketException {
      showSnackbar('❌ No Internet Connection');
      setState(() => isLoading = false);
    } on TimeoutException {
      showSnackbar('❌ Connection Timeout');
      setState(() => isLoading = false);
    } on FormatException {
      showSnackbar('❌ Invalid Response Format');
      setState(() => isLoading = false);
    } catch (e) {
      showSnackbar('❌ Unknown error: $e');
      setState(() => isLoading = false);
    }
  }

  // Handle token expiration
  Future<void> _handleTokenExpiration() async {
    try {
      final refreshToken = await TokenStorageService.getRefreshToken();
      if (refreshToken != null) {
        // Implement token refresh logic here
        // For now, just show error and navigate back
        showSnackbar('❌ Session expired. Please login again.');
        await TokenStorageService.clearTokens();
        Navigator.of(context).pop();
      } else {
        showSnackbar('❌ Authentication expired. Please login again.');
        await TokenStorageService.clearTokens();
        Navigator.of(context).pop();
      }
    } catch (e) {
      showSnackbar('❌ Error handling token expiration: $e');
      Navigator.of(context).pop();
    }
  }

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (bearerToken == null) {
      showSnackbar('❌ No authentication token available');
      return;
    }

    setState(() => isLoading = true);
    print("Submitting KYC form...");

    final payload = {
      "phone": {
        "phoneTypeId": phoneTypeId,
        "phoneNumber": phoneController.text,
      },
      "userInfo": {
        "occupationType": {"typeId": occupationTypeId},
        "sourceOfFundType": {"typeId": sourceOfFundTypeId},
        "investmentExperienceTypeId": investmentExperienceTypeId,
        "productTypeId": productTypeId,
        "tradingFrequencyTypeId": tradingFrequencyTypeId,
        "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
        "bDate": selectedDOB?.millisecondsSinceEpoch,
        "genderTypeId": genderTypeId,
        "incomeRangeTypeId": incomeRangeTypeId,
        "maritalStatusTypeId": maritalStatusTypeId,
      },
      "address": [
        {
          "typeId": addressTypeId1,
          "citizenShipId": citizenShipId1,
          "houseNumber": houseNumber1Controller.text,
          "street": street1Controller.text,
          "city": city1Controller.text,
          "zipCode": int.tryParse(zipCode1Controller.text) ?? 0,
          "state": state1Controller.text,
          "country": country1Controller.text,
        },
        {
          "typeId": addressTypeId2,
          "citizenShipId": citizenShipId2,
          "houseNumber": houseNumber2Controller.text,
          "street": street2Controller.text,
          "city": city2Controller.text,
          "zipCode": int.tryParse(zipCode2Controller.text) ?? 0,
          "state": state2Controller.text,
          "country": country2Controller.text,
        }
      ],
      "identity": {
        "typeId": identityTypeId,
        "number": identityNumberController.text,
      }
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/user/setupKYC'),
        headers: {
          'Authorization': 'Bearer $bearerToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 20));

      print('KYC Submit Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        showSnackbar('✅ KYC Submitted Successfully');
        setState(() => responseMessage = 'Success! ${response.body}');
      } else if (response.statusCode == 401) {
        // Token might be expired
        await _handleTokenExpiration();
      } else {
        handleErrorResponse(response);
        setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
      }
    } on SocketException {
      showSnackbar('❌ No Internet Connection');
    } on TimeoutException {
      showSnackbar('❌ Connection Timeout');
    } on FormatException {
      showSnackbar('❌ Invalid Response Format');
    } catch (e) {
      showSnackbar('❌ Unknown error: $e');
    }

    setState(() => isLoading = false);
  }

  void handleErrorResponse(http.Response response) {
    showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}');
  }

  void showSnackbar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
      );
    });
  }
// //final
// //original part2 runnbale but in beta 


// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// void main() {
//   runApp(const MaterialApp(
//     debugShowCheckedModeBanner: false,
//     home: KycForm(),
//   ));
// }

// const String baseUrl = "http://kyoku.poulastaa.shop:8080";
// const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJBVVRIX0FDQ0VTUyIsImlzcyI6ImF1dGgtbWljcm9zZXJ2aWNlIiwiYXVkIjpbImF1dGhvcml6ZWQtbWljcm9zZXJ2aWNlIl0sIkFDQ0VTU19UT0tFTl9LRVkiOiJ7XCJlbWFpbFwiOlwicG91bGFzdGFhZGFzMkBnbWFpbC5jb21cIixcInR5cGVcIjpcIkVNQUlMXCJ9IiwiaWF0IjoxNzUzMjkyNDUyLCJleHAiOjE3NTQxNTY0NTJ9.f5e4xLnMwQe1eygGVbEYgggvid5nqAF_AC8Sd3iLnD4";

// class KycForm extends StatefulWidget {
//   const KycForm({super.key});

//   @override
//   State<KycForm> createState() => _KycFormState();
// }

// class _KycFormState extends State<KycForm> {
//   final _formKey = GlobalKey<FormState>();

//   // Controllers for text fields
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController identityNumberController = TextEditingController();
//   final TextEditingController houseNumber1Controller = TextEditingController();
//   final TextEditingController street1Controller = TextEditingController();
//   final TextEditingController city1Controller = TextEditingController();
//   final TextEditingController zipCode1Controller = TextEditingController();
//   final TextEditingController state1Controller = TextEditingController();
//   final TextEditingController country1Controller = TextEditingController();
//   final TextEditingController houseNumber2Controller = TextEditingController();
//   final TextEditingController street2Controller = TextEditingController();
//   final TextEditingController city2Controller = TextEditingController();
//   final TextEditingController zipCode2Controller = TextEditingController();
//   final TextEditingController state2Controller = TextEditingController();
//   final TextEditingController country2Controller = TextEditingController();
//   final TextEditingController dobController = TextEditingController();

//   // Date of Birth
//   DateTime? selectedDOB;

//   // Dropdown selected values (IDs from static data)
//   int? phoneTypeId;
//   int? occupationTypeId;
//   int? sourceOfFundTypeId;
//   int? investmentExperienceTypeId;
//   int? productTypeId;
//   int? tradingFrequencyTypeId;
//   int? investmentObjectiveTypeId;
//   int? genderTypeId;
//   int? incomeRangeTypeId;
//   int? maritalStatusTypeId;
//   int? addressTypeId1;
//   int? addressTypeId2;
//   int? citizenShipId1;
//   int? citizenShipId2;
//   int? identityTypeId;

//   // Static data from API
//   Map<String, List<dynamic>> staticData = {};
//   bool isLoading = true;
//   String responseMessage = '';

//   @override
//   void initState() {
//     super.initState();
//     fetchStaticData();
//     // Set default address values
//     houseNumber1Controller.text = "123";
//     street1Controller.text = "Main St";
//     city1Controller.text = "Kolkata";
//     zipCode1Controller.text = "122334";
//     state1Controller.text = "West Bengal";
//     country1Controller.text = "India";
//     houseNumber2Controller.text = "123";
//     street2Controller.text = "Main St";
//     city2Controller.text = "Kolkata";
//     zipCode2Controller.text = "122334";
//     state2Controller.text = "West Bengal";
//     country2Controller.text = "India";
//   }

//   Future<void> fetchStaticData() async {
//     setState(() => isLoading = true);
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
//        headers: {'Authorization': 'Bearer $bearerToken'}, // if needed
//       ).timeout(const Duration(seconds: 20));
// print(response.body);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           staticData = {
//             'gender': data['genderList'] ?? [],
//             'incomeRange': data['incomeRangeList'] ?? [],
//             'maritalStatus': data['maritalStatusList'] ?? [],
//             'phoneType': data['phoneTypeList'] ?? [],
//             'occupation': data['occupationList'] ?? [],
//             'sourceOfFund': data['sourceOfIncomeTypeList'] ?? [],
//             'investmentExperience': data['investmentExperienceTypeList'] ?? [],
//             'investmentObjective': data['investmentObjectiveTypeList'] ?? [],
//             'productType': data['productTypeList'] ?? [],
//             'tradingFrequency': data['tradingFrequencyList'] ?? [],
//             'identityType': data['identificationTypeList'] ?? [],
//             'citizenShip': data['citizenShipList'] ?? [],
//             'addressType': data['addressTypeList'] ?? [],
//           };
//           isLoading = false;
//         });
//       } else {
//         handleErrorResponse(response);
//         setState(() => isLoading = false);
//       }
//     } on SocketException {
//       showSnackbar('❌ No Internet Connection');
//       setState(() => isLoading = false);
//     } on TimeoutException {
//       showSnackbar('❌ Connection Timeout');
//       setState(() => isLoading = false);
//     } on FormatException {
//       showSnackbar('❌ Invalid Response Format');
//       setState(() => isLoading = false);
//     } catch (e) {
//       showSnackbar('❌ Unknown error: $e');
//       setState(() => isLoading = false);
//     }
//   }

//   Future<void> submitForm() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => isLoading = true);
// print("called");
// print("called");
// print("called");
// print("called");
// print("called");
//     final payload = {
//       "phone": {
//         "phoneTypeId": phoneTypeId,
//         "phoneNumber": phoneController.text,
//       },
//       "userInfo": {
//         "occupationType": {"typeId": occupationTypeId},
//         "sourceOfFundType": {"typeId": sourceOfFundTypeId},
//         "investmentExperienceTypeId": investmentExperienceTypeId,
//         "productTypeId": productTypeId,
//         "tradingFrequencyTypeId": tradingFrequencyTypeId,
//         "investmentObjectiveType": {"typeId": investmentObjectiveTypeId},
//         "bDate": selectedDOB?.millisecondsSinceEpoch,
//         "genderTypeId": genderTypeId,
//         "incomeRangeTypeId": incomeRangeTypeId,
//         "maritalStatusTypeId": maritalStatusTypeId,
//       },
//       "address": [
//         {
//           "typeId": addressTypeId1,
//           "citizenShipId": citizenShipId1,
//           "houseNumber": houseNumber1Controller.text,
//           "street": street1Controller.text,
//           "city": city1Controller.text,
//           "zipCode": int.tryParse(zipCode1Controller.text) ?? 0,
//           "state": state1Controller.text,
//           "country": country1Controller.text,
//         },
//         {
//           "typeId": addressTypeId2,
//           "citizenShipId": citizenShipId2,
//           "houseNumber": houseNumber2Controller.text,
//           "street": street2Controller.text,
//           "city": city2Controller.text,
//           "zipCode": int.tryParse(zipCode2Controller.text) ?? 0,
//           "state": state2Controller.text,
//           "country": country2Controller.text,
//         }
//       ],
//       "identity": {
//         "typeId": identityTypeId,
//         "number": identityNumberController.text,
//       }
//     };

  

//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
//         headers: {
//           'Authorization': 'Bearer $bearerToken',
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode(payload),
//       ).timeout(const Duration(seconds: 20));

//   print(response.body);
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         showSnackbar('✅ KYC Submitted Successfully');
//         setState(() => responseMessage = 'Success! ${response.body}');
//       } else {
//         handleErrorResponse(response);
//         setState(() => responseMessage = 'Error: ${response.statusCode}\n${response.body}');
//       }
//     } on SocketException {
//       showSnackbar('❌ No Internet Connection');
//     } on TimeoutException {
//       showSnackbar('❌ Connection Timeout');
//     } on FormatException {
//       showSnackbar('❌ Invalid Response Format');
//     } catch (e) {
//       showSnackbar('❌ Unknown error: $e');
//     }

//     setState(() => isLoading = false);
//   }

//   void handleErrorResponse(http.Response response) {
//     showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}\n${response.body}');
//   }

//   void showSnackbar(String message) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
//       );
//     });
//   }

  // UI styling methods (dark theme style)
  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60),
          filled: true,
          fillColor: const Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        validator: isRequired
            ? (value) => (value == null || value.isEmpty) ? 'Please enter $label' : null
            : null,
      ),
    );
  }

  Widget buildDropdownField({
    required String label,
    required List<dynamic> items,
    required int? selectedValue,
    required Function(int?) onChanged,
  }) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text('No options for $label available', style: const TextStyle(color: Colors.red)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<int>(
        value: selectedValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60),
          filled: true,
          fillColor: const Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        dropdownColor: const Color(0xFF2A2A2A),
        style: const TextStyle(color: Colors.white),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
        items: items.map<DropdownMenuItem<int>>((item) {
          final id = item['id'];
          final name = item['type'];
          return DropdownMenuItem<int>(
            value: id,
            child: Text(
              name,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select $label' : null,
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDOB ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF121212),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        selectedDOB = picked;
        dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('KYC Verification'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Information Required for KYC Process",
                    style: TextStyle(
                      fontSize: 22, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Personal Information Section
                  const Text(
                    'Personal Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Gender
                        buildDropdownField(
                          label: 'Gender',
                          items: staticData['gender'] ?? [],
                          selectedValue: genderTypeId,
                          onChanged: (v) => setState(() => genderTypeId = v),
                        ),
                        // Date of Birth
                        GestureDetector(
                          onTap: _pickDate,
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: dobController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Date of Birth',
                                labelStyle: const TextStyle(color: Colors.white60),
                                suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
                                filled: true,
                                fillColor: const Color(0xFF2A2A2A),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select Date of Birth';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        // Marital Status
                        buildDropdownField(
                          label: 'Marital Status',
                          items: staticData['maritalStatus'] ?? [],
                          selectedValue: maritalStatusTypeId,
                          onChanged: (v) => setState(() => maritalStatusTypeId = v),
                        ),
                        // Income Range
                        buildDropdownField(
                          label: 'Income Range',
                          items: staticData['incomeRange'] ?? [],
                          selectedValue: incomeRangeTypeId,
                          onChanged: (v) => setState(() => incomeRangeTypeId = v),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Contact Information Section
                  const Text(
                    'Contact Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Phone Type
                        buildDropdownField(
                          label: 'Phone Type',
                          items: staticData['phoneType'] ?? [],
                          selectedValue: phoneTypeId,
                          onChanged: (v) => setState(() => phoneTypeId = v),
                        ),
                        // Phone Number
                        buildTextField(
                          label: 'Phone Number',
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Professional Information Section
                  const Text(
                    'Professional Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Occupation
                        buildDropdownField(
                          label: 'Occupation',
                          items: staticData['occupation'] ?? [],
                          selectedValue: occupationTypeId,
                          onChanged: (v) => setState(() => occupationTypeId = v),
                        ),
                        // Source of Fund
                        buildDropdownField(
                          label: 'Source of Fund',
                          items: staticData['sourceOfFund'] ?? [],
                          selectedValue: sourceOfFundTypeId,
                          onChanged: (v) => setState(() => sourceOfFundTypeId = v),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Investment Information Section
                  const Text(
                    'Investment Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Investment Experience
                        buildDropdownField(
                          label: 'Investment Experience',
                          items: staticData['investmentExperience'] ?? [],
                          selectedValue: investmentExperienceTypeId,
                          onChanged: (v) => setState(() => investmentExperienceTypeId = v),
                        ),
                        // Product Type
                        buildDropdownField(
                          label: 'Product Type',
                          items: staticData['productType'] ?? [],
                          selectedValue: productTypeId,
                          onChanged: (v) => setState(() => productTypeId = v),
                        ),
                        // Trading Frequency
                        buildDropdownField(
                          label: 'Trading Frequency',
                          items: staticData['tradingFrequency'] ?? [],
                          selectedValue: tradingFrequencyTypeId,
                          onChanged: (v) => setState(() => tradingFrequencyTypeId = v),
                        ),
                        // Investment Objective
                        buildDropdownField(
                          label: 'Investment Objective',
                          items: staticData['investmentObjective'] ?? [],
                          selectedValue: investmentObjectiveTypeId,
                          onChanged: (v) => setState(() => investmentObjectiveTypeId = v),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Primary Address Section
                  const Text(
                    'Primary Address',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Primary Address Type
                        buildDropdownField(
                          label: 'Address Type',
                          items: staticData['addressType'] ?? [],
                          selectedValue: addressTypeId1,
                          onChanged: (v) => setState(() => addressTypeId1 = v),
                        ),
                        // Primary Citizenship
                        buildDropdownField(
                          label: 'Citizenship',
                          items: staticData['citizenShip'] ?? [],
                          selectedValue: citizenShipId1,
                          onChanged: (v) => setState(() => citizenShipId1 = v),
                        ),
                        // House Number 1
                        buildTextField(
                          label: 'House Number',
                          controller: houseNumber1Controller,
                        ),
                        // Street 1
                        buildTextField(
                          label: 'Street',
                          controller: street1Controller,
                        ),
                        // City 1
                        buildTextField(
                          label: 'City',
                          controller: city1Controller,
                        ),
                        // ZIP Code 1
                        buildTextField(
                          label: 'ZIP Code',
                          controller: zipCode1Controller,
                          keyboardType: TextInputType.number,
                        ),
                        // State 1
                        buildTextField(
                          label: 'State',
                          controller: state1Controller,
                        ),
                        // Country 1
                        buildTextField(
                          label: 'Country',
                          controller: country1Controller,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Secondary Address Section
                  const Text(
                    'Secondary Address',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Secondary Address Type
                        buildDropdownField(
                          label: 'Address Type',
                          items: staticData['addressType'] ?? [],
                          selectedValue: addressTypeId2,
                          onChanged: (v) => setState(() => addressTypeId2 = v),
                        ),
                        // Secondary Citizenship
                        buildDropdownField(
                          label: 'Citizenship',
                          items: staticData['citizenShip'] ?? [],
                          selectedValue: citizenShipId2,
                          onChanged: (v) => setState(() => citizenShipId2 = v),
                        ),
                        // House Number 2
                        buildTextField(
                          label: 'House Number',
                          controller: houseNumber2Controller,
                        ),
                        // Street 2
                        buildTextField(
                          label: 'Street',
                          controller: street2Controller,
                        ),
                        // City 2
                        buildTextField(
                          label: 'City',
                          controller: city2Controller,
                        ),
                        // ZIP Code 2
                        buildTextField(
                          label: 'ZIP Code',
                          controller: zipCode2Controller,
                          keyboardType: TextInputType.number,
                        ),
                        // State 2
                        buildTextField(
                          label: 'State',
                          controller: state2Controller,
                        ),
                        // Country 2
                        buildTextField(
                          label: 'Country',
                          controller: country2Controller,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Identity Section
                  const Text(
                    'Identity Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Identity Type
                        buildDropdownField(
                          label: 'Identity Type',
                          items: staticData['identityType'] ?? [],
                          selectedValue: identityTypeId,
                          onChanged: (v) => setState(() => identityTypeId = v),
                        ),
                        // Identity Number
                        buildTextField(
                          label: 'Identity Number',
                          controller: identityNumberController,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitForm,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit KYC', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
              
              // Response Message
              if (responseMessage.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Response:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          responseMessage,
                          style: const TextStyle(color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  ),
                ),
                  // Center(
                  //   child: SizedBox(
                  //     width: 200,
                  //     child: ElevatedButton.icon(
                  //       onPressed: isLoading ? null : submitForm,
                  //       icon: const Icon(Icons.check_circle),
                  //       label: const Text('Submit KYC'),
                  //       style: ElevatedButton.styleFrom(
                  //         backgroundColor: Colors.blueAccent,
                  //         foregroundColor: Colors.white,
                  //         padding: const EdgeInsets.symmetric(vertical: 14),
                  //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(height: 20),

                  // // Response Message
                  // if (responseMessage.isNotEmpty)
                  //   Card(
                  //     color: Colors.grey[850],
                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  //     child: Padding(
                  //       padding: const EdgeInsets.all(16),
                  //       child: Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           const Text(
                  //             'Response:',
                  //             style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  //           ),
                  //           const SizedBox(height: 8),
                  //           SelectableText(
                  //             responseMessage,
                  //             style: const TextStyle(color: Colors.blueGrey),
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    identityNumberController.dispose();
    houseNumber1Controller.dispose();
    street1Controller.dispose();
    city1Controller.dispose();
    zipCode1Controller.dispose();
    state1Controller.dispose();
    country1Controller.dispose();
    houseNumber2Controller.dispose();

    
    street2Controller.dispose();
    city2Controller.dispose();
    zipCode2Controller.dispose();
    state2Controller.dispose();
    country2Controller.dispose();
    dobController.dispose();
    super.dispose();
  }
}












