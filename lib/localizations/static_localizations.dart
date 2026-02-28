// lib/widgets/static_text.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/language_provider.dart';

class StaticText extends StatelessWidget {
  final String keyName;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const StaticText(
      this.keyName, {
        super.key,
        this.style,
        this.textAlign,
        this.maxLines,
        this.overflow,
      });

  // Add keys here as you migrate screens
  static const Map<String, Map<String, String>> _t = {
    'en-IN': {
      // Dashboard
      'dashboard_title': 'Home screen',
      'quick_actions': 'Quick Actions',
      'add_farmer_title': 'Add Farmer',
      'add_farmer_subtitle': 'Add a new farmer record',
      'create_plot_title': 'Create Plot',
      'create_plot_subtitle': 'Manual plot entry form',
      'get_farmer_title': 'Get Farmer Details',
      'get_farmer_subtitle': 'Search, view, edit farmer & add plots',

      // Common / buttons
      'update_farmer': 'Update Farmer',
      'create_farmer': 'Create Farmer',
      'update_plot': 'Update Plot',
      'create_plot': 'Create Plot',

      // Plot form
      'plot_info': 'Plot Info',
      'location_section': 'Location',
      'area_plantation_section': 'Area & Plantation',
      'enter_acres_manually': 'Enter acres manually',
      'measure_from_map': 'Measure from map',
      'gps_coordinates_from_map': 'GPS Coordinates (from map)',
      'view_or_remeasure_on_map': 'View or re‑measure on map',
      'tap_to_open_map': 'Tap to open map and record GPS boundary',
      'select_farmer': 'Select Farmer',
      'search_farmer_hint': 'Search by phone or name (min 5 letters)',

      // Farmer form
      'basic_info': 'Basic Info',
      'location': 'Location',
      'plantation_details': 'Plantation Details',
      'farmer_name_label': 'Farmer Name',
      'cluster_name_label': 'Cluster Name',
      'contact_no_label': 'Contact No',
      'acreage_label': 'Acreage',
      'total_plantation_label': 'Total Plantation Count',
      'plantation_date_label': 'Plantation Date',
      'harvesting_date_label': 'Tentative Harvesting Date',
      'remark_label': 'Remark',
      'state_label': 'State',
      'district_label': 'District',
      'taluka_label': 'Taluka',
      'village_label': 'Village',

      // ========== AUTH / OTP (EN) ==========
      'bi_app_title': 'Bharat Intelligence',
      'phone_mobile_number_label': 'Mobile Number',
      'phone_hint': 'Enter phone number',
      'phone_10_digit_error': 'Please enter a valid 10-digit phone number',
      'phone_not_exist_error': 'This number does not exist in our system.',
      'otp_info_box':
      'A 4-digit OTP will be sent to this number for verification.',
      'send_otp_button': 'Send OTP',

      'verify_phone_title': 'Verify Phone',
      'verify_phone_subtitle_prefix':
      'Please enter the 4-digit code sent to',
      'otp_enter_label': 'Enter OTP',
      'otp_incomplete_error': 'Please enter the complete OTP',
      'otp_resent_success': 'OTP resent successfully',
      'otp_not_received': "Didn't receive the code?",
      'otp_resend_cta': 'Resend OTP',
      'otp_resend_in': 'Resend in {seconds}s',

      'otp_security_msg':
      'Your verification is secure and encrypted. Do not share your OTP with anyone.',
      'otp_verify_proceed': 'Verify & Proceed',
      'otp_secure_footer': 'Secure & Encrypted Connection',

      // ========== Land Measure (EN) ==========
      'measure_land_title': 'Measure Land',
      'view_plot_boundary_title': 'View Plot Boundary',
      'measurement_title': 'Measurement',
      'location_off_title': 'Location Services Disabled',
      'location_off_message':
      'This feature requires location services to work. Please turn on your device location to continue.',
      'turn_on_location_button': 'Turn On Location',
      'area_label_plain': 'Area',
      'perimeter_label_plain': 'Perimeter',
      'map_view_title': 'Map View',
      'undo_label': 'Undo',
      'clear_label': 'Clear',
      'next_plot_form_label': 'Next (Plot Form)',
    },

    'mr-IN': {
      // Dashboard
      'dashboard_title': 'होम स्क्रीन',
      'quick_actions': 'जलद क्रिया',
      'add_farmer_title': 'शेतकरी जोडा',
      'add_farmer_subtitle': 'नवीन शेतकऱ्याची नोंद जोडा',
      'create_plot_title': 'प्लॉट तयार करा',
      'create_plot_subtitle': 'हाताने प्लॉट माहिती भरा',
      'get_farmer_title': 'शेतकऱ्याची माहिती',
      'get_farmer_subtitle': 'शोधा, पहा, संपादित करा आणि प्लॉट जोडा',
      'area_label': 'एकूण क्षेत्रफळ (एकरमध्ये)',

      // Common / buttons
      'update_farmer': 'शेतकरी अपडेट करा',
      'create_farmer': 'शेतकरी तयार करा',
      'update_plot': 'प्लॉट अपडेट करा',
      'create_plot': 'प्लॉट तयार करा',
      'acres':'एकर',

      // Plot form
      'plot_info': 'प्लॉट माहिती',
      'location_section': 'स्थान',
      'area_plantation_section': 'क्षेत्रफळ व लागवड',
      'enter_acres_manually': 'एकर हाताने भरा',
      'measure_from_map': 'नकाशातून मोजा',
      'gps_coordinates_from_map': 'जीपीएस कोऑर्डिनेट्स (नकाशातून)',
      'view_or_remeasure_on_map': 'नकाशावर पाहा किंवा पुन्हा मोजा',
      'tap_to_open_map': 'नकाशा उघडण्यासाठी आणि योग्य सीमा घेण्यासाठी टॅप करा',
      'select_farmer': 'शेतकरी निवडा',
      'search_farmer_hint': 'फोन/नावाने शोधा (किमान ५ अक्षरे)',

      // Farmer form
      'basic_info': 'माहिती',
      'location': 'स्थान',
      'plantation_details': 'लागवड तपशील',
      'farmer_name_label': 'शेतकऱ्याचे नाव',
      'cluster_name_label': 'क्लस्टर नाव',
      'contact_no_label': 'मोबाईल क्रमांक',
      'acreage_label': 'एकूण क्षेत्रफळ',
      'total_plantation_label': 'एकूण लागवड संख्या',
      'plantation_date_label': 'लागवड तारीख',
      'harvesting_date_label': 'अंदाजित कापणी तारीख',
      'remark_label': 'नोट',
      'state_label': 'राज्य',
      'district_label': 'जिल्हा',
      'taluka_label': 'तालुका',
      'village_label': 'गाव',

      // ========== AUTH / OTP (MR) ==========
      'bi_app_title': 'भारत इंटेलिजन्स',
      'phone_mobile_number_label': 'मोबाईल क्रमांक',
      'phone_hint': 'मोबाईल क्रमांक टाका',
      'phone_10_digit_error': 'कृपया वैध १० अंकी मोबाईल क्रमांक टाका',
      'phone_not_exist_error':
      'हा मोबाईल क्रमांक आमच्या प्रणालीमध्ये उपलब्ध नाही.',
      'otp_info_box':
      'पडताळणीसाठी या क्रमांकावर ४ अंकी ओटीपी पाठवला जाईल.',
      'send_otp_button': 'ओटीपी पाठवा',

      'verify_phone_title': 'फोन पडताळणी',
      'verify_phone_subtitle_prefix':
      'कृपया पाठवलेला ४ अंकी ओटीपी टाका',
      'otp_enter_label': 'ओटीपी टाका',
      'otp_incomplete_error': 'कृपया पूर्ण ४ अंकी ओटीपी टाका',
      'otp_resent_success': 'ओटीपी पुन्हा पाठवला आहे',
      'otp_not_received': 'कोड मिळाला नाही का?',
      'otp_resend_cta': 'ओटीपी पुन्हा पाठवा',
      'otp_resend_in': '{seconds} सेकंदात पुन्हा पाठवा',

      'otp_security_msg':
      'आपली पडताळणी सुरक्षित व एन्क्रिप्टेड आहे. आपला ओटीपी कुणाशीही शेअर करू नका.',
      'otp_verify_proceed': 'पडताळा आणि पुढे जा',
      'otp_secure_footer': 'सुरक्षित आणि एन्क्रिप्टेड कनेक्शन',

      // ========== Land Measure (MR) ==========
      'measure_land_title': 'शेती मोजा',
      'view_plot_boundary_title': 'प्लॉटची सीमा पाहा',
      'measurement_title': 'मोजमाप',
      'location_off_title': 'लोकेशन सेवा बंद आहेत',
      'location_off_message':
      'ही सुविधा वापरण्यासाठी लोकेशन सेवा सुरू असणे आवश्यक आहे. कृपया पुढे जाण्यासाठी आपल्या डिव्हाइसचे लोकेशन चालू करा.',
      'turn_on_location_button': 'लोकेशन सुरू करा',
      'area_label_plain': 'क्षेत्रफळ',
      'perimeter_label_plain': 'परिघ',
      'map_view_title': 'नकाशा दृश्य',
      'undo_label': 'पूर्ववत करा',
      'clear_label': 'साफ करा',
      'next_plot_form_label': 'पुढे (प्लॉट फॉर्म)',
    },
  };

  static String get(
      String key, {
        required String languageCode,
      }) {
    final map = _t[languageCode] ?? _t['en-IN']!;
    return map[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final code = lang.currentLanguage; // 'en-IN' or 'mr-IN'
    final map = _t[code] ?? _t['en-IN']!;
    final value = map[keyName] ?? keyName;

    return Text(
      value,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
