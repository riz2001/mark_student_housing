import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:screen/screens/loginscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
 // Make sure this file exists

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nationalityController = TextEditingController();
  final TextEditingController passportController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final List<String> genderOptions = ["male", "female", "other"];
  String selectedGender = "male"; // default value
  DateTime? selectedDate;
  bool isLoading = false;
  String? profileImageUrl;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    if (token.isEmpty) return;

    final profileData = await ApiService.getProfile(token);
    if (profileData["success"] == true) {
      final data = profileData["data"] ?? {};
      setState(() {
        firstNameController.text = data["first_name"] ?? "";
        lastNameController.text = data["last_name"] ?? "";
        phoneController.text = data["phone"] ?? "";
        emailController.text = data["email"] ?? "";
        passwordController.text = data["password"] ?? "";
        nationalityController.text = data["nationality"] ?? "";
        passportController.text = data["passport_number"] ?? "";
        selectedGender = (data["gender"] ?? "male").toLowerCase();
        if (data["dob"] != null) {
          selectedDate = DateTime.tryParse(data["dob"]);
        }
        profileImageUrl = data["profile_image"];
      });
    }
  }

  Future<void> _updateProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    setState(() => isLoading = true);

    try {
      final response = await ApiService.updateProfile(
        token,
        firstName: firstNameController.text.trim().isEmpty ? null : firstNameController.text.trim(),
        lastName: lastNameController.text.trim().isEmpty ? null : lastNameController.text.trim(),
        email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
        phone: phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
        password: passwordController.text.trim().isEmpty ? null : passwordController.text.trim(),
        dob: selectedDate != null ? selectedDate!.toIso8601String().split('T')[0] : null,
        gender: selectedGender.toLowerCase(),
        nationality: nationalityController.text.trim().isEmpty ? null : nationalityController.text.trim(),
        passportNumber: passportController.text.trim().isEmpty ? null : passportController.text.trim(),
        profileImage: _profileImage,
      );

      if (response["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!")),
        );
        passwordController.clear();
      } else {
        final errorMessages = response["errors"] != null
            ? (response["errors"] as Map<String, dynamic>)
            .values
            .map((v) => (v as List).join(", "))
            .join("\n")
            : response["message"];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessages ?? "Update failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget _inputField(String hint, TextEditingController controller,
      {bool readOnly = false, VoidCallback? onTap}) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF00C853),
                  Color(0xFF00E5FF),
                  Color(0xFF2979FF),
                  Color(0xFF8E24AA)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove("token");
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 50),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child:CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : (profileImageUrl != null ? NetworkImage(profileImageUrl!) : null) as ImageProvider?,
                      child: _profileImage == null && profileImageUrl == null
                          ? const Icon(Icons.person, size: 60, color: Colors.grey)
                          : null,
                    ),

                  ),
                  const SizedBox(height: 20),
                  _inputField("First Name", firstNameController),
                  const SizedBox(height: 15),
                  _inputField("Last Name", lastNameController),
                  const SizedBox(height: 15),
                  _inputField("Phone", phoneController),
                  const SizedBox(height: 15),
                  _inputField("Email", emailController),
                  const SizedBox(height: 15),
                  _inputField("Password", passwordController),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: DropdownButton<String>(
                      value: selectedGender,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: genderOptions
                          .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(g[0].toUpperCase() + g.substring(1)),
                      ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => selectedGender = value!),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _inputField(
                    selectedDate == null
                        ? "Select Date of Birth"
                        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                    TextEditingController(),
                    readOnly: true,
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 15),
                  _inputField("Nationality", nationalityController),
                  const SizedBox(height: 15),
                  _inputField("Passport Number", passportController),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: isLoading ? null : _updateProfile,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.deepPurple)
                        : const Text(
                      "Update Profile",
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // New Login / Logout button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.remove("token");
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                      );
                    },
                    child: const Text(
                      "Go to Login",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
