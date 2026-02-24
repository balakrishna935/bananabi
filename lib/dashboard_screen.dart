import 'package:bananabi/provider/user_provider.dart';
import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'analytics.dart';
import 'authentication/sendOtpScreen.dart'; // assuming this is PhoneEntryScreen equivalent
import 'land_measure_screen.dart';
import 'farmer/farmer_form_screen.dart';
import 'farmer/farmer_select_screen.dart';
import 'farmer/farmer_list_screen.dart';
import 'localizations/static_localizations.dart';
import 'plot/plot_list_screen.dart';
import 'plot/plot_form_screen.dart';
import 'provider/language_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _initAnalytics();
  }

  Future<void> _initAnalytics() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.isAuthenticated && userProvider.user != null) {
      await AnalyticsService.identifyUser(
        userId: userProvider.user!.id.toString(),
      );
    }
    await AnalyticsService.logScreen('DashboardScreen');
  }

  Future<void> _confirmAndLogout() async {
    final langProvider =
    Provider.of<LanguageProvider>(context, listen: false);
    final userProvider =
    Provider.of<UserProvider>(context, listen: false);

    final isMarathi = langProvider.isMarathi;

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            isMarathi ? 'लॉगआऊट?' : 'Logout?',
          ),
          content: Text(
            isMarathi
                ? 'आपण खात्रीने लॉगआऊट करू इच्छिता?'
                : 'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(false);
              },
              child: Text(
                isMarathi ? 'नाही' : 'No',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(true);
              },
              child: Text(
                isMarathi ? 'होय' : 'Yes',
                style: const TextStyle(color: AppTheme.errorColor),
              ),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    // Analytics event for logout
    await AnalyticsService.logEvent(
      'logout_tapped',
      params: {
        'screen': 'DashboardScreen',
        'current_language': langProvider.currentLanguage,
      },
    );

    // Clear user, token, prefs, analytics
    await userProvider.logout();

    if (!mounted) return;

    // Navigate to PhoneEntry / SendOtp screen and clear back stack
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const PhoneEntryScreen(), // or SendOtpScreen if that is your phone entry
      ),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        centerTitle: true,
        title: const StaticText(
          'dashboard_title',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: langProvider.isMarathi
                ? 'Switch to English'
                : 'Switch to Marathi',
            onPressed: langProvider.isTranslating
                ? null
                : () async {
              await AnalyticsService.logEvent(
                'dashboard_language_toggle',
                params: {
                  'from_language':
                  langProvider.isMarathi ? 'mr-IN' : 'en-IN',
                  'to_language':
                  langProvider.isMarathi ? 'en-IN' : 'mr-IN',
                  'screen': 'DashboardScreen',
                },
              );
              await langProvider.toggleLanguage();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: () async {
              await _confirmAndLogout();
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF4F5F9),
      body: langProvider.isTranslating
          ? const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StaticText(
            'quick_actions',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _buildActionCard(
            icon: Icons.person_add_alt_1_rounded,
            iconColor: const Color(0xFF0C7C84),
            titleKey: 'add_farmer_title',
            subtitleKey: 'add_farmer_subtitle',
            analyticsEventName: 'create_farmer_tapped',
            onTap: () async {
              await AnalyticsService.logEvent(
                'create_farmer_tapped',
                params: {'source': 'dashboard'},
              );
              if (!mounted) return;
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FarmerFormScreen(),
                ),
              );
              if (result == true) setState(() {});
            },
          ),
          _buildActionCard(
            icon: Icons.add_box_rounded,
            iconColor: const Color(0xFF0EA5E9),
            titleKey: 'create_plot_title',
            subtitleKey: 'create_plot_subtitle',
            analyticsEventName: 'create_plot_tapped',
            onTap: () async {
              await AnalyticsService.logEvent(
                'create_plot_tapped',
                params: {'source': 'dashboard'},
              );
              if (!mounted) return;
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PlotFormScreen(),
                ),
              );
              if (result == true) setState(() {});
            },
          ),
          _buildActionCard(
            icon: Icons.person_search_rounded,
            iconColor: const Color(0xFF6366F1),
            titleKey: 'get_farmer_title',
            subtitleKey: 'get_farmer_subtitle',
            analyticsEventName: 'get_farmer_details_tapped',
            onTap: () async {
              await AnalyticsService.logEvent(
                'get_farmer_details_tapped',
                params: {'source': 'dashboard'},
              );
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FarmerSelectScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required Color iconColor,
    required String titleKey,
    required String subtitleKey,
    required String analyticsEventName,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final langProvider = Provider.of<LanguageProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.08),
          child: Icon(
            icon,
            color: iconColor,
          ),
        ),
        title: StaticText(
          titleKey,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: StaticText(
          subtitleKey,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: colorScheme.primary,
        ),
        onTap: () async {
          await AnalyticsService.logEvent(
            analyticsEventName,
            params: {
              'source': 'dashboard',
              'current_language': langProvider.currentLanguage,
            },
          );
          onTap();
        },
      ),
    );
  }
}
