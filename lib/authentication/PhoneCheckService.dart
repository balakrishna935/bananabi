// lib/authentication/phone_check_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class PhoneCheckService {
  static const String _baseUrl =
      //"https://josef-spiry-overply.ngrok-free.dev/api/check-phone/";
      "https://josef-spiry-overply.ngrok-free.dev/api/check-phone/";

  /// Returns true if the phone exists, false if not.
  /// Throws Exception on non‑200 or parse failure.
  static Future<bool> checkPhoneExists(String phoneNumber) async {
    final uri = Uri.parse("$_baseUrl?phone=$phoneNumber");

    final response = await http.get(
      uri,
      headers: const {
        "Content-Type": "application/json",
        "ngrok-skip-browser-warning": "69420",
      },
    );

    print("CheckPhone Status: ${response.statusCode}");
    print("CheckPhone Body: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    // Expected format now:
    // {
    //   "phone": "9480262783",
    //   "is_farmer": true
    // }

    // If API returns this object, we treat it as "phone exists".
    final phone = data["is_farmer"];
    if (phone) {
      return true;
    }

    // If you later want to handle "not found", have the API return 404 or a different body.
    return false;
  }

}
