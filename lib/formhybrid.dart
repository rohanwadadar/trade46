// // Import necessary packages
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/services.dart';
// import 'screener.dart';

// // Replace with your base URL and token
// const String baseUrl = "http://kyoku.poulastaa.shop:9002";
// const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVUJKRUNUX1NFUlZFUl9BVVRIRU5USUNBVElPTiIsImlzcyI6InNlbmRlci1taWNyb3NlcnZpY2UiLCJhdWQiOlsicmVjZWl2ZXIgbWljcm9zZXJ2aWNlIl0sIkNMQUlNX0tFWSI6IntcInVzZXJJZFwiOjEsXCJ1c2VybmFtZVwiOlwiUG91bGFzdGFhIERhc1wiLFwiZW1haWxcIjpcInBvdWxhc3RhYWRhczJAZ21haWwuY29tXCIsXCJ1c2VyVHlwZVwiOlwiRU1BSUxcIn0iLCJpYXQiOjE3NTE1NTk2NzYsImV4cCI6MTc1MTY0NjA3Nn0.hiKpudwrjWsW1DbtUdcU9ZoV_ZxHqqtZR_UDu6Ox6tk";

// void main() {
//   runApp(const MaterialApp(
//     debugShowCheckedModeBanner: false,
//     home: FormPage(),
//   ));
// }

// class FormPage extends StatefulWidget {
//   const FormPage({super.key});

//   @override
//   State<FormPage> createState() => _FormPageState();
// }

// class _FormPageState extends State<FormPage> {
//   final _formKey = GlobalKey<FormState>();

//   // Controllers for text fields (personal info)
//   final TextEditingController fullNameController = TextEditingController();
//   final TextEditingController dobController = TextEditingController();
//   final TextEditingController pincodeController = TextEditingController();
//   final TextEditingController countryController = TextEditingController();
//   final TextEditingController cityController = TextEditingController();
//   final TextEditingController nearbyLocationController = TextEditingController();
//   final TextEditingController pincode2Controller = TextEditingController();
//   final TextEditingController country2Controller = TextEditingController();
//   final TextEditingController city2Controller = TextEditingController();
//   final TextEditingController nearby2Controller = TextEditingController();
//   final TextEditingController citizenshipController = TextEditingController();
//   final TextEditingController ssnController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController identityNumberController = TextEditingController();
//   final TextEditingController otherIncomeObjectiveController = TextEditingController();
//   final TextEditingController otherIncomeExperienceController = TextEditingController();

//   // State variables
//   String realSSN = '';
//   String? selectedCountryCode = '+1';
//   DateTime? selectedDOB;
//   int? age;
//   String maskedSSN = "";

//   String? capturedSSN;
//   // Dropdown selected values (from staticData)
//   String? selectedGender;
//   String? selectedIncomeRange;
//   String? selectedMaritalStatus;
//   String? selectedOccupationType;
//   String? selectedJobRole;
//   String? selectedSourceOfFund;
//   String? selectedIdentificationType;
//   String? selectedCitizenshipType;
//   String? selectedIncomeObjective;
//   String? selectedIncomeExperience;

//   // Show/hide Other text fields
//   bool showOtherIncomeObjective = false;
//   bool showOtherIncomeExperience = false;

//   // Uploaded files map
//   Map<String, String> uploadedFiles = {
//     "Government-issued ID": "",
//     "Photo Upload": "",
//     "Proof of Address": "",
//     "Income Certificate": "",
//   };

//   // Static lists for fallback
//   final List<String> genderOptionsFallback = ['MALE', 'FEMALE', 'OTHER'];
//   final List<String> maritalStatusOptionsFallback = ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'];
//   final List<String> identificationTypeOptionsFallback = ['PASSPORT', 'DRIVING_LICENSE', 'VOTER_ID', 'PAN_CARD', 'ADHAAR_CARD'];
//   final List<String> citizenshipTypeOptionsFallback = ['DOMESTIC_CITIZEN', 'RESIDENT_FOREIGNER', 'NON_RESIDENT_CITIZEN', 'NON_RESIDENT_FOREIGNER', 'DUAL_CITIZEN', 'STATELESS_PERSON', 'DIPLOMAT_EMBASSY_PERSONNEL'];
//   final List<String> occupationTypeOptionsFallback = ['EMPLOYED_PRIVATE_SECTOR', 'EMPLOYED_PUBLIC_SECTOR', 'SELF_EMPLOYED', 'PROFESSIONAL', 'RETIRED', 'UNEMPLOYED_NOT_WORKING', 'SKILLED_SEMI_SKILLED_WORKER', 'AGRICULTURE_ALLIED', 'OTHERS'];
//   final List<String> jobRoleOptionsFallback = [
//     'SOFTWARE_ENGINEER_IT_PROFESSIONAL', 'ACCOUNTANT_AUDITOR', 'MARKETING_SALES_EXECUTIVE',
//     'HUMAN_RESOURCES_PROFESSIONAL', 'OPERATIONS_MANAGER', 'CUSTOMER_SERVICE_REPRESENTATIVE',
//     'ANALYST_CONSULTANT', 'CIVIL_SERVANT', 'POLICE_OFFICER', 'MILITARY_PERSONNEL',
//     'PUBLIC_SCHOOL_TEACHER', 'GOVERNMENT_HEALTH_WORKER', 'BUSINESS_OWNER_ENTREPRENEUR',
//     'CONSULTANT_FREELANCER', 'TRADER_MERCHANT', 'REAL_ESTATE_AGENT', 'INDEPENDENT_CONTRACTOR',
//     'DOCTOR_PHYSICIAN', 'LAWYER_ADVOCATE', 'ARCHITECT', 'ENGINEER_CERTIFIED',
//     'CHARTERED_ACCOUNTANT', 'PHARMACIST', 'RETIRED_GOVERNMENT', 'RETIRED_PRIVATE_SECTOR',
//     'UNEMPLOYED', 'HOMEMAKER', 'STUDENT', 'DEPENDENT', 'ELECTRICIAN', 'PLUMBER', 'CARPENTER',
//     'MECHANIC', 'DRIVER', 'SECURITY_GUARD', 'FARMER', 'FISHERMAN', 'LIVESTOCK_RAISER',
//     'RELIGIOUS_WORKER', 'ARTIST', 'ACTOR', 'MUSICIAN', 'NGO_SOCIAL_WORKER', 'JOURNALIST_MEDIA_PROFESSIONAL'
//   ];
//   final List<String> incomeRangeOptionsFallback = [
//     'LESS_THAN_50K', 'BETWEEN_50K_AND_100K', 'BETWEEN_100K_AND_150K', 'BETWEEN_150K_AND_200K', 'MORE_THAN_200K'
//   ];
//   final List<String> sourceOfFundOptionsFallback = [
//     'SALARY_EMPLOYMENT_INCOME', 'BUSINESS_INCOME_PROFITS', 'SAVINGS_PERSONAL_SAVINGS',
//     'INVESTMENT_INCOME_DIVIDENDS', 'INVESTMENT_INCOME_INTEREST', 'INVESTMENT_INCOME_CAPITAL_GAINS',
//     'INHERITANCE', 'GIFT_DONATION', 'RENTAL_INCOME', 'SALE_OF_PROPERTY_ASSETS',
//     'PENSION_RETIREMENT_INCOME', 'LOAN_CREDIT_FACILITY', 'INSURANCE_PAYOUT', 'GAMBLING_LOTTERY_WINNINGS',
//     'TRUST_FUND', 'GOVERNMENT_BENEFITS_GRANTS', 'CRYPTO_ASSET_SALES', 'ROYALTIES_LICENSING_FEES',
//     'ALIMONY_SPOUSAL_SUPPORT', 'OTHER'
//   ];
//   final List<String> incomeObjectiveOptionsFallback = ['Retirement', 'Education', 'Business', 'Other'];
//   final List<String> incomeExperienceOptionsFallback = ['Beginner', 'Intermediate', 'Advanced', 'Other'];

