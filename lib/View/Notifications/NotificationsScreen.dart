import 'package:flutter/material.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Notifications",
      showBackButton: false,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Empty state icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: color.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_none_outlined,
                  size: 64,
                  color: color.primaryColor,
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                "No Notifications",
                style: AppText.HeadingText().copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              Text(
                "You're all caught up!\nNew notifications will appear here",
                textAlign: TextAlign.center,
                style: AppText.BodyText().copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              // Optional: Refresh button
              OutlinedButton.icon(
                onPressed: () {
                  // Add refresh logic here when you implement notifications
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Checking for new notifications..."),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.refresh_outlined, size: 18),
                label: const Text("Check for updates"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: color.primaryColor,
                  side: BorderSide(color: color.primaryColor.withOpacity(0.5)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}