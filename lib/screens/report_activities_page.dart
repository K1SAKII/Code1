import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'recent_reports_page.dart';
import 'dart:convert';

class ReportActivitiesPage extends StatefulWidget {
  const ReportActivitiesPage({super.key});

  @override
  State<ReportActivitiesPage> createState() => _ReportActivitiesPageState();
}

class _ReportActivitiesPageState extends State<ReportActivitiesPage> {
  final TextEditingController locationController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  bool isAnonymous = true;
  bool isLoadingLocation = false;
  File? _imageFile;
  String userFullName = "Your Name";

  final List<String> activityTitles = [
    "Illegal Fishing",
    "Unauthorized Marine Construction",
    "Oil Spillage",
    "Illegal Dumping",
    "Dynamite Fishing",
    "Coral Destruction",
    "Marine Wildlife Poaching",
  ];
  final List<String> priorityLevels = ["Low", "Medium", "High"];

  String? selectedTitle;
  String? selectedPriority;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchUserFullName();
    Future.delayed(const Duration(milliseconds: 300), fetchLocation);
  }

  void fetchUserFullName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.displayName != null) {
      userFullName = user.displayName!;
    }
  }

  Future<void> fetchLocation() async {
    setState(() => isLoadingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        locationController.text = "Location services are OFF";
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          locationController.text = "Permission denied.";
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        locationController.text = "Permission permanently denied.";
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        locationController.text = '${p.street}, ${p.locality}, ${p.administrativeArea}, ${p.country}';
      } else {
        locationController.text = "No address found.";
      }
    } catch (e) {
      locationController.text = "Location fetch error.";
      log("Location Error: $e");
    } finally {
      setState(() => isLoadingLocation = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      log("Image pick error: $e");
    }
  }
  String getBaseUrl() {
  if (Platform.isAndroid) {
    // Emulator uses 10.0.2.2 to access host machine's localhost
    return "http://10.0.2.2:8000";
  } else {
    // Replace with your local IP address for real device testing (e.g., 192.168.1.100)
    return "http://192.168.18.77:8000";
  }
}

  Future<void> _submitReport() async {
  if (!mounted) return;

  if (selectedTitle == null ||
      selectedPriority == null ||
      locationController.text.isEmpty ||
      dateController.text.isEmpty ||
      descriptionController.text.trim().isEmpty ||
      isLoadingLocation) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please complete all fields.")),
    );
    return;
  }

  try {
    final uri = Uri.parse("${getBaseUrl()}/api/reports");
    final request = http.MultipartRequest('POST', uri);
    request.headers['Accept'] = 'application/json';

    request.fields['reporter'] = isAnonymous ? "Anonymous" : userFullName;
    request.fields['title'] = selectedTitle!;
    request.fields['priority'] = selectedPriority!;
    request.fields['location'] = locationController.text.trim();
    request.fields['date'] = dateController.text.trim();
    request.fields['description'] = descriptionController.text.trim();
    request.fields['is_anonymous'] = isAnonymous ? "1" : "0";
    request.fields['user_uid'] = FirebaseAuth.instance.currentUser!.uid;
    request.fields['photo_urls'] = jsonEncode([]);

    if (_imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        _imageFile!.path,
        filename: path.basename(_imageFile!.path),
      ));
    }

    final response = await request.send();
    if (!mounted) return;

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report submitted successfully!")),
      );

      setState(() {
        selectedTitle = null;
        selectedPriority = null;
        descriptionController.clear();
        dateController.clear();
        _imageFile = null;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RecentReportsPage()),
      );
    } else {
      final resBody = await response.stream.bytesToString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to submit: $resBody")),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              const Center(
                child: Text(
                  "Reporting Illegal Activities",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Switch(
                    value: isAnonymous,
                    onChanged: (val) => setState(() => isAnonymous = val),
                  ),
                  Expanded(
                    child: Text(
                      isAnonymous
                          ? "Anonymous / Concerned Citizen"
                          : "Reported by: $userFullName",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildTitleDropdown(),
              const SizedBox(height: 10),
              _buildPriorityDropdown(),
              const SizedBox(height: 10),
              _buildLocationField(),
              const SizedBox(height: 10),
              _buildImagePicker(),
              const SizedBox(height: 10),
              _buildDateField(),
              const SizedBox(height: 10),
              _buildDescriptionField(),
              const SizedBox(height: 20),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedTitle,
      hint: const Text("Select type of illegal activity"),
      items: activityTitles
          .map((activity) => DropdownMenuItem(
                value: activity,
                child: Text(activity),
              ))
          .toList(),
      onChanged: (value) => setState(() => selectedTitle = value),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildPriorityDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedPriority,
      hint: const Text("Select priority level"),
      items: priorityLevels
          .map((level) => DropdownMenuItem(
                value: level,
                child: Text(level),
              ))
          .toList(),
      onChanged: (value) => setState(() => selectedPriority = value),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildLocationField() {
    return TextField(
      controller: locationController,
      readOnly: true,
      decoration: InputDecoration(
        hintText: isLoadingLocation ? "Fetching location..." : "Current location",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        suffixIcon: isLoadingLocation
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(icon: const Icon(Icons.refresh), onPressed: fetchLocation),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.photo_camera_outlined),
              const SizedBox(width: 10),
              Text(
                _imageFile == null ? "Upload a Photo (optional)" : "Change Photo",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return TextField(
      controller: dateController,
      readOnly: true,
      decoration: InputDecoration(
        hintText: "Select date",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          dateController.text = "${picked.year}-${picked.month}-${picked.day}";
        }
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      controller: descriptionController,
      maxLines: 4,
      decoration: InputDecoration(
        hintText: "Describe what you witnessed...",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Center(
      child: ElevatedButton(
        onPressed: _submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo.shade900,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          minimumSize: const Size.fromHeight(50),
        ),
        child: const Text("Submit Report"),
      ),
    );
  }
}
