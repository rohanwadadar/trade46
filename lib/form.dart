// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/services.dart';
// import 'screener.dart';
// class FormPage extends StatefulWidget {
//   const FormPage({super.key});

//   @override
//   State<FormPage> createState() => _FormPageState();
// }

// class _FormPageState extends State<FormPage> {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController fullNameController = TextEditingController();
//   final TextEditingController dobController = TextEditingController();
// final TextEditingController addressController = TextEditingController();
// final TextEditingController pincodeController = TextEditingController();
// final TextEditingController countryController = TextEditingController();
// final TextEditingController cityController = TextEditingController();
// final TextEditingController nearbyLocationController = TextEditingController();
//   final TextEditingController citizenshipController = TextEditingController();
//   final TextEditingController ssnController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController otherIncomeObjectiveController = TextEditingController();
//   final TextEditingController otherIncomeExperienceController = TextEditingController();
  

//   String realSSN = '';
//   String? selectedCountryCode = '+1';
//   DateTime? selectedDOB;
//   int? age;
//   String maskedSSN = "";

//   String? capturedSSN;
//   // New dropdown selections
//   String? selectedGender;
//   String? selectedIncomeRange;
//   String? selectedMaritalStatus;
//   String? selectedOccupationType;
//   String? selectedJobRole;
//   String? selectedSourceOfFund;
//   String? selectedIdentificationType;
//   String? selectedCitizenshipType;

//   // Dropdown values (nullable)
//   String? selectedIncomeObjective;
//   String? selectedIncomeExperience;

//   // Show/hide Other text fields
//   bool showOtherIncomeObjective = false;
//   bool showOtherIncomeExperience = false;

//   final List<String> incomeObjectiveOptions = [
//     'Retirement',
//     'Education',
//     'Business',
//     'Other'
//   ];

//   final List<String> incomeExperienceOptions = [
//     'Beginner',
//     'Intermediate',
//     'Advanced',
//     'Other'
//   ];

//   Map<String, String> uploadedFiles = {
//     "Government-issued ID": "",
//     "Photo Upload": "",
//     "Proof of Address": "",
//     "Income Certificate": "",
//   };

//   // Dropdown options based on database enums
//   final List<String> genderOptions = ['MALE', 'FEMALE', 'OTHER'];
  
//   final List<String> incomeRangeOptions = [
//     'LESS_THAN_50K',
//     'BETWEEN_50K_AND_100K',
//     'BETWEEN_100K_AND_150K',
//     'BETWEEN_150K_AND_200K',
//     'MORE_THAN_200K'
//   ];
  
//   final List<String> maritalStatusOptions = ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'];
  
//   final List<String> occupationTypeOptions = [
//     'EMPLOYED_PRIVATE_SECTOR',
//     'EMPLOYED_PUBLIC_SECTOR',
//     'SELF_EMPLOYED',
//     'PROFESSIONAL',
//     'RETIRED',
//     'UNEMPLOYED_NOT_WORKING',
//     'SKILLED_SEMI_SKILLED_WORKER',
//     'AGRICULTURE_ALLIED',
//     'OTHERS'
//   ];
  