//   // Dropdown options (dynamic data from API)
//   Map<String, List<dynamic>> staticData = {};
//   bool isLoading = true;
//   String responseMessage = '';

//   // Selected IDs (for payload)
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

//   @override
//   void initState() {
//     super.initState();
//     fetchStaticData();
//   }

//   // Fetch static KYC data for dropdowns
//   Future<void> fetchStaticData() async {
//     setState(() => isLoading = true);

//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/api/v1/user/staticKYC'),
//         headers: {'Authorization': 'Bearer $bearerToken'},
//       ).timeout(const Duration(seconds: 20));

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
//           // Set default IDs if available
//           if (staticData['addressType'] != null && staticData['addressType']!.isNotEmpty) {
//             addressTypeId1 = staticData['addressType']![0]['id'];
//             addressTypeId2 = staticData['addressType']!.length > 1
//                 ? staticData['addressType']![1]['id']
//                 : staticData['addressType']![0]['id'];
//           }
//           if (staticData['phoneType'] != null && staticData['phoneType']!.isNotEmpty) {
//             phoneTypeId = staticData['phoneType']![0]['id'];
//           }
//           isLoading = false;
//         });
//       } else {
//         handleErrorResponse(response);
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

//   // Submit form data to API
//   Future<void> submitForm() async {
//     if (!_formKey.currentState!.validate()) return;

//     // Validate SSN
//     if (realSSN.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('❗Please enter your Social Security Number'), backgroundColor: Colors.redAccent),
//       );
//       return;
//     }
//     // Validate uploaded files
//     bool allUploaded = uploadedFiles.values.every((file) => file.isNotEmpty);
//     if (!allUploaded) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('❗Please upload all required documents'), backgroundColor: Colors.redAccent),
//       );
//       return;
//     }

//     setState(() => isLoading = true);

//     // Map selected string values to IDs for payload
//     genderTypeId = staticData['gender']?.firstWhere((e) => e['type'] == selectedGender, orElse: () => null)?['id'];
//     maritalStatusTypeId = staticData['maritalStatus']?.firstWhere((e) => e['type'] == selectedMaritalStatus, orElse: () => null)?['id'];
//     incomeRangeTypeId = staticData['incomeRange']?.firstWhere((e) => e['type'] == selectedIncomeRange, orElse: () => null)?['id'];
//     occupationTypeId = staticData['occupation']?.firstWhere((e) => e['type'] == selectedOccupationType, orElse: () => null)?['id'];
//     sourceOfFundTypeId = staticData['sourceOfFund']?.firstWhere((e) => e['type'] == selectedSourceOfFund, orElse: () => null)?['id'];
//     investmentExperienceTypeId = staticData['investmentExperience']?.firstWhere((e) => e['type'] == selectedIncomeExperience, orElse: () => null)?['id'];
//     investmentObjectiveTypeId = staticData['investmentObjective']?.firstWhere((e) => e['type'] == selectedIncomeObjective, orElse: () => null)?['id'];
//     identityTypeId = staticData['identityType']?.firstWhere((e) => e['type'] == selectedIdentificationType, orElse: () => null)?['id'];
//     // Citizenship type from UI for both addresses
//     if (selectedCitizenshipType != null) {
//       int citizenId = staticData['citizenShip']?.firstWhere((e) => e['type'] == selectedCitizenshipType, orElse: () => null)?['id'];
//       citizenShipId1 = citizenShipId2 = citizenId;
//     }

//     final payload = {
//       "phone": {
//         "phoneTypeId": phoneTypeId,
//         "phoneNumber": phoneController.text.replaceAll(RegExp(r'[^0-9]'), ''),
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
//           "houseNumber": "",
//           "street": "",
//           "city": cityController.text,
//           "zipCode": int.tryParse(pincodeController.text) ?? 0,
//           "state": "",
//           "country": countryController.text,
//         },
//         {
//           "typeId": addressTypeId2,
//           "citizenShipId": citizenShipId2,
//           "houseNumber": "",
//           "street": "",
//           "city": city2Controller.text,
//           "zipCode": int.tryParse(pincode2Controller.text) ?? 0,
//           "state": "",
//           "country": country2Controller.text,
//         }
//       ],
//       "identity": {
//         "typeId": identityTypeId,
//         "number": identityNumberController.text,
//       }
//     };

//     final body = {
//       "token": bearerToken,
//       "payload": payload,
//     };

//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/api/v1/user/setupKYC'),
//         headers: {
//           'Authorization': 'Bearer $bearerToken',
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode(body),
//       ).timeout(const Duration(seconds: 20));

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         showSnackbar('✅ KYC Submitted Successfully');
//         setState(() => responseMessage = 'Success! ${response.body}');
//         // Navigate to next page (e.g., ScreenerPage) after a delay
//         Future.delayed(const Duration(seconds: 2), () {
//           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ScreenerPage()));
//         });
//       } else {
//         showSnackbar('❌ Error ${response.statusCode}: ${response.reasonPhrase}');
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

