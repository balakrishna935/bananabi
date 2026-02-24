import 'package:bananabi/authentication/user_model.dart';
import 'package:bananabi/authentication/verify_otp_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localizations/auth_localizations.dart';
import '../provider/language_provider.dart';
import '../theme/app_theme.dart';

import 'PhoneCheckService.dart';
import 'auth_service.dart';

class PhoneEntryScreen extends StatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  late final TextEditingController _phoneController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();

    if (phone.length != 10) {
      final lang = context.read<LanguageProvider>().currentLanguage;
      final msg = AuthLocalizations.get(
        'phone_10_digit_error',
        languageCode: lang,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bool phoneExists =
      await PhoneCheckService.checkPhoneExists(phone);

      if (!phoneExists) {
        if (!mounted) return;
        final lang = context.read<LanguageProvider>().currentLanguage;
        final msg = AuthLocalizations.get(
          'phone_not_exist_error',
          languageCode: lang,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msg,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      final AuthResponse authData =
      await OtpApiService.mobileLogin(phoneNumber: phone);

      await OtpApiService.sendOtp(phoneNumber: phone);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(
            phoneNumber: phone,
            authData: authData,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll("Exception: ", ""),
          ),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final langCode = langProvider.currentLanguage;
    final title = AuthLocalizations.get(
      'bi_app_title',
      languageCode: langCode,
    );
    final phoneLabel = AuthLocalizations.get(
      'phone_mobile_number_label',
      languageCode: langCode,
    );
    final otpInfo = AuthLocalizations.get(
      'otp_info_box',
      languageCode: langCode,
    );
    final sendOtpLabel = AuthLocalizations.get(
      'send_otp_button',
      languageCode: langCode,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white, size: 22),
            tooltip: langProvider.isMarathi
                ? 'Switch to English'
                : 'Switch to Marathi',
            onPressed: langProvider.isTranslating
                ? null
                : () => langProvider.toggleLanguage(),
          ),
        ],
      ),
      body: SafeArea(
        child: langProvider.isTranslating
            ? const Center(
          child: CircularProgressIndicator(
            color: AppTheme.primaryColor,
          ),
        )
            : LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildPhoneInputSection(phoneLabel),
                    const SizedBox(height: 12),
                    _buildSecurityInfoBox(otpInfo),
                    const SizedBox(height: 32),
                    _buildSubmitButton(sendOtpLabel),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhoneInputSection(String phoneLabel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            phoneLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: const Text(
                  '+91',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPhoneTextField(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneTextField() {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        final langCode = langProvider.currentLanguage;
        final isMarathi = langCode == 'mr-IN';
        final hint =
        isMarathi ? 'मोबाईल क्रमांक टाका' : 'Enter phone number';

        return TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            letterSpacing: 1.2,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppTheme.textSecondary.withOpacity(0.4),
              fontWeight: FontWeight.w400,
            ),
            counterText: "",
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                  color: AppTheme.primaryColor, width: 1.5),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityInfoBox(String otpInfo) {
    return Row(
      children: [
        const Icon(Icons.lock_outline_rounded,
            color: AppTheme.successColor, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            otpInfo,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(String sendOtpLabel) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _sendOtp,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          disabledBackgroundColor:
          AppTheme.primaryColor.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : Text(
          sendOtpLabel,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