//   final List<String> jobRoleOptions = [
//     'SOFTWARE_ENGINEER_IT_PROFESSIONAL',
//     'ACCOUNTANT_AUDITOR',
//     'MARKETING_SALES_EXECUTIVE',
//     'HUMAN_RESOURCES_PROFESSIONAL',
//     'OPERATIONS_MANAGER',
//     'CUSTOMER_SERVICE_REPRESENTATIVE',
//     'ANALYST_CONSULTANT',
//     'CIVIL_SERVANT',
//     'POLICE_OFFICER',
//     'MILITARY_PERSONNEL',
//     'PUBLIC_SCHOOL_TEACHER',
//     'GOVERNMENT_HEALTH_WORKER',
//     'BUSINESS_OWNER_ENTREPRENEUR',
//     'CONSULTANT_FREELANCER',
//     'TRADER_MERCHANT',
//     'REAL_ESTATE_AGENT',
//     'INDEPENDENT_CONTRACTOR',
//     'DOCTOR_PHYSICIAN',
//     'LAWYER_ADVOCATE',
//     'ARCHITECT',
//     'ENGINEER_CERTIFIED',
//     'CHARTERED_ACCOUNTANT',
//     'PHARMACIST',
//     'RETIRED_GOVERNMENT',
//     'RETIRED_PRIVATE_SECTOR',
//     'UNEMPLOYED',
//     'HOMEMAKER',
//     'STUDENT',
//     'DEPENDENT',
//     'ELECTRICIAN',
//     'PLUMBER',
//     'CARPENTER',
//     'MECHANIC',
//     'DRIVER',
//     'SECURITY_GUARD',
//     'FARMER',
//     'FISHERMAN',
//     'LIVESTOCK_RAISER',
//     'RELIGIOUS_WORKER',
//     'ARTIST',
//     'ACTOR',
//     'MUSICIAN',
//     'NGO_SOCIAL_WORKER',
//     'JOURNALIST_MEDIA_PROFESSIONAL'
//   ];
 
//   final List<String> sourceOfFundOptions = [
//     'SALARY_EMPLOYMENT_INCOME',
//     'BUSINESS_INCOME_PROFITS',
//     'SAVINGS_PERSONAL_SAVINGS',
//     'INVESTMENT_INCOME_DIVIDENDS',
//     'INVESTMENT_INCOME_INTEREST',
//     'INVESTMENT_INCOME_CAPITAL_GAINS',
//     'INHERITANCE',
//     'GIFT_DONATION',
//     'RENTAL_INCOME',
//     'SALE_OF_PROPERTY_ASSETS',
//     'PENSION_RETIREMENT_INCOME',
//     'LOAN_CREDIT_FACILITY',
//     'INSURANCE_PAYOUT',
//     'GAMBLING_LOTTERY_WINNINGS',
//     'TRUST_FUND',
//     'GOVERNMENT_BENEFITS_GRANTS',
//     'CRYPTO_ASSET_SALES',
//     'ROYALTIES_LICENSING_FEES',
//     'ALIMONY_SPOUSAL_SUPPORT'
//   ];
  
//   final List<String> identificationTypeOptions = [
//     'PASSPORT',
//     'DRIVING_LICENSE',
//     'VOTER_ID',
//     'PAN_CARD',
//     'ADHAAR_CARD',
//   ];
  
//   final List<String> citizenshipTypeOptions = [
//     'DOMESTIC_CITIZEN',
//     'RESIDENT_FOREIGNER',
//     'NON_RESIDENT_CITIZEN',
//     'NON_RESIDENT_FOREIGNER',
//     'DUAL_CITIZEN',
//     'STATELESS_PERSON',
//     'DIPLOMAT_EMBASSY_PERSONNEL'
//   ];

//   // Country codes with flags
//   final List<Map<String, String>> countryCodes = [
//     {'code': '+1', 'flag': '🇺🇸', 'country': 'US'},
//     {'code': '+44', 'flag': '🇬🇧', 'country': 'UK'},
//     {'code': '+91', 'flag': '🇮🇳', 'country': 'IN'},
//     {'code': '+61', 'flag': '🇦🇺', 'country': 'AU'},
//     {'code': '+49', 'flag': '🇩🇪', 'country': 'DE'},
//     {'code': '+33', 'flag': '🇫🇷', 'country': 'FR'},
//     {'code': '+86', 'flag': '🇨🇳', 'country': 'CN'},
//     {'code': '+81', 'flag': '🇯🇵', 'country': 'JP'},
//   ];

 
//   final List<String> incomeRanges = [
//     'LESS_THAN_50K',
//     'BETWEEN_50K_AND_100K',
//     'BETWEEN_100K_AND_150K',
//     'BETWEEN_150K_AND_200K',
//     'MORE_THAN_200K'
//   ];
 