//   void showSnackbar(String message) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
//       );
//     });
//   }

//   void _pickDate() async {
//     final now = DateTime.now();
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime(2000),
//       firstDate: DateTime(1900),
//       lastDate: now,
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: const ColorScheme.dark(
//               primary: Colors.blueAccent,
//               onPrimary: Colors.white,
//               surface: Color(0xFF1E1E1E),
//               onSurface: Colors.white,
//             ),
//             dialogBackgroundColor: const Color(0xFF121212),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (picked != null) {
//       setState(() {
//         selectedDOB = picked;
//         dobController.text = DateFormat('yyyy-MM-dd').format(picked);
//         calculateAge(picked);
//       });
//     }
//   }

//   void calculateAge(DateTime dob) {
//     final today = DateTime.now();
//     int calculatedAge = today.year - dob.year;
//     if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
//       calculatedAge--;
//     }
//     setState(() {
//       age = calculatedAge;
//     });
//   }

//   Future<void> _pickFile(String label) async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles();

//     if (result != null) {
//       setState(() {
//         uploadedFiles[label] = result.files.single.name;
//       });

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('📤 $label uploaded: ${result.files.single.name}'),
//             backgroundColor: Colors.blueAccent,
//           ),
//         );
//       }
//     }
//   }

//   void _showSSNDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return SSNInputDialog(
//           onSSNEntered: (ssn) {
//             setState(() {
//               realSSN = ssn;
//               capturedSSN = ssn;
//               // Update the display field with masked SSN
//               if (ssn.length >= 4) {
//                 maskedSSN = "*** *** ${ssn.substring(ssn.length - 4)}";
//               } else {
//                 maskedSSN = "*** *** ****";
//               }
//             });
//           },
//         );
//       },
//     );
//   }

//   @override
//   void dispose() {
//     fullNameController.dispose();
//     dobController.dispose();
//     pincodeController.dispose();
//     countryController.dispose();
//     cityController.dispose();
//     nearbyLocationController.dispose();
//     pincode2Controller.dispose();
//     country2Controller.dispose();
//     city2Controller.dispose();
//     nearby2Controller.dispose();
//     citizenshipController.dispose();
//     ssnController.dispose();
//     phoneController.dispose();
//     emailController.dispose();
//     identityNumberController.dispose();
//     otherIncomeObjectiveController.dispose();
//     otherIncomeExperienceController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Scaffold(
//         backgroundColor: Color(0xFF121212),
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }
//     // Prepare dynamic dropdown options or fallback
//     List<String> genderList = staticData['gender']?.map((e) => e['type'].toString()).toList() ?? genderOptionsFallback;
//     List<String> maritalList = staticData['maritalStatus']?.map((e) => e['type'].toString()).toList() ?? maritalStatusOptionsFallback;
//     List<String> identificationList = staticData['identityType']?.map((e) => e['type'].toString()).toList() ?? identificationTypeOptionsFallback;
//     List<String> citizenshipList = staticData['citizenShip']?.map((e) => e['type'].toString()).toList() ?? citizenshipTypeOptionsFallback;
//     List<String> occupationList = staticData['occupation']?.map((e) => e['type'].toString()).toList() ?? occupationTypeOptionsFallback;
//     List<String> incomeRangeList = staticData['incomeRange']?.map((e) => e['type'].toString()).toList() ?? incomeRangeOptionsFallback;
//     List<String> sourceOfFundList = staticData['sourceOfFund']?.map((e) => e['type'].toString()).toList() ?? sourceOfFundOptionsFallback;
//     List<String> experienceList = staticData['investmentExperience']?.map((e) => e['type'].toString()).toList() ?? incomeExperienceOptionsFallback;
//     List<String> objectiveList = staticData['investmentObjective']?.map((e) => e['type'].toString()).toList() ?? incomeObjectiveOptionsFallback;
//     // jobRoleList has no staticData; use fallback
//     List<String> jobRoleList = jobRoleOptionsFallback;

//     return Scaffold(
//       backgroundColor: const Color(0xFF121212),
//       appBar: AppBar(
//         title: const Text("KYC Verification"),
//         centerTitle: true,
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Center(
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 600),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Information Required for KYC Process",
//                     style: TextStyle(
//                       fontSize: 22, 
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 16),

