import 'package:bananabi/provider/user_provider.dart';
import 'package:bananabi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../analytics.dart';
import '../../../authentication/sendOtpScreen.dart';
import '../../../farmer/farmer_form_screen.dart';
import '../../../farmer/farmer_list_screen.dart';
import '../../../farmer/farmer_select_screen.dart';
import '../../../land_measure_screen.dart';
import '../../../localizations/static_localizations.dart';
import '../../../plot/plot_form_screen.dart';
import '../../../plot/plot_list_screen.dart';
import '../../../provider/language_provider.dart';
import '../../router/web_routes.dart';


class DashboardWebScreen extends StatefulWidget {
  const DashboardWebScreen({super.key});

  @override
  State<DashboardWebScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardWebScreen> {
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
    await AnalyticsService.logScreen('DashboardWebScreen');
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

    await AnalyticsService.logEvent(
      'logout_tapped',
      params: {
        'screen': 'DashboardWebScreen',
        'current_language': langProvider.currentLanguage,
      },
    );

    await userProvider.logout();

    if (!mounted) return;

    // Go to login endpoint and clear stack so dashboard can't be popped back
    Navigator.of(context).pushNamedAndRemoveUntil(
      WebRoutes.login,
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final langProvider = Provider.of<LanguageProvider>(context);
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        centerTitle: false,
        titleSpacing: 24,
        title: Row(
          children: const [
            Icon(Icons.dashboard_rounded, color: Colors.white),
            SizedBox(width: 8),
            StaticText(
              'dashboard_title',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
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
          : Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top heading row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        StaticText(
                          'dashboard_title',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        StaticText(
                          'quick_actions',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Cards grid
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double cardWidth =
                      isWide ? (constraints.maxWidth - 32) / 3 : constraints.maxWidth;

                      return SingleChildScrollView(
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: _buildActionCard(
                                icon: Icons.person_add_alt_1_rounded,
                                iconColor: const Color(0xFF0C7C84),
                                titleKey: 'add_farmer_title',
                                subtitleKey: 'add_farmer_subtitle',
                                analyticsEventName:
                                'create_farmer_tapped',
                                onTap: () async {
                                  await AnalyticsService.logEvent(
                                    'create_farmer_tapped',
                                    params: {'source': 'dashboard_web'},
                                  );
                                  if (!mounted) return;
                                  final result = await Navigator.pushNamed(context, WebRoutes.farmerForm);
                                  if (result == true) setState(() {});
                                },
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _buildActionCard(
                                icon: Icons.add_box_rounded,
                                iconColor: const Color(0xFF0EA5E9),
                                titleKey: 'create_plot_title',
                                subtitleKey: 'create_plot_subtitle',
                                analyticsEventName:
                                'create_plot_tapped',
                                onTap: () async {
                                  await AnalyticsService.logEvent(
                                    'create_plot_tapped',
                                    params: {'source': 'dashboard_web'},
                                  );
                                  if (!mounted) return;
                                  final result = await Navigator.pushNamed(context,WebRoutes.plotForm );
                                  if (result == true) setState(() {});
                                },
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _buildActionCard(
                                icon: Icons.person_search_rounded,
                                iconColor: const Color(0xFF6366F1),
                                titleKey: 'get_farmer_title',
                                subtitleKey: 'get_farmer_subtitle',
                                analyticsEventName:
                                'get_farmer_details_tapped',
                                onTap: () async {
                                  await AnalyticsService.logEvent(
                                    'get_farmer_details_tapped',
                                    params: {'source': 'dashboard_web'},
                                  );
                                  if (!mounted) return;
                                  Navigator.pushNamed(context, WebRoutes.farmerSelect);

                                },
                              ),
                            ),



                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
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
    final langProvider =
    Provider.of<LanguageProvider>(context, listen: false);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await AnalyticsService.logEvent(
            analyticsEventName,
            params: {
              'source': 'dashboard_web',
              'current_language': langProvider.currentLanguage,
            },
          );
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.08),
                radius: 22,
                child: Icon(
                  icon,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StaticText(
                      titleKey,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StaticText(
                      subtitleKey,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