//   final List<String> occupationTypes = [
//     'SOFTWARE_ENGINEER_IT_PROFESSIONAL', 'ACCOUNTANT_AUDITOR', 'MARKETING_SALES_EXECUTIVE',
//     'HUMAN_RESOURCES_PROFESSIONAL', 'OPERATIONS_MANAGER', 'CUSTOMER_SERVICE_REPRESENTATIVE',
//     'ANALYST_CONSULTANT', 'CIVIL_SERVANT', 'POLICE_OFFICER', 'MILTARY_PERSONNEL', 'PUBLIC_SCHOOL_TEACHER',
//     'GOVERNMENT_HEALTH_WORKER', 'BUSINESS_OWNER_ENTREPRENEUR', 'CONSULTANT_FREELANCER', 'TRADER_MERCHANT',
//     'REAL_ESTATE_AGENT', 'INDEPENDENT_CONTRACTOR', 'DOCTOR_PHYSICIAN', 'LAWYER_ADVOCATE', 'ARCHITECT',
//     'ENGINEER_CERTIFIED', 'CHARTERED_ACCOUNTANT', 'PHARMACIST', 'RETIRED_GOVERNMENT', 'RETIRED_PRIVATE_SECTOR',
//     'UNEMPLOYED', 'HOMEMAKER', 'STUDENT', 'DEPENDENT', 'ELECTRICIAN', 'PLUMBER', 'CARPENTER', 'MECHANIC',
//     'DRIVER', 'SECURITY_GUARD', 'FARMER', 'FISHERMAN', 'LIVESTOCK_RAISER', 'RELIGIOUS_WORKER', 'ARTIST', 'ACTOR',
//     'MUSICIAN', 'NGO_SOCIAL_WORKER', 'JOURNALIST_MEDIA_PROFESSIONAL', 'OTHER'
//   ];
//   final List<String> sourceOfFundTypes = [
//     'SALARY_EMPLOYMENT_INCOME', 'BUSINESS_INCOME_PROFITS', 'SAVINGS_PERSONAL_SAVINGS',
//     'INVESTMENT_INCOME_DIVIDENDS', 'INVESTMENT_INCOME_INTEREST', 'INVESTMENT_INCOME_CAPITAL_GAINS',
//     'INHERITANCE', 'GIFT_DONATION', 'RENTAL_INCOME', 'SALE_OF_PROPERTY_ASSETS', 'PENSION_RETIREMENT_INCOME',
//     'LOAN_CREDIT_FACILITY', 'INSURANCE_PAYOUT', 'GAMBLING_LOTTERY_WINNINGS', 'TRUST_FUND',
//     'GOVERNMENT_BENEFITS_GRANTS', 'CRYPTO_ASSET_SALES', 'ROYALTIES_LICENSING_FEES',
//     'ALIMONY_SPOUSAL_SUPPORT', 'OTHER'
//   ];
//   final List<String> experienceOptions = [
//     'Limited Experience', 'Moderate Experience', 'Extensive Experience', 'Professional'
//   ];
//   final List<String> productTypes = ['STOCKS', 'BONDS', 'MUTUAL_FUNDS', 'OPTIONS', 'FUTURES', 'CRYPTOCURRENCY', 'FOREX'];
//   final List<String> tradingFrequencies = ['DAILY', 'WEEKLY', 'MONTHLY', 'RARELY'];
//   final List<String> investmentObjectives = ['Capital preservation', 'Growth', 'Speculation', 'Income generation', 'OTHER'];
//   final List<String> idTypes = ['PASSPORT', 'DRIVING_LICENSE', 'VOTER_ID', 'PAN_CARD', 'ADHAAR_CARD', 'SOCIAL_SECURITY_NUMBER'];
//   final List<String> citizenshipTypes = [
//     'DOMESTIC_CITIZEN', 'RESIDENT_FOREIGNER', 'NON_RESIDENT_CITIZEN', 'NON_RESIDENT_FOREIGNER',
//     'DUAL_CITIZEN', 'STATELESS_PERSON', 'DIPLOMAT_EMBASSY_PERSONNEL'
//   ];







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

//   Future<void> _pickDate() async {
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
//             print("Real SSN captured: $ssn");
//           },
//         );
//       },
//     );
//   }

