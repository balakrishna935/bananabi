import 'package:flutter/material.dart';

import '../../farmer/farmer_select_screen.dart';
import '../authenticartion/dashboard/dashboardwebscreen.dart';
import '../authenticartion/web_login_screen.dart';

import '../farmer_web/farmer_web_form_screen.dart';
import '../plot_web/plot_web_form_screen.dart';
import '../plot_web/plot_web_detail_screen.dart'; // <-- new import

class WebRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String farmerForm = '/farmer-form';
  static const String plotForm = '/plot-form';
  static const String plotDetail = '/plot-detail';

  // ADD THIS:
  static const String farmerSelect = '/farmer-select';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WebLoginScreen(),
        );
      case dashboard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DashboardWebScreen(),
        );
      case farmerForm:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FarmerWebFormScreen(),
        );
      case plotForm:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PlotWebFormScreen(),
        );
      case plotDetail:
        final args = settings.arguments as int;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PlotWebDetailScreen(plotId: args),
        );

    // ADD THIS:
      case farmerSelect:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FarmerSelectScreen(), // your select screen
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WebLoginScreen(),
        );
    }
  }
}
