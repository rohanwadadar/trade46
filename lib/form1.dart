import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'screener.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController currentHouseNumberController = TextEditingController();
  final TextEditingController currentStreetController = TextEditingController();
  final TextEditingController currentCityController = TextEditingController();
  final TextEditingController currentZipCodeController = TextEditingController();
  final TextEditingController currentStateController = TextEditingController();
  final TextEditingController currentCountryController = TextEditingController();
  
  final TextEditingController permanentHouseNumberController = TextEditingController();
  final TextEditingController permanentStreetController = TextEditingController();
  final TextEditingController permanentCityController = TextEditingController();
  final TextEditingController permanentZipCodeController = TextEditingController();
  final TextEditingController permanentStateController = TextEditingController();
  final TextEditingController permanentCountryController = TextEditingController();
  
  final TextEditingController identityNumberController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String realSSN = '';
  String? selectedCountryCode = '+91';
  DateTime? selectedDOB;
  int? age;
  String maskedSSN = "";

  // API Configuration
  final String baseUrl = 'http://kyoku.poulastaa.shop:8080';
  final String authToken = 'Bearer eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJBVVRIX0FDQ0VTUyIsImF1ZCI6Imp3dC1hdWRpZW5jZSIsImlzcyI6Imh0dHA6Ly8wLjAuMC4wOjkwMDAvIiwiQUNDRVNTX1RPS0VOX0tFWSI6InBvdWxhc3RhYWRhczJAZ21haWwuY29tIiwiZXhwIjoxNzUwMjg1MjMwfQ.K1dqfXPnXX8wXM8d95cissWWCF