// void _submitForm() {
//   if (_formKey.currentState!.validate()) {
//     // Check if SSN is entered
//     if (realSSN.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('❗Please enter your Social Security Number'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//       return;
//     }

//     bool allUploaded = uploadedFiles.values.every((file) => file.isNotEmpty);

//     if (!allUploaded) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('❗Please upload all required documents'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//       return;
//     }

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('✅ KYC Form Submitted Successfully'),
//         backgroundColor: Colors.greenAccent,
//         duration: Duration(seconds: 2),
//       ),
//     );

//     // Wait for the snack bar to finish before navigating
//     Future.delayed(const Duration(seconds: 2), () {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const ScreenerPage()),
//       );
//     });

//     // Backend logic can be placed here
//   }
// }

//   @override
//   void dispose() {
//     fullNameController.dispose();
//     dobController.dispose();
//     addressController.dispose();
//     citizenshipController.dispose();
//     ssnController.dispose();
//     phoneController.dispose();
//     emailController.dispose();
//     otherIncomeObjectiveController.dispose();
//     otherIncomeExperienceController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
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
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.white70,
//                               ),
//                             ),
//                           ),
//                         _buildDropdownField("Gender", selectedGender, genderOptions, (value) {
//                           setState(() {
//                             selectedGender = value;
//                           });
//                         }),
//                         _buildDropdownField("Marital Status", selectedMaritalStatus, maritalStatusOptions, (value) {
//                           setState(() {
//                             selectedMaritalStatus = value;
//                           });
//                         }),


//                         //adress 

//                       const Text(
//   "current adress Information",
//   style: TextStyle(
//     fontSize: 18,
//     fontWeight: FontWeight.bold,
//     color: Colors.white,
//   ),
// ),
// const SizedBox(height: 10),

// Card(
//   color: Colors.grey[900],
//   elevation: 4,
//   shape: RoundedRectangleBorder(
//     borderRadius: BorderRadius.circular(12),
//     side: BorderSide(color: Colors.tealAccent, width: 1),
//   ),
//   child: Padding(
//     padding: const EdgeInsets.all(16.0),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         TextFormField(
//           controller: pincodeController,
//           decoration: InputDecoration(
//             labelText: 'Pincode',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.location_on),
//           ),
//           keyboardType: TextInputType.number,
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your pincode';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: countryController,
//           decoration: InputDecoration(
//             labelText: 'Country',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.public),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your country';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: cityController,
//           decoration: InputDecoration(
//             labelText: 'City',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.location_city),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your city';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: nearbyLocationController,
//           decoration: InputDecoration(
//             labelText: 'Nearby Location',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.map),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter a nearby location';
//             }
//             return null;
//           },
//         ),
//       ],
//     ),
//   ),
// ),
// const SizedBox(height: 20),
//            //adress 

//                       const Text(
//   "Permanent adress Information",
//   style: TextStyle(
//     fontSize: 18,
//     fontWeight: FontWeight.bold,
//     color: Colors.white,
//   ),
// ),
// const SizedBox(height: 10),

// Card(
//   color: Colors.grey[900],
//   elevation: 4,
//   shape: RoundedRectangleBorder(
//     borderRadius: BorderRadius.circular(12),
//     side: BorderSide(color: Colors.tealAccent, width: 1),
//   ),
//   child: Padding(
//     padding: const EdgeInsets.all(16.0),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         TextFormField(
//           controller: pincodeController,
//           decoration: InputDecoration(
//             labelText: 'Pincode',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.location_on),
//           ),
//           keyboardType: TextInputType.number,
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your pincode';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: countryController,
//           decoration: InputDecoration(
//             labelText: 'Country',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.public),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your country';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: cityController,
//           decoration: InputDecoration(
//             labelText: 'City',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.location_city),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter your city';
//             }
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),

