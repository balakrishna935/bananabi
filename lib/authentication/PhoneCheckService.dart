// lib/authentication/phone_check_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class PhoneCheckService {
  static const String _baseUrl =
      "https://josef-spiry-overply.ngrok-free.dev/api/check-phone/";

  /// Returns true if the phone exists, false if not.
  /// Throws Exception on non‑200 or parse failure.
  static Future<bool> checkPhoneExists(String phoneNumber) async {
    // Build URI like: /api/check-phone/?phone=9398979595
    final uri = Uri.parse("$_baseUrl?phone=$phoneNumber");

    final response = await http.get(
      uri,
      headers: const {
        "Content-Type": "application/json",
        "ngrok-skip-browser-warning": "true",
      },
    );

    // Debug logs
    // ignore: avoid_print
    print("CheckPhone Status: ${response.statusCode}");
    // ignore: avoid_print
    print("CheckPhone Body: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    // Expected format:
    // {
    //   "phone": "9398979595",
    //   "exists": false
    // }
    final exists = data["exists"];
    if (exists is bool) {
      return exists;
    } else {
      throw Exception("Invalid response format: 'exists' not bool");
    }
  }
}
