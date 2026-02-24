import 'dart:async';

import 'package:bananabi/authentication/user_model.dart';
import 'package:bananabi/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localizations/auth_localizations.dart';
import '../provider/language_provider.dart';
import '../provider/user_provider.dart';
import '../theme/app_theme.dart';
import 'auth_service.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String phoneNumber;
  final AuthResponse authData;

  const VerifyOtpScreen({
    super.key,
    required this.phoneNumber,
    required this.authData,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());

  Timer? _resendTimer;
  int _resendSeconds = 30;
  bool _canResend = false;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    String otp = _controllers.map((e) => e.text).join();
    if (otp.length < 4) {
      final lang = context.read<LanguageProvider>().currentLanguage;
      final msg = AuthLocalizations.get(
        'otp_incomplete_error',
        languageCode: lang,
      );
      _showSnackBar(
        msg,
        AppTheme.errorColor,
        Icons.error_outline_rounded,
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      bool verified = await OtpApiService.verifyOtp(
        phoneNumber: widget.phoneNumber,
        otp: otp,
      );

      if (verified && mounted) {
        await OtpApiService.persistSession(widget.authData);

        if (!mounted) return;

        await Provider.of<UserProvider>(context, listen: false)
            .setUserData(widget.authData);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
              (route) => false,
        );
      }
    } catch (e) {
      _showSnackBar(
        e.toString().replaceAll("Exception: ", ""),
        AppTheme.errorColor,
        Icons.warning_amber_rounded,
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  void _startResendTimer() {
    setState(() {
      _resendSeconds = 30;
      _canResend = false;
    });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        setState(() => _canResend = true);
        timer.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _resendOtp() async {
    try {
      await OtpApiService.sendOtp(phoneNumber: widget.phoneNumber);
      final lang = context.read<LanguageProvider>().currentLanguage;
      final msg = AuthLocalizations.get(
        'otp_resent_success',
        languageCode: lang,
      );
      _showSnackBar(
        msg,
        AppTheme.successColor,
        Icons.check_circle_rounded,
      );
      _startResendTimer();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceAll("Exception: ", ""),
        AppTheme.errorColor,
        Icons.warning_amber_rounded,
      );
    }
  }

  void _onKeypadTap(String value) {
    for (int i = 0; i < 4; i++) {
      if (_controllers[i].text.isEmpty) {
        setState(() => _controllers[i].text = value);
        if (i < 3) _focusNodes[i + 1].requestFocus();
        break;
      }
    }
  }

  void _onBackspace() {
    for (int i = 3; i >= 0; i--) {
      if (_controllers[i].text.isNotEmpty) {
        setState(() => _controllers[i].clear());
        _focusNodes[i].requestFocus();
        break;
      }
    }
  }

  void _showSnackBar(
      String message,
      Color color,
      IconData icon,
      ) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final langCode = langProvider.currentLanguage;

    final appTitle = AuthLocalizations.get(
      'bi_app_title',
      languageCode: langCode,
    );
    final verifyTitle = AuthLocalizations.get(
      'verify_phone_title',
      languageCode: langCode,
    );
    final otpEnterLabel = AuthLocalizations.get(
      'otp_enter_label',
      languageCode: langCode,
    );
    final otpNotReceived = AuthLocalizations.get(
      'otp_not_received',
      languageCode: langCode,
    );
    final otpResendCta = AuthLocalizations.get(
      'otp_resend_cta',
      languageCode: langCode,
    );
    final otpSecurity = AuthLocalizations.get(
      'otp_security_msg',
      languageCode: langCode,
    );
    final otpVerifyProceed = AuthLocalizations.get(
      'otp_verify_proceed',
      languageCode: langCode,
    );
    final otpSecureFooter = AuthLocalizations.get(
      'otp_secure_footer',
      languageCode: langCode,
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          appTitle,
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
          child:
          CircularProgressIndicator(color: AppTheme.primaryColor),
        )
            : Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildVerifyPhoneSection(
                        verifyTitle,
                        langCode,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildOtpInputSection(otpEnterLabel),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildResendSection(
                        otpNotReceived,
                        otpResendCta,
                        langCode,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildSecurityInfoBox(otpSecurity),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildVerifyButton(otpVerifyProceed),
                    ),
                    const SizedBox(height: 20),
                    _buildSecureFooter(otpSecureFooter),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            Container(
              color: AppTheme.cardColor,
              padding:
              const EdgeInsets.only(bottom: 8, top: 4),
              child: _buildKeypad(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifyPhoneSection(String verifyTitle, String langCode) {
    final prefix = AuthLocalizations.get(
      'verify_phone_subtitle_prefix',
      languageCode: langCode,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            verifyTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
              children: [
                TextSpan(text: '$prefix '),
                TextSpan(
                  text: widget.phoneNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpInputSection(String otpEnterLabel) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            otpEnterLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children:
            List.generate(4, (index) => _buildDigitInput(index)),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitInput(int index) {
    final bool hasValue = _controllers[index].text.isNotEmpty;
    return Container(
      width: 56,
      height: 60,
      decoration: BoxDecoration(
        color: hasValue
            ? AppTheme.accentColor.withOpacity(0.06)
            : AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasValue ? AppTheme.primaryColor : AppTheme.borderColor,
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        readOnly: true,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppTheme.textPrimary,
          letterSpacing: 1,
        ),
        decoration: InputDecoration(
          counterText: "",
          hintText: "–",
          hintStyle: TextStyle(
            color: AppTheme.textSecondary.withOpacity(0.35),
            fontWeight: FontWeight.w400,
            fontSize: 22,
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildResendSection(
      String otpNotReceived,
      String otpResendCta,
      String langCode,
      ) {
    final template = AuthLocalizations.get(
      'otp_resend_in',
      languageCode: langCode,
    );
    final countdownText = template.replaceFirst(
      '{seconds}',
      _resendSeconds.toString(),
    );

    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.schedule_rounded,
              size: 16, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          Text(
            otpNotReceived,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _canResend ? _resendOtp : null,
            child: _canResend
                ? Text(
              otpResendCta,
              style: const TextStyle(
                color: AppTheme.accentColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            )
                : Text(
              countdownText,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityInfoBox(String otpSecurity) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppTheme.successColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.verified_user_rounded,
                color: AppTheme.successColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              otpSecurity,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyButton(String otpVerifyProceed) {
    return GestureDetector(
      onTap: _isVerifying ? null : _verifyOtp,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 54,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _isVerifying
              ? AppTheme.primaryColor.withOpacity(0.7)
              : AppTheme.primaryColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: _isVerifying
              ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Text(
                otpVerifyProceed,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0'];
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 2.2,
        ),
        itemCount: 12,
        itemBuilder: (context, index) {
          if (index == 11) {
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _onBackspace,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.backspace_outlined,
                      color: AppTheme.errorColor, size: 20),
                ),
              ),
            );
          }
          String val = keys[index];
          if (val.isEmpty) return const SizedBox.shrink();
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _onKeypadTap(val),
            child: Center(
              child: Text(
                val,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSecureFooter(String otpSecureFooter) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.textSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(Icons.lock_rounded,
              size: 10, color: AppTheme.textSecondary),
        ),
        const SizedBox(width: 6),
        Text(
          otpSecureFooter,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
