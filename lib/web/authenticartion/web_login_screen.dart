// lib/web/web_login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../authentication/PhoneCheckService.dart';
import '../../authentication/auth_service.dart';
import '../../authentication/user_model.dart';
import '../../localizations/auth_localizations.dart';
import '../../provider/language_provider.dart';
import '../../theme/app_theme.dart';
import '../router/web_routes.dart';
import 'dashboard/dashboardwebscreen.dart';

class WebLoginScreen extends StatefulWidget {
  const WebLoginScreen({super.key});

  @override
  State<WebLoginScreen> createState() => _WebLoginScreenState();
}

class _WebLoginScreenState extends State<WebLoginScreen> {
  String _language = 'EN';
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _otpSent = false;
  AuthResponse? _authData;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _onSendOtp() async {
    final phone = _phoneController.text.trim();
    final langProvider = context.read<LanguageProvider>();
    final lang = langProvider.currentLanguage;

    if (phone.length != 10) {
      final msg = AuthLocalizations.get(
        'phone_10_digit_error',
        languageCode: lang,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: const TextStyle(color: Colors.white)),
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
        final msg = AuthLocalizations.get(
          'phone_not_exist_error',
          languageCode: lang,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(color: Colors.white)),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }

      final AuthResponse authData =
      await OtpApiService.mobileLogin(phoneNumber: phone);

      await OtpApiService.sendOtp(phoneNumber: phone);

      if (!mounted) return;

      setState(() {
        _authData = authData;
        _otpSent = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onVerifyOtp() async {
    final otp = _otpController.text.trim();
    final phone = _phoneController.text.trim();
    final langProvider = context.read<LanguageProvider>();
    final lang = langProvider.currentLanguage;

    if (otp.length != 4) {
      final msg = AuthLocalizations.get(
        'otp_4_digit_error',
        languageCode: lang,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: const TextStyle(color: Colors.white)),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bool success = await OtpApiService.verifyOtp(
        phoneNumber: phone,
        otp: otp,
      );

      if (!mounted) return;

      if (success) {
        if (_authData != null) {
          await OtpApiService.persistSession(_authData!);
        }

        Navigator.of(context).pushReplacementNamed(WebRoutes.dashboard);
      } else {
        final msg = AuthLocalizations.get(
          'otp_invalid_error',
          languageCode: lang,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(color: Colors.white)),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onPrimaryButtonPressed() async {
    if (_otpSent) {
      await _onVerifyOtp();
    } else {
      await _onSendOtp();
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF0DF259);
    const backgroundLight = Color(0xFFF5F8F6);

    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        final size = MediaQuery.of(context).size;
        final isWide = size.width > 900;

        return Scaffold(
          backgroundColor: backgroundLight,
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header (logo + language)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.analytics_outlined,
                                color: Colors.black,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 8),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                                children: [
                                  TextSpan(text: 'Banana'),
                                  TextSpan(
                                    text: 'BI',
                                    style: TextStyle(color: primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _LanguageToggle(
                          selected: _language,
                          onChanged: (v) {
                            setState(() => _language = v);
                            final isMr = langProvider.isMarathi;
                            if (v == 'EN' && isMr) {
                              langProvider.toggleLanguage();
                            } else if (v != 'EN' && !isMr) {
                              langProvider.toggleLanguage();
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE2E8F0),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome back',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _otpSent
                                  ? 'We sent a 4‑digit code to your number.'
                                  : 'Use your phone number to access BananaBI.',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 20),

                            const Text(
                              'Phone number',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _PhoneField(controller: _phoneController),
                            const SizedBox(height: 8),

                            if (_otpSent)
                              Text(
                                'OTP sent to +91 ${_phoneController.text.trim()}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF16A34A),
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            else
                              const SizedBox.shrink(),

                            const SizedBox(height: 10),
                            const _SecurityNotice(
                              primary: primary,
                              isFourDigit: true,
                            ),
                            const SizedBox(height: 16),

                            // OTP section (slides in)
                            AnimatedSize(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeInOut,
                              child: _otpSent
                                  ? Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    '4‑digit OTP',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _OtpField(
                                    controller: _otpController,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              )
                                  : const SizedBox.shrink(),
                            ),

                            SizedBox(
                              height: 46,
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primary,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isLoading
                                    ? null
                                    : _onPrimaryButtonPressed,
                                child: _isLoading
                                    ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                                    : Text(
                                  _otpSent
                                      ? 'Verify OTP'
                                      : 'Send OTP',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),

                            if (_otpSent) ...[
                              const SizedBox(height: 4),
                              TextButton(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                  setState(() {
                                    _otpSent = false;
                                    _otpController.clear();
                                  });
                                },
                                child: const Text(
                                  'Edit phone number',
                                  style: TextStyle(
                                    fontSize: 11,
                                    decoration: TextDecoration.underline,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 12),
                            const Divider(color: Color(0xFFE2E8F0)),
                            const SizedBox(height: 8),
                            const Center(
                              child: Text(
                                'Protected by BananaBI Guard',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      '© 2024 BananaBI Technologies Inc.\nMade with high‑security data architecture.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ----------------- Sub Widgets -----------------

class _LanguageToggle extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _LanguageToggle({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF1F5F9);

    return Container(
      height: 30,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _LangChip(
            label: 'EN',
            isSelected: selected == 'EN',
            onTap: () => onChanged('EN'),
          ),
          _LangChip(
            label: 'मराठी',
            isSelected: selected == 'MR',
            onTap: () => onChanged('MR'),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? const Color(0xFF0F172A)
                : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;

  const _PhoneField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: const Text(
              '+91',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                hintText: '00000 00000',
                border: InputBorder.none,
                counterText: '',
                contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpField extends StatelessWidget {
  final TextEditingController controller;

  const _OtpField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      maxLength: 4,
      decoration: const InputDecoration(
        hintText: '____',
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        contentPadding:
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(
        letterSpacing: 12,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _SecurityNotice extends StatelessWidget {
  final Color primary;
  final bool isFourDigit;

  const _SecurityNotice({
    required this.primary,
    this.isFourDigit = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user,
            color: primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isFourDigit
                  ? "We'll send a 4‑digit code for secure access."
                  : "We'll send a code for secure access.",
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;

  const _FooterLink({required this.label});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {},
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