//         TextFormField(
//           controller: nearbyLocationController,
//           decoration: InputDecoration(
//             labelText: 'Nearby Location',
//             border: OutlineInputBorder(),
//             prefixIcon: Icon(Icons.map),
//           ),
//           validator: (value) {
//             if (value == null || value.isEmpty) {
//               return 'Please enter a nearby location';
//             }
//             return null;
//           },
//         ),
//       ],
//     ),
//   ),
// ),
// const SizedBox(height: 20),


//                         _buildDropdownField("Citizenship Type", selectedCitizenshipType, citizenshipTypeOptions, (value) {
//                           setState(() {
//                             selectedCitizenshipType = value;
//                           });
//                         }),
//                         _buildDropdownField("Identification Type", selectedIdentificationType, identificationTypeOptions, (value) {
//                           setState(() {
//                             selectedIdentificationType = value;
//                           });
//                         }),
                        
//                         // Updated SSN Display Field
//                         _buildSSNDisplayField(),
                        
//                         // Updated Phone Field
//                         _buildPhoneField(),
                        
//                         _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
//                         _buildIncomeObjectiveSection(),
//                         _buildIncomeExperienceSection(),
//                       ],
//                     ),
//                   ),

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
//                         _buildDropdownField("Occupation Type", selectedOccupationType, occupationTypeOptions, (value) {
//                           setState(() {
//                             selectedOccupationType = value;
//                           });
//                         }),
//                         _buildDropdownField("Job Role", selectedJobRole, jobRoleOptions, (value) {
//                           setState(() {
//                             selectedJobRole = value;
//                           });
//                         }),
//                         _buildDropdownField("Income Range", selectedIncomeRange, incomeRangeOptions, (value) {
//                           setState(() {
//                             selectedIncomeRange = value;
//                           });
//                         }),
                        
//                         _buildDropdownField("Source of Funds", selectedSourceOfFund, sourceOfFundOptions, (value) {
//                           setState(() {
//                             selectedSourceOfFund = value;
//                           });
//                         }),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 24),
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
//                         onPressed: _submitForm,
//                         icon: const Icon(Icons.check_circle),
//                         label: const Text("Submit KYC"),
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
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildIncomeObjectiveSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Income Objective", 
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.white60,
//               fontSize: 16,
//             ),
//           ),
//           const SizedBox(height: 8),
//           DropdownButtonFormField<String>(
//             value: selectedIncomeObjective,
//             decoration: InputDecoration(
//               filled: true,
//               fillColor: const Color(0xFF2A2A2A),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             ),
//             dropdownColor: const Color(0xFF2A2A2A),
//             style: const TextStyle(color: Colors.white),
//             icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
//             items: incomeObjectiveOptions
//                 .map((label) => DropdownMenuItem<String>(
//                       value: label,
//                       child: Text(
//                         label,
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                     ))
//                 .toList(),
//             onChanged: (value) {
//               setState(() {
//                 selectedIncomeObjective = value;
//                 showOtherIncomeObjective = (selectedIncomeObjective == 'Other');
//               });
//             },
//             validator: (value) {
//               if (value == null || value.isEmpty) return 'Please select income objective';
//               return null;
//             },
//           ),
//           if (showOtherIncomeObjective) ...[
//             const SizedBox(height: 8.0),
//             TextFormField(
//               controller: otherIncomeObjectiveController,
//               style: const TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 labelText: "Please specify",
//                 labelStyle: const TextStyle(color: Colors.white60),
//                 filled: true,
//                 fillColor: const Color(0xFF2A2A2A),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               ),
//               validator: (value) {
//                 if (showOtherIncomeObjective && (value == null || value.isEmpty)) {
//                   return 'Please specify income objective';
//                 }
//                 return null;
//               },
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildIncomeExperienceSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Income Experience", 
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.white60,
//               fontSize: 16,
//             ),
//           ),
//           const SizedBox(height: 8),
//           DropdownButtonFormField<String>(
//             value: selectedIncomeExperience,
//             decoration: InputDecoration(
//               filled: true,
//               fillColor: const Color(0xFF2A2A2A),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             ),
//             dropdownColor: const Color(0xFF2A2A2A),
//             style: const TextStyle(color: Colors.white),
//             icon: const Icon(Icons.arrow_drop_down, color: Colors.white60),
//             items: incomeExperienceOptions
//                 .map((label) => DropdownMenuItem<String>(
//                       value: label,
//                       child: Text(
//                         label,
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                     ))
//                 .toList(),
//             onChanged: (value) {
//               setState(() {
//                 selectedIncomeExperience = value;
//                 showOtherIncomeExperience = (selectedIncomeExperience == 'Other');
//               });
//             },
//             validator: (value) {
//               if (value == null || value.isEmpty) return 'Please select income experience';
//               return null;
//             },
//           ),
//           if (showOtherIncomeExperience) ...[
//             const SizedBox(height: 8.0),
//             TextFormField(
//               controller: otherIncomeExperienceController,
//               style: const TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 labelText: "Please specify",
//                 labelStyle: const TextStyle(color: Colors.white60),
//                 filled: true,
//                 fillColor: const Color(0xFF2A2A2A),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(10),
//                   borderSide: BorderSide.none,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               ),
//               validator: (value) {
//                 if (showOtherIncomeExperience && (value == null || value.isEmpty)) {
//                   return 'Please specify income experience';
//                 }
//                 return null;
//               },
//             ),
//           ],
//         ],
//       ),
//     );
//   }

  


