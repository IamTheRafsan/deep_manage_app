import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: 'Settings',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coming Soon Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.primaryColor.withOpacity(0.1),
                    color.primaryColor.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.primaryColor.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.settings_outlined,
                    size: 48,
                    color: color.primaryColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Settings Coming Soon",
                    style: AppText.HeadingText().copyWith(
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "We're working hard to bring you more options",
                    style: AppText.BodyText().copyWith(
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // // Information Section
            // Text(
            //   "What to expect",
            //   style: AppText.SubHeadingText(),
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.dark_mode_outlined,
            //   title: "Theme Options",
            //   description: "Light, Dark, and System theme preferences",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.notifications_outlined,
            //   title: "Notifications",
            //   description: "Manage your notification preferences",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.language_outlined,
            //   title: "Language",
            //   description: "Change app language",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.security_outlined,
            //   title: "Privacy & Security",
            //   description: "Manage your privacy settings",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.storage_outlined,
            //   title: "Data Management",
            //   description: "Clear cache, export data, and more",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.help_outline,
            //   title: "Help & Support",
            //   description: "FAQs, contact support, and tutorials",
            // ),
            // const SizedBox(height: 12),
            //
            // _buildInfoCard(
            //   icon: Icons.info_outline,
            //   title: "About",
            //   description: "App version: 1.0.0",
            // ),
            //
            // const SizedBox(height: 24),
            //
            // // Feedback Section
            // Container(
            //   width: double.infinity,
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.grey[100],
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   child: Row(
            //     children: [
            //       Container(
            //         padding: const EdgeInsets.all(8),
            //         decoration: BoxDecoration(
            //           color: color.primaryColor.withOpacity(0.1),
            //           borderRadius: BorderRadius.circular(8),
            //         ),
            //         child: Icon(
            //           Icons.feedback_outlined,
            //           color: color.primaryColor,
            //           size: 20,
            //         ),
            //       ),
            //       const SizedBox(width: 12),
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: [
            //             Text(
            //               "Have suggestions?",
            //               style: AppText.BodyText().copyWith(
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //             Text(
            //               "We'd love to hear your feedback!",
            //               style: AppText.BodyText().copyWith(
            //                 fontSize: 12,
            //                 color: Colors.grey[600],
            //               ),
            //             ),
            //           ],
            //         ),
            //       ),
            //       TextButton(
            //         onPressed: () {
            //           // TODO: Add feedback functionality
            //           ScaffoldMessenger.of(context).showSnackBar(
            //             const SnackBar(
            //               content: Text("Feedback feature coming soon!"),
            //               duration: Duration(seconds: 2),
            //             ),
            //           );
            //         },
            //         child: Text(
            //           "Send",
            //           style: TextStyle(
            //             color: color.primaryColor,
            //             fontWeight: FontWeight.w600,
            //           ),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color.primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppText.BodyText().copyWith(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 20,
            color: Colors.grey[400],
          ),
        ],
      ),
    );
  }
}