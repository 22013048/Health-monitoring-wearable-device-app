import 'package:flutter/material.dart';
import 'services/mock_sensor_service.dart';
import 'services/wifi_service.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart'; // Import ProfileScreen
import 'screens/edit_profile_screen.dart'; // Import EditProfileScreen

class AppRoutes {
  // Method to extract arguments safely
  static Map<String, dynamic> _getArguments(BuildContext context) {
    return ModalRoute.of(context)?.settings.arguments
            as Map<String, dynamic>? ??
        {};
  }

  // Get all routes
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      '/': (context) => LoginScreen(), // Home or login screen
      '/login': (context) => LoginScreen(), // Login screen
      '/signup': (context) => SignUpScreen(), // SignUp screen
      '/dashboard': (context) {
        final arguments = _getArguments(context);

        // Get argument values, with sensible defaults if not provided
        final isMock = arguments['isMock'] as bool? ?? true;
        final sensorService = arguments['sensorService'] ??
            (isMock ? MockSensorService() : WiFiService());
        final profileImageUrl =
            arguments['profileImageUrl'] ?? 'assets/default_profile.png';
        final username = arguments['username'] ?? 'Default Username';

        if (username.isEmpty || profileImageUrl.isEmpty) {
          // Show error if essential arguments are missing
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Missing essential data for dashboard')),
          );
          return Container(); // Return an empty container or fallback screen
        }

        return DashboardScreen(
          isMock: isMock,
          sensorService: sensorService,
          profileImageUrl: profileImageUrl,
          username: username,
        );
      },
      '/profile': (context) {
        final arguments = _getArguments(context);

        final profileImageUrl =
            arguments['profileImageUrl'] ?? 'assets/default_profile.png';
        final username = arguments['username'] ?? 'Default Username';

        return ProfileScreen(
          profileImageUrl: profileImageUrl,
          username: username,
        );
      },
      '/edit_profile': (context) {
        final arguments = _getArguments(context);

        final initialUsername = arguments['username'] ?? 'Default Username';
        final initialProfileImageUrl =
            arguments['profileImageUrl'] ?? 'assets/default_profile.png';

        return EditProfileScreen(
          initialUsername: initialUsername,
          initialProfileImageUrl: initialProfileImageUrl,
        );
      },
    };
  }

  // Utility method to handle successful sign-up and navigate to the login screen
  static void navigateToLogin(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/login');
  }
}