1Cy_7kIudEM5etY9NbO9426LX-JMazRIt4hpiSWdZPRA-VCMPL73vzRKmtQ';

  // Dropdown selections with IDs
  int? selectedGenderId;
  int? selectedIncomeRangeId;
  int? selectedMaritalStatusId;
  int? selectedOccupationTypeId;
  int? selectedSourceOfFundId;
  int? selectedIdentificationTypeId;
  int? selectedCitizenshipId;
  int? selectedInvestmentExperienceId;
  int? selectedInvestmentObjectiveId;
  int? selectedProductTypeId;
  int? selectedTradingFrequencyId;

  // Static data from API
  Map<String, dynamic> staticData = {};
  bool isLoadingStaticData = true;

  Map<String, String> uploadedFiles = {
    "Government-issued ID": "",
    "Photo Upload": "",
    "Proof of Address": "",
    "Income Certificate": "",
  };

  // Country codes with flags
  final List<Map<String, String>> countryCodes = [
    {'code': '+91', 'flag': '🇮🇳', 'country': 'IN'},
    {'code': '+1', 'flag': '🇺🇸', 'country': 'US'},
    {'code': '+44', 'flag': '🇬🇧', 'country': 'UK'},
    {'code': '+61', 'flag': '🇦🇺', 'country': 'AU'},
    {'code': '+49', 'flag': '🇩🇪', 'country': 'DE'},
    {'code': '+33', 'flag': '🇫🇷', 'country': 'FR'},
    {'code': '+86', 'flag': '🇨🇳', 'country': 'CN'},
    {'code': '+81', 'flag': '🇯🇵', 'country': 'JP'},
  ];

  @override
  void initState() {
    super.initState();
    _loadStaticData();
  }

  Future<void> _loadStaticData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/user/staticKYC'),
        headers: {
          'Authorization': authToken,
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          staticData = json.decode(response.body);
          isLoadingStaticData = false;
        });
      } else {
        throw Exception('Failed to load static data');
      }
    } catch (e) {
      setState(() {
        isLoadingStaticData = false;
      });
      _showErrorSnackBar('Failed to load form data: $e');
    }
  }

  void calculateAge(DateTime dob) {
    final today = DateTime.now();
    int calculatedAge = today.year - dob.year;
    if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
      calculatedAge--;
    }
    setState(() {
      age = calculatedAge;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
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
        dobController.text = DateFormat('yyyy-MM-dd').format(picked);
        calculateAge(picked);
      });
    }
  }

  Future<void> _pickFile(String label) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        uploadedFiles[label] = result.files.single.name;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('📤 $label uploaded: ${result.files.single.name}'),
            backgroundColor: Colors.blueAccent,
          ),
        );
      }
    }
  }

  void _showSSNDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return SSNInputDialog(
          onSSNEntered: (ssn) {
            setState(() {
              realSSN = ssn;
              if (ssn.length >= 4) {
                maskedSSN = "*** *** ${ssn.substring(ssn.length - 4)}";
              } else {
                maskedSSN = "*** *** ****";
              }
            });
          },
        );
      },
    );
  }



  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (realSSN.isEmpty) {
        _showErrorSnackBar('Please enter your Identity Number');
        return;
      }

      bool allUploaded = uploadedFiles.values.every((file) => file.isNotEmpty);
      if (!allUploaded) {
        _showErrorSnackBar('Please upload all required documents');
        return;
      }

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      try {
        // Prepare API payload
        final payload = {
          "phone": {
            "phoneTypeId": 2, // Assuming mobile phone type
            "phoneNumber": phoneController.text.replaceAll(RegExp(r'[^\d]'), '')
          },
          "userInfo": {
            "occupationType": {
              "typeId": selectedOccupationTypeId ?? 1
            },
            "sourceOfFundType": {
              "typeId": selectedSourceOfFundId ?? 1
            },
            "investmentExperienceTypeId": selectedInvestmentExperienceId ?? 1,
            "productTypeId": selectedProductTypeId ?? 1,
            "tradingFrequencyTypeId": selectedTradingFrequencyId ?? 1,
            "investmentObjectiveType": {
              "typeId": selectedInvestmentObjectiveId ?? 1
            },
            "bDate": selectedDOB?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
            "genderTypeId": selectedGenderId ?? 1,
            "incomeRangeTypeId": selectedIncomeRangeId ?? 1,
            "maritalStatusTypeId": selectedMaritalStatusId ?? 1
          },
          "address": [
            {
              "typeId": 1, // Current address
              "citizenShipId": selectedCitizenshipId ?? 1,
              "houseNumber": currentHouseNumberController.text,
              "street": currentStreetController.text,
              "city": currentCityController.text,
              "zipCode": int.tryParse(currentZipCodeController.text) ?? 0,
              "state": currentStateController.text,
              "country": currentCountryController.text
            },
            {
              "typeId": 2, // Permanent address
              "citizenShipId": selectedCitizenshipId ?? 1,
              "houseNumber": permanentHouseNumberController.text,
              "street": permanentStreetController.text,
              "city": permanentCityController.text,
              "zipCode": int.tryParse(permanentZipCodeController.text) ?? 0,
              "state": permanentStateController.text,
              "country": permanentCountryController.text
            }
          ],
          "identity": {
            "typeId": selectedIdentificationTypeId ?? 1,
            "number": realSSN
          }
        };

        final response = await http.post(
          Uri.parse('$baseUrl/api/v1/user/setupKYC'),
          headers: {
            'Authorization': authToken,
            'Content-Type': 'application/json',
          },
          body: json.encode(payload),
        );

        Navigator.pop(context); // Close loading dialog

        if (response.statusCode == 200 || response.statusCode == 201) {
          _showSuccessSnackBar('KYC Form Submitted Successfully');
          
          Future.delayed(const Duration(seconds: 2), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ScreenerPage()),
            );
          });
        } else {
          _showErrorSnackBar('Failed to submit KYC form: ${response.statusCode}');
        }
      } catch (e) {
        Navigator.pop(context); // Close loading dialog
        _showErrorSnackBar('Error submitting form: $e');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❗ $message'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ $message'),
        backgroundColor: Colors.greenAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    dobController.dispose();
    currentHouseNumberController.dispose();
    currentStreetController.dispose();
    currentCityController.dispose();
    currentZipCodeController.dispose();
    currentStateController.dispose();
    currentCountryController.dispose();
    permanentHouseNumberController.dispose();
    permanentStreetController.dispose();
    permanentCityController.dispose();
    permanentZipCodeController.dispose();
    permanentStateController.dispose();
    permanentCountryController.dispose();
    identityNumberController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingStaticData) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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
                        _buildApiDropdownField("Gender", selectedGenderId, staticData['gender'], (value) {
                          setState(() {
                            selectedGenderId = value;
                          });
                        }),
                        _buildApiDropdownField("Marital Status", selectedMaritalStatusId, staticData['maritalStatus'], (value) {
                          setState(() {
                            selectedMaritalStatusId = value;
                          });
                        }),
                        _buildApiDropdownField("Income Range", selectedIncomeRangeId, staticData['incomeRange'], (value) {
                          setState(() {
                            selectedIncomeRangeId = value;
                          });
                        }),
                        _buildApiDropdownField("Citizenship Type", selectedCitizenshipId, staticData['citizenShip'], (value) {
                          setState(() {
                            selectedCitizenshipId = value;
                          });
                        }),
                        _buildApiDropdownField("Identification Type", selectedIdentificationTypeId, staticData['identityType'], (value) {
                          setState(() {
                            selectedIdentificationTypeId = value;
                          });
                        }),
                        
                        // Current Address Section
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
                            side: const BorderSide(color: Colors.tealAccent, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTextField("House Number", currentHouseNumberController),
                                _buildTextField("Street", currentStreetController),
                                _buildTextField("City", currentCityController),
                                _buildTextField("Zip Code", currentZipCodeController, keyboardType: TextInputType.number),
                                _buildTextField("State", currentStateController),
                                _buildTextField("Country", currentCountryController),
                              ],
                            ),
                          ),
                        ),
                        
                        // Permanent Address Section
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
                            side: const BorderSide(color: Colors.tealAccent, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTextField("House Number", permanentHouseNumberController),
                                _buildTextField("Street", permanentStreetController),
                                _buildTextField("City", permanentCityController),
                                _buildTextField("Zip Code", permanentZipCodeController, keyboardType: TextInputType.number),
                                _buildTextField("State", permanentStateController),
                                _buildTextField("Country", permanentCountryController),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        _buildSSNDisplayField(),
                        _buildPhoneField(),
                        _buildTextField("Email Address", emailController, keyboardType: TextInputType.emailAddress),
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
                        _buildApiDropdownField("Occupation Type", selectedOccupationTypeId, staticData['occupationType'], (value) {
                          setState(() {
                            selectedOccupationTypeId = value;
                          });
                        }),
                        _buildApiDropdownField("Source of Funds", selectedSourceOfFundId, staticData['sourceOfFund'], (value) {
                          setState(() {
                            selectedSourceOfFundId = value;
                          });
                        }),
                        _buildApiDropdownField("Investment Experience", selectedInvestmentExperienceId, staticData['investmentExperience'], (value) {
                          setState(() {
                            selectedInvestmentExperienceId = value;
                          });
                        }),
                        _buildApiDropdownField("Investment Objective", selectedInvestmentObjectiveId, staticData['investmentObjective'], (value) {
                          setState(() {
                            selectedInvestmentObjectiveId = value;
                          });
                        }),
                        _buildApiDropdownField("Product Type", selectedProductTypeId, staticData['productType'], (value) {
                          setState(() {
                            selectedProductTypeId = value;
                          });
                        }),
                        _buildApiDropdownField("Trading Frequency", selectedTradingFrequencyId, staticData['tradingFrequency'], (value) {
                          setState(() {
                            selectedTradingFrequencyId = value;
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

  Widget _buildApiDropdownField(String label, int? selectedValue, List<dynamic>? options, Function(int?) onChanged) {
    if (options == null || options.isEmpty) {
      return const SizedBox.shrink();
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
        items: options.map<DropdownMenuItem<int>>((option) {
          return DropdownMenuItem<int>(
            value: option['id'],
            child: Text(
              option['name'] ?? option['type'] ?? 'Unknown',
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null) return 'Please select $label';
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
                    maskedSSN.isEmpty ? "Identity Number" : maskedSSN,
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
                          'Identity Information',
                          style: TextStyle(color: Colors.white),
                        ),
                        content: const Text(
                          'Your Identity Number is encrypted and securely stored. Only the last 4 digits are displayed for security purposes.',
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
                icon: const Icon(Icons.keyboard_arrow_down, color