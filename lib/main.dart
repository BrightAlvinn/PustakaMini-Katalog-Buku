import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_routes.dart';
import 'config/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/api_search_screen.dart';
import 'screens/book_detail_screen.dart';
import 'screens/book_form_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_profile_screen.dart';
import 'screens/splash_gate_screen.dart';
import 'services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  runApp(const PustakaMiniApp());
}

/// Root widget aplikasi PustakaMini (Job 4, 8, 9).
class PustakaMiniApp extends StatelessWidget {
  const PustakaMiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'PustakaMini',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            initialRoute: AppRoutes.splashGate,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case AppRoutes.splashGate:
        return MaterialPageRoute(builder: (_) => const SplashGateScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.bookDetail:
        final bookId = routeSettings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => BookDetailScreen(bookId: bookId),
        );
      case AppRoutes.bookForm:
        final args = routeSettings.arguments as BookFormArgs?;
        return MaterialPageRoute(
          builder: (_) => BookFormScreen(args: args),
        );
      case AppRoutes.apiSearch:
        final returnSelection = routeSettings.arguments as bool? ?? true;
        return MaterialPageRoute(
          builder: (_) => ApiSearchScreen(returnSelection: returnSelection),
        );
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsProfileScreen());
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}
