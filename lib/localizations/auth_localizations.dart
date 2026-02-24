// lib/localizations/auth_localizations.dart
class AuthLocalizations {
  AuthLocalizations._();

  static const Map<String, Map<String, String>> t = {
    'en-IN': {
      // Common
      'bi_app_title': 'Bharat Intelligence',

      // Send OTP screen
      'phone_mobile_number_label': 'Mobile Number',
      'phone_10_digit_error': 'Please enter a valid 10-digit phone number',
      'phone_not_exist_error': 'This number does not exist in our system.',
      'otp_info_box':
      'A 4-digit OTP will be sent to this number for verification.',
      'send_otp_button': 'Send OTP',

      // Verify OTP screen
      'verify_phone_title': 'Verify Phone',
      'verify_phone_subtitle_prefix':
      'Please enter the 4-digit code sent to',
      'otp_enter_label': 'Enter OTP',
      'otp_not_received': "Didn't receive the code?",
      'otp_resend_cta': 'Resend OTP',
      'otp_resend_in': 'Resend in {seconds}s',
      'otp_security_msg':
      'Your verification is secure and encrypted. Do not share your OTP with anyone.',
      'otp_verify_proceed': 'Verify & Proceed',
      'otp_secure_footer': 'Secure & Encrypted Connection',
      'otp_incomplete_error': 'Please enter the complete OTP',
      'otp_resent_success': 'OTP resent successfully',
    },
    'mr-IN': {
      // Common
      'bi_app_title': 'भारत इंटेलिजन्स',

      // Send OTP screen
      'phone_mobile_number_label': 'मोबाईल क्रमांक',
      'phone_10_digit_error': 'कृपया वैध १० अंकी मोबाईल क्रमांक टाका',
      'phone_not_exist_error':
      'हा मोबाईल क्रमांक आमच्या प्रणालीमध्ये उपलब्ध नाही.',
      'otp_info_box':
      'पडताळणीसाठी या क्रमांकावर ४ अंकी ओटीपी पाठवला जाईल.',
      'send_otp_button': 'ओटीपी पाठवा',

      // Verify OTP screen
      'verify_phone_title': 'फोन पडताळणी',
      'verify_phone_subtitle_prefix':
      'कृपया पाठवलेला ४ अंकी ओटीपी टाका',
      'otp_enter_label': 'ओटीपी टाका',
      'otp_not_received': 'कोड मिळाला नाही का?',
      'otp_resend_cta': 'ओटीपी पुन्हा पाठवा',
      'otp_resend_in': '{seconds} सेकंदात पुन्हा पाठवा',
      'otp_security_msg':
      'आपली पडताळणी सुरक्षित व एन्क्रिप्टेड आहे. आपला ओटीपी कुणाशीही शेअर करू नका.',
      'otp_verify_proceed': 'पडताळा आणि पुढे जा',
      'otp_secure_footer': 'सुरक्षित आणि एन्क्रिप्टेड कनेक्शन',
      'otp_incomplete_error': 'कृपया पूर्ण ४ अंकी ओटीपी टाका',
      'otp_resent_success': 'ओटीपी पुन्हा पाठवला आहे',
    },
  };

  static String get(String key, {required String languageCode}) {
    final map = t[languageCode] ?? t['en-IN']!;
    return map[key] ?? key;
  }
}
