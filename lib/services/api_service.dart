import 'dart:convert';
import 'dart:async';
import 'dart:io';// for Future.delayed
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://markstudents.com/api/customer";

  // ---------------------------
  // Signup API
  // ---------------------------
  static Future<Map<String, dynamic>> signup(
      String name, String email, String phone, String password) async {
    try {
      print("Sending signup request:");
      print("Name: $name, Email: $email, Phone: $phone, Password: $password");

      final res = await http
          .post(
        Uri.parse("$baseUrl/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "phone": phone,
          "password": password,
        }),
      )
          .timeout(const Duration(seconds: 90));

      print("Signup Status Code: ${res.statusCode}");
      print("Signup Response Body: ${res.body}");

      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : {"status": false, "message": res.body};
    } catch (e) {
      print("Signup error: $e");
      return {"status": false, "message": e.toString()};
    }
  }

  // ---------------------------
  // Verify OTP API
  // ---------------------------
  static Future<Map<String, dynamic>> verifyOtp(String email, int otp) async {
    try {
      // Optional small delay to make sure backend has saved email
      await Future.delayed(const Duration(seconds: 2));

      print("Verifying OTP:");
      print("Email: $email, OTP: $otp");

      if (email.isEmpty || otp.toString().isEmpty) {
        return {"status": false, "message": "Email and OTP are required"};
      }

      final res = await http.post(
        Uri.parse("$baseUrl/verify-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email.trim(),
          "otp": otp,
        }),
      ).timeout(const Duration(seconds: 90));

      print("Verify OTP Status Code: ${res.statusCode}");
      print("Verify OTP Response Body: ${res.body}");

      // Safely parse JSON
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        } else {
          return {"status": false, "message": res.body};
        }
      } catch (e) {
        // Backend crash (HTML 500)
        print("Error parsing JSON: $e");
        return {"status": false, "message": "Backend error or invalid OTP"};
      }
    } catch (e) {
      print("Verify OTP error: $e");
      return {"status": false, "message": e.toString()};
    }
  }
  // ---------------------------
// Login API
// ---------------------------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print("Logging in with Email: $email, Password: $password");

      final res = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email.trim(),
          "password": password,
        }),
      ).timeout(const Duration(seconds: 90));

      print("Login Status Code: ${res.statusCode}");
      print("Login Response Body: ${res.body}");

      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : {"status": false, "message": res.body};
    } catch (e) {
      print("Login error: $e");
      return {"status": false, "message": e.toString()};
    }
  }


// ---------------------------
// Get Profile API
// ---------------------------
  static Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      print("getProfile called with token: $token");

      final res = await http.get(
        Uri.parse("$baseUrl/profile"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
      ).timeout(const Duration(seconds: 90));

      print("getProfile Status Code: ${res.statusCode}");
      print("getProfile Response Body: ${res.body}");

      if (res.statusCode != 200) {
        return {"status": false, "message": "Request failed with status ${res.statusCode}"};
      }

      final decoded = jsonDecode(res.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      } else {
        return {"status": false, "message": "Invalid response format"};
      }
    } catch (e) {
      print("getProfile error: $e");
      return {"status": false, "message": e.toString()};
    }
  }


// ---------------------------
// Update Profile API
// ---------------------------


  static Future<Map<String, dynamic>> updateProfile(
      String token, {
        String? firstName,
        String? lastName,
        String? email,
        String? phone,
        String? password,
        String? dob,
        String? gender,
        String? nationality,
        String? passportNumber,
        File? profileImage, // optional image
      }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profile/update'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      // Add text fields
      if (firstName?.isNotEmpty ?? false) request.fields['first_name'] = firstName!;
      if (lastName?.isNotEmpty ?? false) request.fields['last_name'] = lastName!;
      if (email?.isNotEmpty ?? false) request.fields['email'] = email!;
      if (phone?.isNotEmpty ?? false) request.fields['phone'] = phone!;
      if (password?.isNotEmpty ?? false) request.fields['password'] = password!;
      if (dob?.isNotEmpty ?? false) request.fields['dob'] = dob!;
      if (gender?.isNotEmpty ?? false) request.fields['gender'] = gender!;
      if (nationality?.isNotEmpty ?? false) request.fields['nationality'] = nationality!;
      if (passportNumber?.isNotEmpty ?? false) request.fields['passport_number'] = passportNumber!;

      // Add image if provided
      if (profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_image', profileImage.path));
      }

      final streamedResponse = await request.send();
      final res = await http.Response.fromStream(streamedResponse);

      print("Update Profile Status Code: ${res.statusCode}");
      print("Update Profile Response Body: ${res.body}");

      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : {"success": false, "message": "Invalid response format"};
    } catch (e) {
      print("updateProfile error: $e");
      return {"success": false, "message": e.toString()};
    }
  }



}
