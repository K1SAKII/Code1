import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'otp_verification_screen.dart';
import 'philippine_locations.dart';

class Register2Screen extends StatefulWidget {
  final String email;
  final String password;
  final String contactNumber;

  const Register2Screen({
    super.key,
    required this.email,
    required this.password,
    required this.contactNumber,
  });

  @override
  State<Register2Screen> createState() => _Register2ScreenState();
}

class _Register2ScreenState extends State<Register2Screen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final birthDateController = TextEditingController();
  String? selectedRole;
  final List<String> roles = ['Fisher', 'Resident'];

  String? selectedGender = 'Female';
  DateTime? selectedBirthDate;

  String? selectedRegion;
  String? selectedProvince;
  String? selectedMunicipality;
  String? selectedBarangay;

  @override
  void initState() {
    super.initState();

    firstNameController.addListener(() {
      _capitalizeAllWords(firstNameController);
    });

    lastNameController.addListener(() {
      _capitalizeAllWords(lastNameController);
    });
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    birthDateController.dispose();
    super.dispose();
  }

  void _capitalizeAllWords(TextEditingController controller) {
    final text = controller.text;
    if (text.isEmpty) return;

    final formatted = text
        .split(' ')
        .map((word) => word.isNotEmpty
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : '')
        .join(' ');

    if (formatted != text) {
      final cursorPos = controller.selection.baseOffset;
      controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: cursorPos),
      );
    }
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedBirthDate = picked;
        birthDateController.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  List<String> getRegions() => locationData.keys.toList();
  List<String> getProvinces() =>
      selectedRegion == null ? [] : locationData[selectedRegion!]!.keys.toList();
  List<String> getMunicipalities() =>
      (selectedRegion == null || selectedProvince == null)
          ? []
          : locationData[selectedRegion!]![selectedProvince!]!.keys.toList();
  List<String> getBarangays() =>
      (selectedRegion == null ||
              selectedProvince == null ||
              selectedMunicipality == null)
          ? []
          : locationData[selectedRegion!]![selectedProvince!]![selectedMunicipality!] ?? [];

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _register() async {
    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        selectedRole == null ||
        selectedBirthDate == null ||
        selectedGender == null ||
        selectedRegion == null ||
        selectedProvince == null ||
        selectedMunicipality == null ||
        selectedBarangay == null) {
      _showMessage("Please complete all required fields.");
      return;
    }

    final userData = {
      'email': widget.email,
      'contact_number': widget.contactNumber,
      'password': widget.password,
      'first_name': firstNameController.text.trim(),
      'last_name': lastNameController.text.trim(),
      'birth_date': selectedBirthDate?.toIso8601String(),
      'gender': selectedGender,
      'role': selectedRole,
      'region': selectedRegion,
      'province': selectedProvince,
      'municipality': selectedMunicipality,
      'barangay': selectedBarangay,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OTPVerificationScreen(
          phoneNumber: widget.contactNumber,
          userData: userData,
          verificationId: '', // Replace if needed in OTP screen
        ),
      ),
    );
  }

  InputDecoration buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      filled: true,
      fillColor: const Color.fromARGB(153, 255, 255, 255),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.black26),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(219, 228, 237, 1),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1000),
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black26),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Personal Information",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Image.asset(
                    'assets/image.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: firstNameController,
                          decoration: buildInputDecoration("First Name"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: lastNameController,
                          decoration: buildInputDecoration("Last Name"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: birthDateController,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: buildInputDecoration("Birthdate").copyWith(
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    decoration: buildInputDecoration("Role"),
                    items: roles
                        .map((role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => selectedRole = val),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedGender,
                    decoration: buildInputDecoration("Gender"),
                    items: ['Female', 'Male']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) => setState(() => selectedGender = val),
                  ),
                  const SizedBox(height: 12),
                  _buildDropdown("Region", selectedRegion, getRegions(), (val) {
                    setState(() {
                      selectedRegion = val;
                      selectedProvince = null;
                      selectedMunicipality = null;
                      selectedBarangay = null;
                    });
                  }),
                  const SizedBox(height: 12),
                  _buildDropdown("Province", selectedProvince, getProvinces(), (val) {
                    setState(() {
                      selectedProvince = val;
                      selectedMunicipality = null;
                      selectedBarangay = null;
                    });
                  }),
                  const SizedBox(height: 12),
                  _buildDropdown("Municipality / City", selectedMunicipality, getMunicipalities(), (val) {
                    setState(() {
                      selectedMunicipality = val;
                      selectedBarangay = null;
                    });
                  }),
                  const SizedBox(height: 12),
                  _buildDropdown("Barangay", selectedBarangay, getBarangays(), (val) {
                    setState(() => selectedBarangay = val);
                  }),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDCE3F0),
                            foregroundColor: Colors.black87,
                            elevation: 4,
                            shadowColor: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text("Back"),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A2B4C),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text("Signup"),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: buildInputDecoration(label),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }
}
