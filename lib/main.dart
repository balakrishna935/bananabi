import 'package:bananabi/splash_screen.dart';
import 'package:bananabi/web/authenticartion/web_login_screen.dart';
import 'package:bananabi/web/router/web_routes.dart';
 // <-- add this
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'location_service/location_provider.dart';
import 'location_service/location_service.dart';
import 'provider/user_provider.dart';
import 'provider/language_provider.dart';
import 'theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
  FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        Provider<LocationService>(
          create: (_) => LocationService(),
        ),
        ChangeNotifierProvider<LocationProvider>(
          create: (ctx) => LocationProvider(
            ctx.read<LocationService>(),
          ),
        ),
      ],
      child: kIsWeb
          ? MaterialApp(
        title: 'Farm Management',
        navigatorObservers: [observer],
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: WebRoutes.login,          // <-- use endpoints
        onGenerateRoute: WebRoutes.generateRoute,
      )
          : MaterialApp(
        title: 'Farm Management',
        navigatorObservers: [observer],
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),             // mobile as before
      ),
    );
  }
}