//                   // Personal Information Section
//                   const Text(
//                     "Personal Information",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//                   ),
//                   const SizedBox(height: 16),
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1E1E1E),
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.4),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildTextField("Full Name", fullNameController),
//                         _buildDOBField(),
//                         if (age != null)
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 4),
//                             child: Text(
//                               "Calculated Age: $age years", 
//                               style: const TextStyle(fontSize: 16, color: Colors.white70),
//                             ),
//                           ),
//                         _buildDropdownField("Gender", selectedGender, genderList, (value) {
//                           setState(() {
//                             selectedGender = value;
//                           });
//                         }),
//                         _buildDropdownField("Marital Status", selectedMaritalStatus, maritalList, (value) {
//                           setState(() {
//                             selectedMaritalStatus = value;
//                           });
//                         }),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Current Address Information
//                   const Text(
//                     "Current Address Information",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//                   ),
//                   const SizedBox(height: 10),
//                   Card(
//                     color: Colors.grey[900],
//                     elevation: 4,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       side: const BorderSide(color: Colors.tealAccent, width: 1),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         children: [
//                           TextFormField(
//                             controller: pincodeController,
//                             decoration: const InputDecoration(
//                               labelText: 'Pincode',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.location_on),
//                             ),
//                             keyboardType: TextInputType.number,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your pincode';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: countryController,
//                             decoration: const InputDecoration(
//                               labelText: 'Country',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.public),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your country';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: cityController,
//                             decoration: const InputDecoration(
//                               labelText: 'City',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.location_city),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your city';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: nearbyLocationController,
//                             decoration: const InputDecoration(
//                               labelText: 'Nearby Location',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.map),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter a nearby location';
//                               }
//                               return null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // Permanent Address Information
//                   const Text(
//                     "Permanent Address Information",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//                   ),
//                   const SizedBox(height: 10),
//                   Card(
//                     color: Colors.grey[900],
//                     elevation: 4,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       side: const BorderSide(color: Colors.tealAccent, width: 1),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         children: [
//                           TextFormField(
//                             controller: pincode2Controller,
//                             decoration: const InputDecoration(
//                               labelText: 'Pincode',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.location_on),
//                             ),
//                             keyboardType: TextInputType.number,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your pincode';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: country2Controller,
//                             decoration: const InputDecoration(
//                               labelText: 'Country',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.public),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your country';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: city2Controller,
//                             decoration: const InputDecoration(
//                               labelText: 'City',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.location_city),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your city';
//                               }
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           TextFormField(
//                             controller: nearby2Controller,
//                             decoration: const InputDecoration(
//                               labelText: 'Nearby Location',
//                               border: OutlineInputBorder(),
//                               prefixIcon: Icon(Icons.map),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter a nearby location';
//                               }
//                               return null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   _buildDropdownField("Citizenship Type", selectedCitizenshipType, citizenshipList, (value) {
//                     setState(() {
//                       selectedCitizenshipType = value;
//                     });
//                   }),
//                   _buildDropdownField("Identification Type", selectedIdentificationType, identificationList, (value) {
//                     setState(() {
//                       selectedIdentificationType = value;
//                     });
//                   }),
//                   _buildTextField("Identification Number", identityNumberController),
//                   _buildSSNDisplayField(),
//                   _buildPhoneField(),
//                   _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
//                   _buildIncomeObjectiveSection(incomeObjectiveOptionsFallback),
//                   _buildIncomeExperienceSection(incomeExperienceOptionsFallback),
//                   const SizedBox(height: 24),

//                   // Employment & Financial Information Section
//                   const Text(
//                     "Employment & Financial Information",
//                     style: TextStyle(
//                       fontSize: 18, 
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1E1E1E),
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.4),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildDropdownField("Occupation Type", selectedOccupationType, occupationList, (value) {
//                           setState(() {
//                             selectedOccupationType = value;
//                           });
//                         }),
//                         _buildDropdownField("Job Role", selectedJobRole, jobRoleList, (value) {
//                           setState(() {
//                             selectedJobRole = value;
//                           });
//                         }),
//                         _buildDropdownField("Income Range", selectedIncomeRange, incomeRangeList, (value) {
//                           setState(() {
//                             selectedIncomeRange = value;
//                           });
//                         }),
//                         _buildDropdownField("Source of Funds", selectedSourceOfFund, sourceOfFundList, (value) {
//                           setState(() {
//                             selectedSourceOfFund = value;
//                           });
//                         }),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Upload Documents Section
//                   const Text(
//                     "Upload Documents",
//                     style: TextStyle(
//                       fontSize: 18, 
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1E1E1E),
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.4),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         _buildUploadSection("Government-issued ID"),
//                         const Divider(height: 20, color: Colors.white24),
//                         _buildUploadSection("Photo Upload"),
//                         const Divider(height: 20, color: Colors.white24),
//                         _buildUploadSection("Proof of Address"),
//                         const Divider(height: 20, color: Colors.white24),
//                         _buildUploadSection("Income Certificate"),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 30),
//                   Center(
//                     child: SizedBox(
//                       width: 200,
//                       child: ElevatedButton.icon(
//                         onPressed: isLoading ? null : submitForm,
//                         icon: isLoading
//                           ? const SizedBox(
//                               width: 24, height: 24,
//                               child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//                             )
//                           : const Icon(Icons.check_circle),
//                         label: Text(isLoading ? "Submitting..." : "Submit KYC"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blueAccent,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   if (responseMessage.isNotEmpty)
//                     Card(
//                       color: Colors.white,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text('Response:', style: TextStyle(fontWeight: FontWeight.bold)),
//                             const SizedBox(height: 8),
//                             SelectableText(responseMessage, style: const TextStyle(color: Colors.blueGrey)),
//                           ],
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: TextFormField(
//         controller: controller,
//         keyboardType: keyboardType,
//         style: const TextStyle(color: Colors.white),
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: const TextStyle(color: Colors.white60),
//           filled: true,
//           fillColor: const Color(0xFF2A2A2A),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         ),
//         validator: (value) {
//           if (label != "Identification Number" && (value == null || value.isEmpty)) return 'Required';
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildDropdownField(String label, String? selectedValue, List<String> options, Function(String?) onChanged) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: DropdownButtonFormField<String>(
//         value: selectedValue,
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: const TextStyle(color: Colors.white60),
//           filled: true,
//           fillColor: const Color(0xFF2A2A2A),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         ),
//         dropdownColor: const Color(0xFF2A2A2A),
//         style: const TextStyle(color: Colors.white),
//         icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
//         items: options.map((option) {
//           return DropdownMenuItem<String>(
//             value: option,
//             child: Text(
//               option.replaceAll('_', ' ').split(' ').map((word) =>
//                 word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : ''
//               ).join(' '),
//               style: const TextStyle(color: Colors.white),
//             ),
//           );
//         }).toList(),
//         onChanged: onChanged,
//         validator: (value) => value == null || value.isEmpty ? 'Please select $label' : null,
//       ),
//     );
//   }

//   Widget _buildDOBField() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: GestureDetector(
//         onTap: _pickDate,
//         child: AbsorbPointer(
//           child: TextFormField(
//             controller: dobController,
//             style: const TextStyle(color: Colors.white),
//             decoration: InputDecoration(
//               labelText: 'Date of Birth',
//               labelStyle: const TextStyle(color: Colors.white60),
//               filled: true,
//               fillColor: const Color(0xFF2A2A2A),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
//             ),
//             validator: (value) {
//               if (value == null || value.isEmpty) return 'Please select DOB';
//               return null;
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSSNDisplayField() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: GestureDetector(
//         onTap: _showSSNDialog,
//         child: Container(
//           decoration: BoxDecoration(
//             color: const Color(0xFF2A2A2A),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                   child: Text(
//                     maskedSSN.isEmpty ? "Social Security Number" : maskedSSN,
//                     style: TextStyle(
//                       color: maskedSSN.isEmpty ? Colors.white60 : Colors.white,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 child: GestureDetector(
//                   onTap: () {
//                     showDialog(
//                       context: context,
//                       builder: (context) => AlertDialog(
//                         backgroundColor: const Color(0xFF2A2A2A),
//                         title: const Text('SSN Information', style: TextStyle(color: Colors.white)),
//                         content: const Text(
//                           'Your Social Security Number is encrypted and securely stored. Only the last 4 digits are displayed for security purposes.',
//                           style: TextStyle(color: Colors.white70),
//                         ),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.of(context).pop(),
//                             child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                   child: const Icon(Icons.info_outline, color: Colors.blueAccent, size: 20),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildPhoneField() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Row(
//           children: [
//             // Country Code Dropdown (fixed codes)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//               decoration: const BoxDecoration(
//                 border: Border(right: BorderSide(color: Colors.white24, width: 1)),
//               ),
//               child: DropdownButton<String>(
//                 value: selectedCountryCode,
//                 dropdownColor: const Color(0xFF2A2A2A),
//                 style: const TextStyle(color: Colors.white, fontSize: 16),
//                 underline: const SizedBox(),
//                 icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 20),
//                 items: [
//                   {'code': '+1', 'flag': '🇺🇸'},
//                   {'code': '+44', 'flag': '🇬🇧'},
//                   {'code': '+91', 'flag': '🇮🇳'},
//                   {'code': '+61', 'flag': '🇦🇺'},
//                   {'code': '+49', 'flag': '🇩🇪'},
//                   {'code': '+33', 'flag': '🇫🇷'},
//                   {'code': '+86', 'flag': '🇨🇳'},
//                   {'code': '+81', 'flag': '🇯🇵'},
//                 ].map((country) {
//                   return DropdownMenuItem<String>(
//                     value: country['code'],
//                     child: Row(
//                       children: [
//                         Text(country['flag']!, style: const TextStyle(fontSize: 18)),
//                         const SizedBox(width: 8),
//                         Text(country['code']!, style: const TextStyle(color: Colors.white)),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedCountryCode = value;
//                   });
//                 },
//               ),
//             ),
//             // Phone Number Input
//             Expanded(
//               child: TextFormField(
//                 controller: phoneController,
//                 keyboardType: TextInputType.phone,
//                 style: const TextStyle(color: Colors.white, fontSize: 16),
//                 decoration: const InputDecoration(
//                   hintText: '(555) 123-4567',
//                   hintStyle: TextStyle(color: Colors.white54),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                 ),
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   _PhoneNumberFormatter(),
//                 ],
//                 validator: (value) {
//                   if (value == null || value.isEmpty) return 'Enter phone number';
//                   String digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
//                   if (digitsOnly.length < 10) return 'Phone number too short';
//                   return null;
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildIncomeObjectiveSection(List<String> fallbackOptions) {
//     List<String> options = staticData['investmentObjective']?.map((e) => e['type'].toString()).toList() ?? fallbackOptions;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildDropdownField("Income Objective", selectedIncomeObjective, options, (value) {
//           setState(() {
//             selectedIncomeObjective = value;
//             showOtherIncomeObjective = value == 'OTHER';
//           });
//         }),
//         if (showOtherIncomeObjective)
//           _buildTextField("Other Income Objective", otherIncomeObjectiveController),
//       ],
//     );
//   }

//   Widget _buildIncomeExperienceSection(List<String> fallbackOptions) {
//     List<String> options = staticData['investmentExperience']?.map((e) => e['type'].toString()).toList() ?? fallbackOptions;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildDropdownField("Income Experience", selectedIncomeExperience, options, (value) {
//           setState(() {
//             selectedIncomeExperience = value;
//             showOtherIncomeExperience = value == 'OTHER';
//           });
//         }),
//         if (showOtherIncomeExperience)
//           _buildTextField("Other Income Experience", otherIncomeExperienceController),
//       ],
//     );
//   }

//   Widget _buildUploadSection(String label) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Expanded(
//             child: Text(
//               uploadedFiles[label]!.isNotEmpty
//                   ? "$label: ${uploadedFiles[label]}"
//                   : label,
//               style: const TextStyle(fontSize: 16, color: Colors.white),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => _pickFile(label),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF333333),
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             ),
//             child: const Text("Upload"),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Phone Number Formatter
// class _PhoneNumberFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
//     if (digitsOnly.length <= 3) {
//       return TextEditingValue(
//         text: '($digitsOnly',
//         selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
//       );
//     } else if (digitsOnly.length <= 6) {
//       return TextEditingValue(
//         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3)}',
//         selection: TextSelection.collapsed(offset: digitsOnly.length + 3),
//       );
//     } else if (digitsOnly.length <= 10) {
//       return TextEditingValue(
//         text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}',
//         selection: TextSelection.collapsed(offset: digitsOnly.length + 4),
//       );
//     } else {
//       final truncated = digitsOnly.substring(0, 10);
//       return TextEditingValue(
//         text: '(${truncated.substring(0, 3)}) ${truncated.substring(3, 6)}-${truncated.substring(6)}',
//         selection: const TextSelection.collapsed(offset: 14),
//       );
//     }
//   }
// }

// // SSN Input Dialog
// class SSNInputDialog extends StatefulWidget {
//   final void Function(String) onSSNEntered;

//   const SSNInputDialog({Key? key, required this.onSSNEntered}) : super(key: key);

//   @override
//   _SSNInputDialogState createState() => _SSNInputDialogState();
// }

// class _SSNInputDialogState extends State<SSNInputDialog> {
//   final TextEditingController _hiddenSSNController = TextEditingController();
//   bool _isValidSSN = false;

//   @override
//   void initState() {
//     super.initState();
//     _hiddenSSNController.addListener(_validateSSN);
//   }

//   void _validateSSN() {
//     String input = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
//     setState(() {
//       _isValidSSN = input.length == 9;
//     });
//   }

//   @override
//   void dispose() {
//     _hiddenSSNController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       backgroundColor: const Color(0xFF1E1E1E),
//       title: const Text(
//         'Social Security Number',
//         style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
//       ),
//       content: SizedBox(
//         width: 400,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Please enter your 9-digit Social Security Number',
//               style: TextStyle(color: Colors.white70, fontSize: 16),
//             ),
//             const SizedBox(height: 20),
//             Container(
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2A2A2A),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: _isValidSSN ? Colors.green : Colors.white24,
//                   width: 2,
//                 ),
//               ),
//               child: TextFormField(
//                 controller: _hiddenSSNController,
//                 keyboardType: TextInputType.number,
//                 obscureText: true,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   letterSpacing: 2.0,
//                 ),
//                 inputFormatters: [
//                   FilteringTextInputFormatter.digitsOnly,
//                   LengthLimitingTextInputFormatter(9),
//                   _SSNFormatter(),
//                 ],
//                 decoration: const InputDecoration(
//                   hintText: '123-45-6789',
//                   hintStyle: TextStyle(color: Colors.white38),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//                   prefixIcon: Icon(Icons.security, color: Colors.white60),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.blue.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(Icons.info, color: Colors.blueAccent, size: 20),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: const Text(
//                       'Your SSN is encrypted and securely stored. Only the last 4 digits will be displayed.',
//                       style: TextStyle(color: Colors.white70, fontSize: 14),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.of(context).pop(),
//           child: const Text('Cancel', style: TextStyle(color: Colors.white54, fontSize: 16)),
//         ),
//         ElevatedButton(
//           onPressed: _isValidSSN
//               ? () {
//                   String cleanSSN = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
//                   widget.onSSNEntered(cleanSSN);
//                   Navigator.of(context).pop();
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('🔒 SSN securely captured'),
//                       backgroundColor: Colors.green,
//                       duration: Duration(seconds: 2),
//                     ),
//                   );
//                 }
//               : null,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: _isValidSSN ? Colors.blueAccent : Colors.grey,
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           ),
//           child: const Text('Confirm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//         ),
//       ],
//     );
//   }
// }

// // SSN Formatter
// class _SSNFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
//     if (digitsOnly.length <= 3) {
//       return TextEditingValue(
//         text: digitsOnly,
//         selection: TextSelection.collapsed(offset: digitsOnly.length),
//       );
//     } else if (digitsOnly.length <= 5) {
//       return TextEditingValue(
//         text: '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}',
//         selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
//       );
//     } else if (digitsOnly.length <= 9) {
//       return TextEditingValue(
//         text: '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 5)}-${digitsOnly.substring(5)}',
//         selection: TextSelection.collapsed(offset: digitsOnly.length + 2),
//       );
//     } else {
//       final truncated = digitsOnly.substring(0, 9);
//       return TextEditingValue(
//         text: '${truncated.substring(0, 3)}-${truncated.substring(3, 5)}-${truncated.substring(5)}',
//         selection: const TextSelection.collapsed(offset: 11),
//       );
//     }
//   }
// }



















//2 

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: KYCVerificationScreen(),
  ));
}