//   Widget _buildTextField(String label, TextEditingController controller,
//       {TextInputType keyboardType = TextInputType.text}) {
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
//           if (value == null || value.isEmpty) return 'Required';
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
//               option.replaceAll('_', ' ').toLowerCase().split(' ').map((word) => 
//                 word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' '),
//               style: const TextStyle(color: Colors.white),
//             ),
//           );
//         }).toList(),
//         onChanged: onChanged,
//         validator: (value) {
//           if (value == null || value.isEmpty) return 'Please select $label';
//           return null;
//         },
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
//                         title: const Text(
//                           'SSN Information',
//                           style: TextStyle(color: Colors.white),
//                         ),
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
//                   child: const Icon(
//                     Icons.info_outline,
//                     color: Colors.blueAccent,
//                     size: 20,
//                   ),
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
//             // Country Code Dropdown
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//               decoration: const BoxDecoration(
//                 border: Border(
//                   right: BorderSide(color: Colors.white24, width: 1),
//                 ),
//               ),
//               child: DropdownButton<String>(
//                 value: selectedCountryCode,
//                 dropdownColor: const Color(0xFF2A2A2A),
//                 style: const TextStyle(color: Colors.white, fontSize: 16),
//                 underline: const SizedBox(),
//                 icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white60, size: 20),
//                 items: countryCodes.map((country) {
//                   return DropdownMenuItem<String>(
//                     value: country['code'],
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           country['flag']!,
//                           style: const TextStyle(fontSize: 18),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           country['code']!,
//                           style: const TextStyle(color: Colors.white),
//                         ),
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
//               style: const TextStyle(
//                 fontSize: 16,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => _pickFile(label),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF333333),
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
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
//       // Limit to 10 digits
//       final truncated = digitsOnly.substring(0, 10);
//       return TextEditingValue(
//         text: '(${truncated.substring(0, 3)}) ${truncated.substring(3, 6)}-${truncated.substring(6)}',
//         selection: TextSelection.collapsed(offset: 14),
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
            
//             // Hidden SSN Input Field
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
            
//             // Security Notice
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
//           child: const Text(
//             'Cancel',
//             style: TextStyle(color: Colors.white54, fontSize: 16),
//           ),
//         ),
//         ElevatedButton(
//           onPressed: _isValidSSN
//               ? () {
//                   String cleanSSN = _hiddenSSNController.text.replaceAll(RegExp(r'[^0-9]'), '');
//                   widget.onSSNEntered(cleanSSN);
//                   Navigator.of(context).pop();
                  
//                   // Show confirmation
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
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           child: const Text(
//             'Confirm',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//           ),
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
//       // Limit to 9 digits
//       final truncated = digitsOnly.substring(0, 9);
//       return TextEditingValue(
//         text: '${truncated.substring(0, 3)}-${truncated.substring(3, 5)}-${truncated.substring(5)}',
//         selection: TextSelection.collapsed(offset: 11),
//       );
//     }
//   }
// }








































import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: KycForm(),
  ));
}

