import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';

/// Purely visual loading screen shown by [AuthGate] while the auth state is
/// being resolved. It must not navigate on its own: AuthGate decides which
/// screen to show based on [AuthState].
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: color.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            _buildAppLogo(),
            SizedBox(height: 20),
            // App name
            Text(AppLocalizations.of(context).inventoryManagementApp,
              style: TextStyle(
                fontSize: 24,
                color: color.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            // Loading indicator
            CircularProgressIndicator(color: color.primaryColor),
          ],
        ),
      ),
    );
  }
}


Widget _buildAppLogo() {
  return SizedBox(
    width: 120,
    height: 120,
    child: Image.asset(
      "assets/images/logo_aloq.png",
      fit: BoxFit.contain,
      // If image fails to load, show a placeholder
      errorBuilder: (context, error, stackTrace) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person,
            size: 60,
            color: Colors.blue,
          ),
        );
      },
    ),
  );
}