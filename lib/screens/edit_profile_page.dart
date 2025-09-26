import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'philippine_locations.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfilePage({super.key, required this.userData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController birthdateController;

  String? selectedRole;
  String? selectedGender;
  String? selectedRegion;
  String? selectedProvince;
  String? selectedMunicipality;
  String? selectedBarangay;

  List<String> provinceList = [];
  List<String> municipalityList = [];
  List<String> barangayList = [];

  File? _profileImage;
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    firstNameController = TextEditingController(text: widget.userData['firstName']);
    lastNameController = TextEditingController(text: widget.userData['lastName']);
    birthdateController = TextEditingController(text: widget.userData['birthdate'] ?? '');

    selectedGender = widget.userData['gender'];
    selectedRole = widget.userData['role'];
    selectedRegion = widget.userData['region'];
    selectedProvince = widget.userData['province'];
    selectedMunicipality = widget.userData['municipality'];
    selectedBarangay = widget.userData['barangay'];

    _profileImageUrl = widget.userData['profileImageUrl'];

    _updateProvinceList();
    _updateMunicipalityList();
    _updateBarangayList();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  void _updateProvinceList() {
    if (selectedRegion != null && locationData.containsKey(selectedRegion)) {
      provinceList = locationData[selectedRegion]!.keys.toList();
    } else {
      provinceList = [];
    }
  }

  void _updateMunicipalityList() {
    if (selectedProvince != null && selectedRegion != null) {
      municipalityList = locationData[selectedRegion]?[selectedProvince]?.keys.toList() ?? [];
    } else {
      municipalityList = [];
    }
  }

  void _updateBarangayList() {
    if (selectedMunicipality != null && selectedProvince != null && selectedRegion != null) {
      barangayList = locationData[selectedRegion]?[selectedProvince]?[selectedMunicipality] ?? [];
    } else {
      barangayList = [];
    }
  }

  void _selectBirthdate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(birthdateController.text) ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      birthdateController.text = pickedDate.toIso8601String().split('T')[0];
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      try {
        String uid = FirebaseAuth.instance.currentUser!.uid;
        String? imageUrl;

        if (_profileImage != null) {
          final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');
          await ref.putFile(_profileImage!);
          imageUrl = await ref.getDownloadURL();
        }

        final updatedData = {
          'firstName': firstNameController.text.trim(),
          'lastName': lastNameController.text.trim(),
          'birthdate': birthdateController.text,
          'gender': selectedGender,
          'role': selectedRole,
          'region': selectedRegion,
          'province': selectedProvince,
          'municipality': selectedMunicipality,
          'barangay': selectedBarangay,
        };

        if (imageUrl != null) {
          updatedData['profileImageUrl'] = imageUrl;
        }

        await FirebaseFirestore.instance.collection('users').doc(uid).update(updatedData);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully")),
        );

        // ✅ Return true to notify ProfilePage to refresh
        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }
  }

  InputDecoration getInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items.map((T item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(item.toString()),
        );
      }).toList(),
      onChanged: (val) => onChanged(val),
      decoration: getInputDecoration(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Edit Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text(
              "Save",
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 10),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : (_profileImageUrl != null
                              ? NetworkImage(_profileImageUrl!) as ImageProvider
                              : null),
                      backgroundColor: Colors.black,
                      child: (_profileImage == null && _profileImageUrl == null)
                          ? const Icon(Icons.person, size: 60, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(Icons.edit, size: 20, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: firstNameController,
                decoration: getInputDecoration('First Name'),
                validator: (value) => value!.isEmpty ? "Enter first name" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: lastNameController,
                decoration: getInputDecoration('Last Name'),
                validator: (value) => value!.isEmpty ? "Enter last name" : null,
              ),
              const SizedBox(height: 10),
              _buildDropdown<String>(
                label: "Role",
                value: selectedRole,
                items: ["User", "Fisherman"],
                onChanged: (val) => setState(() => selectedRole = val),
              ),
              const SizedBox(height: 10),
              _buildDropdown<String>(
                label: "Gender",
                value: selectedGender,
                items: ["Male", "Female"],
                onChanged: (val) => setState(() => selectedGender = val),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: birthdateController,
                readOnly: true,
                decoration: getInputDecoration("Birthdate").copyWith(
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: _selectBirthdate,
              ),
              const SizedBox(height: 20),
              _buildDropdown<String>(
                label: "Region",
                value: selectedRegion,
                items: locationData.keys.toList(),
                onChanged: (val) {
                  setState(() {
                    selectedRegion = val;
                    selectedProvince = null;
                    selectedMunicipality = null;
                    selectedBarangay = null;
                    _updateProvinceList();
                    _updateMunicipalityList();
                    _updateBarangayList();
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildDropdown<String>(
                label: "Province",
                value: selectedProvince,
                items: provinceList,
                onChanged: (val) {
                  setState(() {
                    selectedProvince = val;
                    selectedMunicipality = null;
                    selectedBarangay = null;
                    _updateMunicipalityList();
                    _updateBarangayList();
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildDropdown<String>(
                label: "Municipality",
                value: selectedMunicipality,
                items: municipalityList,
                onChanged: (val) {
                  setState(() {
                    selectedMunicipality = val;
                    selectedBarangay = null;
                    _updateBarangayList();
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildDropdown<String>(
                label: "Barangay",
                value: selectedBarangay,
                items: barangayList,
                onChanged: (val) => setState(() => selectedBarangay = val),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
