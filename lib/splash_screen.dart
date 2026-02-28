import 'package:bananabi/dashboard_screen.dart';
import 'package:bananabi/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'authentication/sendOtpScreen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      _handleLocationPermission();
    });
  }

  Future<void> _handleLocationPermission() async {
    if (!mounted) return;

    if (kIsWeb) {
      await _navigateNext();
      return;
    }

    PermissionStatus status = await Permission.locationWhenInUse.status;

    if (status.isGranted) {
      _navigateNext();
      return;
    }

    // Request permission
    status = await Permission.locationWhenInUse.request();

    if (!mounted) return;

    if (status.isGranted) {
      _navigateNext();
    } else if (status.isPermanentlyDenied) {
      // User permanently denied — show dialog to open settings
      _showSettingsDialog();
    } else {
      // Denied but not permanently — show a retry dialog
      _showRetryDialog();
    }
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'This app requires location access to continue. '
              'Please grant location permission.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _handleLocationPermission(); // retry
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Location permission is permanently denied. '
              'Please enable it from app settings to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await openAppSettings();
              // After returning from settings, re-check permission
              if (!mounted) return;
              _handleLocationPermission();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    // Load saved user BEFORE navigating
    await Provider.of<UserProvider>(context, listen: false).loadSavedUser();

    if (!mounted) return;
    final isLoggedIn =
        Provider.of<UserProvider>(context, listen: false).isAuthenticated;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
        isLoggedIn ? const DashboardScreen() : const PhoneEntryScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeIn,
          child: Image.asset(
            'assets/images/company.jpeg',
            width: 200,
            height: 200,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