class KYCVerificationScreen extends StatefulWidget {
  @override
  _KYCVerificationScreenState createState() => _KYCVerificationScreenState();
}

class _KYCVerificationScreenState extends State<KYCVerificationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController currentPincodeController = TextEditingController();
  final TextEditingController currentCountryController = TextEditingController();
  final TextEditingController currentCityController = TextEditingController();
  final TextEditingController currentNearbyController = TextEditingController();
  final TextEditingController permanentPincodeController = TextEditingController();
  final TextEditingController permanentCountryController = TextEditingController();
  final TextEditingController permanentCityController = TextEditingController();
  final TextEditingController permanentNearbyController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otherIncomeObjectiveController = TextEditingController();
  final TextEditingController otherIncomeExperienceController = TextEditingController();

  // Dropdown selections
  String? selectedGender;
  String? selectedMaritalStatus;
  String? selectedCitizenshipType;
  String? selectedIdentificationType;
  String? selectedIncomeObjective;
  String? selectedIncomeExperience;
  String? selectedOccupationType;
  String? selectedJobRole;
  String? selectedIncomeRange;
  String? selectedSourceOfFund;

  // Country code for phone
  String selectedCountryCode = '+1';
  final List<Map<String, String>> countryCodes = [
    {'flag': '🇺🇸', 'code': '+1'},
    {'flag': '🇬🇧', 'code': '+44'},
    {'flag': '🇮🇳', 'code': '+91'},
  ];

  // Options for dropdowns
  final List<String> genderOptions = ['male', 'female', 'other'];
  final List<String> maritalStatusOptions = ['single', 'married', 'divorced', 'widowed', 'other'];
  final List<String> citizenshipTypeOptions = ['citizen', 'permanent_resident', 'non_resident'];
  final List<String> identificationTypeOptions = ['passport', 'driver_license', 'national_id'];
  final List<String> incomeObjectiveOptions = ['Investment', 'Savings', 'Other'];
  final List<String> incomeExperienceOptions = ['Beginner', 'Intermediate', 'Expert', 'Other'];
  final List<String> occupationTypeOptions = ['Salaried', 'Self_employed', 'Student', 'Retired'];
  final List<String> jobRoleOptions = ['Engineer', 'Doctor', 'Teacher', 'Manager', 'Other'];
  final List<String> incomeRangeOptions = ['< \$20,000', '\$20,000 - \$50,000', '\$50,000 - \$100,000', '>\$100,000'];
  final List<String> sourceOfFundOptions = ['Salary', 'Business', 'Inheritance', 'Investments', 'Other'];

  bool showOtherIncomeObjective = false;
  bool showOtherIncomeExperience = false;

  int? age;
  String maskedSSN = '';
  String fullSSN = '';

  // Track uploaded file names
  Map<String, String> uploadedFiles = {
    'Government-issued ID': '',
    'Photo Upload': '',
    'Proof of Address': '',
    'Income Certificate': '',
  };

  @override
  void dispose() {
    fullNameController.dispose();
    dobController.dispose();
    currentPincodeController.dispose();
    currentCountryController.dispose();
    currentCityController.dispose();
    currentNearbyController.dispose();
    permanentPincodeController.dispose();
    permanentCountryController.dispose();
    permanentCityController.dispose();
    permanentNearbyController.dispose();
    emailController.dispose();
    phoneController.dispose();
    otherIncomeObjectiveController.dispose();
    otherIncomeExperienceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime initialDate = DateTime.now().subtract(Duration(days: 365 * 20));
    DateTime firstDate = DateTime(1900);
    DateTime lastDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (pickedDate != null) {
      String formatted = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        dobController.text = formatted;
        DateTime today = DateTime.now();
        int calculatedAge = today.year - pickedDate.year;
        if (today.month < pickedDate.month || (today.month == pickedDate.month && today.day < pickedDate.day)) {
          calculatedAge--;
        }
        age = calculatedAge;
      });
    }
  }

  Future<void> _pickFile(String label) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null) {
      PlatformFile file = result.files.first;
      setState(() {
        uploadedFiles[label] = file.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label selected: ${file.name}'), duration: Duration(seconds: 2)),
      );
    }
  }

  void _showSSNDialog() {
    showDialog(
      context: context,
      builder: (context) => SSNInputDialog(
        onSSNEntered: (String ssn) {
          setState(() {
            fullSSN = ssn;
            maskedSSN = '***-**-${ssn.substring(5)}';
          });
        },
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Gather form data or send to backend
      print('Full Name: ${fullNameController.text}');
      print('DOB: ${dobController.text}');
      print('Age: $age');
      print('Gender: $selectedGender');
      print('Marital Status: $selectedMaritalStatus');
      print('Current Address: ${currentCityController.text}, ${currentCountryController.text}, ${currentPincodeController.text}, Nearby: ${currentNearbyController.text}');
      print('Permanent Address: ${permanentCityController.text}, ${permanentCountryController.text}, ${permanentPincodeController.text}, Nearby: ${permanentNearbyController.text}');
      print('Citizenship Type: $selectedCitizenshipType');
      print('Identification Type: $selectedIdentificationType');
      print('SSN (last4): $maskedSSN');
      print('Email: ${emailController.text}');
      print('Country Code: $selectedCountryCode, Phone: ${phoneController.text}');
      print('Income Objective: $selectedIncomeObjective, Other: ${otherIncomeObjectiveController.text}');
      print('Income Experience: $selectedIncomeExperience, Other: ${otherIncomeExperienceController.text}');
      print('Occupation Type: $selectedOccupationType, Job Role: $selectedJobRole');
      print('Income Range: $selectedIncomeRange');
      print('Source of Funds: $selectedSourceOfFund');
      uploadedFiles.forEach((key, value) {
        print('$key: $value');
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('KYC Form submitted successfully!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("KYC Verification"),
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
                        _buildTextField("Full Name", fullNameController),
                        _buildDOBField(),
                        if (age != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              "Calculated Age: $age years", 
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        _buildDropdownField("Gender", selectedGender, genderOptions, (value) {
                          setState(() {
                            selectedGender = value;
                          });
                        }),
                        _buildDropdownField("Marital Status", selectedMaritalStatus, maritalStatusOptions, (value) {
                          setState(() {
                            selectedMaritalStatus = value;
                          });
                        }),

                        const SizedBox(height: 20),
                        const Text(
                          "Current Address Information",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: Colors.grey[900],
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.tealAccent, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFormField(
                                  controller: currentPincodeController,
                                  decoration: InputDecoration(
                                    labelText: 'Pincode',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.location_on),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your pincode';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: currentCountryController,
                                  decoration: InputDecoration(
                                    labelText: 'Country',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.public),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your country';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: currentCityController,
                                  decoration: InputDecoration(
                                    labelText: 'City',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.location_city),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your city';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: currentNearbyController,
                                  decoration: InputDecoration(
                                    labelText: 'Nearby Location',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.map),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a nearby location';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          "Permanent Address Information",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: Colors.grey[900],
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.tealAccent, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFormField(
                                  controller: permanentPincodeController,
                                  decoration: InputDecoration(
                                    labelText: 'Pincode',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.location_on),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your pincode';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: permanentCountryController,
                                  decoration: InputDecoration(
                                    labelText: 'Country',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.public),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your country';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: permanentCityController,
                                  decoration: InputDecoration(
                                    labelText: 'City',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.location_city),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your city';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                TextFormField(
                                  controller: permanentNearbyController,
                                  decoration: InputDecoration(
                                    labelText: 'Nearby Location',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.map),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a nearby location';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _buildDropdownField("Citizenship Type", selectedCitizenshipType, citizenshipTypeOptions, (value) {
                          setState(() {
                            selectedCitizenshipType = value;
                          });
                        }),
                        _buildDropdownField("Identification Type", selectedIdentificationType, identificationTypeOptions, (value) {
                          setState(() {
                            selectedIdentificationType = value;
                          });
                        }),

                        // SSN Display Field
                        _buildSSNDisplayField(),

                        // Phone Field
                        _buildPhoneField(),

                        _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
                        _buildIncomeObjectiveSection(),
                        _buildIncomeExperienceSection(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  
                  // Employment & Financial Information Section
                  const Text(
                    "Employment & Financial Information",
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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
                        _buildDropdownField("Occupation Type", selectedOccupationType, occupationTypeOptions, (value) {
                          setState(() {
                            selectedOccupationType = value;
                          });
                        }),
                        _buildDropdownField("Job Role", selectedJobRole, jobRoleOptions, (value) {
                          setState(() {
                            selectedJobRole = value;
                          });
                        }),
                        _buildDropdownField("Income Range", selectedIncomeRange, incomeRangeOptions, (value) {
                          setState(() {
                            selectedIncomeRange = value;
                          });
                        }),
                        
                        _buildDropdownField("Source of Funds", selectedSourceOfFund, sourceOfFundOptions, (value) {
                          setState(() {
                            selectedSourceOfFund = value;
                          });
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    "Upload Documents",
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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
                      children: [
                        _buildUploadSection("Government-issued ID"),
                        const Divider(height: 20, color: Colors.white24),
                        _buildUploadSection("Photo Upload"),
                        const Divider(height: 20, color: Colors.white24),
                        _buildUploadSection("Proof of Address"),
                        const Divider(height: 20, color: Colors.white24),
                        _buildUploadSection("Income Certificate"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  Center(
                    child: SizedBox(
                      width: 200,
                      child: ElevatedButton.icon(
                        onPressed: _submitForm,
                        icon: const Icon(Icons.check_circle),
                        label: const Text("Submit KYC"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeObjectiveSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Income Objective", 
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white60,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedIncomeObjective,
            decoration: InputDecoration(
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
            items: incomeObjectiveOptions
                .map((label) => DropdownMenuItem<String>(
                      value: label,
                      child: Text(
                        label,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedIncomeObjective = value;
                showOtherIncomeObjective = (selectedIncomeObjective == 'Other');
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please select income objective';
              return null;
            },
          ),
          if (showOtherIncomeObjective) ...[
            const SizedBox(height: 8.0),
            TextFormField(
              controller: otherIncomeObjectiveController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Please specify",
                labelStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) {
                if (showOtherIncomeObjective && (value == null || value.isEmpty)) {
                  return 'Please specify income objective';
                }
                return null;
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIncomeExperienceSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Income Experience", 
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white60,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedIncomeExperience,
            decoration: InputDecoration(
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
            items: incomeExperienceOptions
                .map((label) => DropdownMenuItem<String>(
                      value: label,
                      child: Text(
                        label,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedIncomeExperience = value;
                showOtherIncomeExperience = (selectedIncomeExperience == 'Other');
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please select income experience';
              return null;
            },
          ),
          if (showOtherIncomeExperience) ...[
            const SizedBox(height: 8.0),
            TextFormField(
              controller: otherIncomeExperienceController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Please specify",
                labelStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) {
                if (showOtherIncomeExperience && (value == null || value.isEmpty)) {
                  return 'Please specify income experience';
                }
                return null;
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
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
        validator: (value) {
          if (value == null || value.isEmpty) return 'Required';
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField(String label, String? selectedValue, List<String> options, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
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
        items: options.map((option) {
          String text = option.replaceAll('_', ' ').toLowerCase().split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
          return DropdownMenuItem<String>(
            value: option,
            child: Text(text, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) return 'Please select $label';
          return null;
        },
      ),
    );
  }

  Widget _buildDOBField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: _pickDate,
        child: AbsorbPointer(
          child: TextFormField(
            controller: dobController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Date of Birth',
              labelStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: const Color(0xFF2A2A2A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIcon: const Icon(Icons.calendar_today, color: Colors.white60),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Please select DOB';
              return null;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSSNDisplayField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: _showSSNDialog,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Text(
                    maskedSSN.isEmpty ? "Social Security Number" : maskedSSN,
                    style: TextStyle(
                      color: maskedSSN.isEmpty ? Colors.white60 : Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: const Color(0xFF2A2A2A),
                        title: const Text(
                          'SSN Information',
                          style: TextStyle(color: Colors.white),
                        ),
                        content: const Text(
                          'Your Social Security Number is encrypted and securely stored. Only the last 4 digits are displayed for security purposes.',
                          style: TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.info_outline,
                    color: Colors.blueAccent,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            // Country Code Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  right: BorderSide(color: Colors.white24, width: 1),
                ),
              ),
              child: DropdownButton<String>(
                value: selectedCountryCode,
                dropdownColor: const Color(0xFF2A2A2A),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                underline: const SizedBox(),
                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 20),
                items: countryCodes.map((country) {
                  return DropdownMenuItem<String>(
                    value: country['code'],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          country['flag']!,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          country['code']!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCountryCode = value!;
                  });
                },
              ),
            ),
            
            // Phone Number Input
            Expanded(
              child: TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  hintText: '(555) 123-4567',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _PhoneNumberFormatter(),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter phone number';
                  String digitsOnly = value.replaceAll(RegExp(r'\D'), '');
                  if (digitsOnly.length < 10) return 'Phone number too short';
                  return null;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              uploadedFiles[label]!.isNotEmpty
                  ? "$label: ${uploadedFiles[label]}"
                  : label,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _pickFile(label),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF333333),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Upload"),
          ),
        ],
      ),
    );
  }
}

// Phone Number Formatter
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length <= 3) {
      return TextEditingValue(
        text: '($digitsOnly',
        selection: TextSelection.collapsed(offset: digitsOnly.length + 1),
      );
    } else if (digitsOnly.length <= 6) {
      return TextEditingValue(
        text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3)}',
        selection: TextSelection.collapsed(offset: digitsOnly.length + 3),
      );
    } else if (digitsOnly.length <= 10) {
      return TextEditingValue(
        text: '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}',
        selection: TextSelection.collapsed(offset: digitsOnly.length + 4),
      );
    } else {
      final truncated = digitsOnly.substring(0, 10);
      return TextEditingValue(
        text: '(${truncated.substring(0, 3)}) ${truncated.substring(3, 6)}-${truncated.substring(6)}',
        selection: TextSelection.collapsed(offset: 14),
      );
    }
  }
}

// SSN Input Dialog
class SSNInputDialog extends StatefulWidget {
  final void Function(String) onSSNEntered;

  const SSNInputDialog({Key? key, required this.onSSNEntered}) : super(key: key);

  @override
  _SSNInputDialogState createState() => _SSNInputDialogState();
}

class _SSNInputDialogState extends State<SSNInputDialog> {
  final TextEditingController _hiddenSSNController = TextEditingController();
  bool _isValidSSN = false;

  @override
  void initState() {
    super.initState();
    _hiddenSSNController.addListener(_validateSSN);
  }

  void _validateSSN() {
    String input = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
    setState(() {
      _isValidSSN = input.length == 9;
    });
  }

  @override
  void dispose() {
    _hiddenSSNController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Text(
        'Social Security Number',
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please enter your 9-digit Social Security Number',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 20),
            
            // Hidden SSN Input Field
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isValidSSN ? Colors.green : Colors.white24,
                  width: 2,
                ),
              ),
              child: TextFormField(
                controller: _hiddenSSNController,
                keyboardType: TextInputType.number,
                obscureText: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 2.0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                  _SSNFormatter(),
                ],
                decoration: const InputDecoration(
                  hintText: '123-45-6789',
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  prefixIcon: Icon(Icons.security, color: Colors.white60),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Security Notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blueAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: const Text(
                      'Your SSN is encrypted and securely stored. Only the last 4 digits will be displayed.',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
        ),
        ElevatedButton(
          onPressed: _isValidSSN
              ? () {
                  String cleanSSN = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
                  widget.onSSNEntered(cleanSSN);
                  Navigator.of(context).pop();
                  
                  // Show confirmation
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🔒 SSN securely captured'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isValidSSN ? Colors.blueAccent : Colors.grey,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Confirm',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// SSN Formatter
class _SSNFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\\d]'), '');
    String text = digitsOnly;
    if (digitsOnly.length > 3) {
      text = digitsOnly.substring(0, 3) + '-' + digitsOnly.substring(3);
    }
    if (digitsOnly.length > 5) {
      text = digitsOnly.substring(0, 3) + '-' + digitsOnly.substring(3, 5) + '-' + digitsOnly.substring(5);
    }
    if (text.length > 11) {
      text = text.substring(0, 11);
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