// Replace with your base URL and token
const String baseUrl = "http://kyoku.poulastaa.shop:9002";
const String bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVUJKRUNUX1NFUlZFUl9BVVRIRU5USUNBVElPTiIsImlzcyI6InNlbmRlci1taWNyb3NlcnZpY2UiLCJhdWQiOlsicmVjZWl2ZXItbWljcm9zZXJ2aWNlIl0sIkNMQUlNX0tFWSI6IntcInVzZXJJZFwiOjEsXCJ1c2VybmFtZVwiOlwiUG91bGFzdGFhIERhc1wiLFwiZW1haWxcIjpcInBvdWxhc3RhYWRhczJAZ21haWwuY29tXCIsXCJ1c2VyVHlwZVwiOlwiRU1BSUxcIn0iLCJpYXQiOjE3NTE1NTk2NzYsImV4cCI6MTc1MTY0NjA3Nn0.hiKpudwrjWsW1DbtUdcU9ZoV_ZxHqqtZR_UDu6Ox6tk";
class KycForm extends StatefulWidget {
  const KycForm({super.key});

  @override
  State<KycForm> createState() => _KycFormState();
}

class _KycFormState extends State<KycForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final phoneController = TextEditingController();
  final identityNumberController = TextEditingController();
  final houseNumber1Controller = TextEditingController();
  final street1Controller = TextEditingController();
  final city1Controller = TextEditingController();
  final zipCode1Controller = TextEditingController();
  final state1Controller = TextEditingController();
  final country1Controller = TextEditingController();
  final houseNumber2Controller = TextEditingController();
  final street2Controller = TextEditingController();
  final city2Controller = TextEditingController();
  final zipCode2Controller = TextEditingController();
  final state2Controller = TextEditingController();
  final country2Controller = TextEditingController();

  // Dropdown selected values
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

  // Date of Birth
  DateTime? selectedDOB;

  // Static data from API
  Map<String, List<dynamic>> staticData = {};
  bool isLoading = true;
  String responseMessage = '';

  @override
  void initState() {
    super.initState();
    fetchStaticData();
    // Set default values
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
    setState(() => isLoading = true);
    
    try {
    
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/user/staticKYC'),
       // headers: {'Authorization': 'Bearer $bearerToken'},
      ).timeout(const Duration(seconds: 20));

  print(response);
    print(response.reasonPhrase);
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
      } else {
        handleErrorResponse(response);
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

  Future<void> submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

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

    final body = {
      "token": bearerToken,
      "payload": payload,
    };

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/user/setupKYC'),
        headers: {
          'Authorization': 'Bearer $bearerToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 || response.statusCode == 201) {
        showSnackbar('✅ KYC Submitted Successfully');
        setState(() => responseMessage = 'Success! ${response.body}');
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

  Widget buildDropdown({
    required String label,
    required List items,
    required int? selectedValue,
    required Function(int?) onChanged,
  }) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.red),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('No options for $label available', style: const TextStyle(color: Colors.red)),
      );
    }

    return DropdownButtonFormField<int>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      value: selectedValue,
      items: items.map<DropdownMenuItem<int>>((item) {
        final id = item['id'];
        final name = item['type'];
        return DropdownMenuItem<int>(
          value: id,
          child: Text(name),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Please select $label' : null,
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: isRequired
          ? (value) => value == null || value.isEmpty ? 'Please enter $label' : null
          : null,
    );
  }

  Widget buildDatePicker() {
    return InkWell(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: selectedDOB ?? DateTime(1990, 1, 1),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() {
            selectedDOB = picked;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDOB != null
                  ? '${selectedDOB!.day}/${selectedDOB!.month}/${selectedDOB!.year}'
                  : 'Select Date of Birth',
              style: TextStyle(
                color: selectedDOB != null ? Colors.black : Colors.grey[600],
              ),
            ),
            const Icon(Icons.calendar_today),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Form'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Information Section
              const Text(
                'Personal Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Gender',
                items: staticData['gender'] ?? [],
                selectedValue: genderTypeId,
                onChanged: (v) => setState(() => genderTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDatePicker(),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Marital Status',
                items: staticData['maritalStatus'] ?? [],
                selectedValue: maritalStatusTypeId,
                onChanged: (v) => setState(() => maritalStatusTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Income Range',
                items: staticData['incomeRange'] ?? [],
                selectedValue: incomeRangeTypeId,
                onChanged: (v) => setState(() => incomeRangeTypeId = v),
              ),
              const SizedBox(height: 24),

              // Contact Information Section
              const Text(
                'Contact Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Phone Type',
                items: staticData['phoneType'] ?? [],
                selectedValue: phoneTypeId,
                onChanged: (v) => setState(() => phoneTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Phone Number',
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),

              // Professional Information Section
              const Text(
                'Professional Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Occupation',
                items: staticData['occupation'] ?? [],
                selectedValue: occupationTypeId,
                onChanged: (v) => setState(() => occupationTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Source of Fund',
                items: staticData['sourceOfFund'] ?? [],
                selectedValue: sourceOfFundTypeId,
                onChanged: (v) => setState(() => sourceOfFundTypeId = v),
              ),
              const SizedBox(height: 24),

              // Investment Information Section
              const Text(
                'Investment Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Investment Experience',
                items: staticData['investmentExperience'] ?? [],
                selectedValue: investmentExperienceTypeId,
                onChanged: (v) => setState(() => investmentExperienceTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Product Type',
                items: staticData['productType'] ?? [],
                selectedValue: productTypeId,
                onChanged: (v) => setState(() => productTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Trading Frequency',
                items: staticData['tradingFrequency'] ?? [],
                selectedValue: tradingFrequencyTypeId,
                onChanged: (v) => setState(() => tradingFrequencyTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Investment Objective',
                items: staticData['investmentObjective'] ?? [],
                selectedValue: investmentObjectiveTypeId,
                onChanged: (v) => setState(() => investmentObjectiveTypeId = v),
              ),
              const SizedBox(height: 24),

              // Address 1 Section
              const Text(
                'Primary Address',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Primary Address Type',
                items: staticData['addressType'] ?? [],
                selectedValue: addressTypeId1,
                onChanged: (v) => setState(() => addressTypeId1 = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Primary Citizenship',
                items: staticData['citizenShip'] ?? [],
                selectedValue: citizenShipId1,
                onChanged: (v) => setState(() => citizenShipId1 = v),
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'House Number',
                controller: houseNumber1Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Street',
                controller: street1Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'City',
                controller: city1Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'ZIP Code',
                controller: zipCode1Controller,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'State',
                controller: state1Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Country',
                controller: country1Controller,
              ),
              const SizedBox(height: 24),

              // Address 2 Section
              const Text(
                'Secondary Address',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Secondary Address Type',
                items: staticData['addressType'] ?? [],
                selectedValue: addressTypeId2,
                onChanged: (v) => setState(() => addressTypeId2 = v),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Secondary Citizenship',
                items: staticData['citizenShip'] ?? [],
                selectedValue: citizenShipId2,
                onChanged: (v) => setState(() => citizenShipId2 = v),
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'House Number',
                controller: houseNumber2Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Street',
                controller: street2Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'City',
                controller: city2Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'ZIP Code',
                controller: zipCode2Controller,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'State',
                controller: state2Controller,
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Country',
                controller: country2Controller,
              ),
              const SizedBox(height: 24),

              // Identity Section
              const Text(
                'Identity Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              buildDropdown(
                label: 'Identity Type',
                items: staticData['identityType'] ?? [],
                selectedValue: identityTypeId,
                onChanged: (v) => setState(() => identityTypeId = v),
              ),
              const SizedBox(height: 16),
              
              buildTextField(
                label: 'Identity Number',
                controller: identityNumberController,
              ),
              const SizedBox(height: 32),

              // Submit Button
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
            ],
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
    super.dispose();
  }
}








