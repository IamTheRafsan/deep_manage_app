import 'package:deep_manage_app/Component/Cards/ProfileScreenCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Service/AppVersionService.dart';
import 'package:deep_manage_app/View/Settings/NotificationSettingsScreen.dart';
import 'package:deep_manage_app/View/Settings/PosFeedbackSettingsScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';

/// Screen listing all system and app configurations.
/// Located in Profile -> Configurations.
class ConfigurationScreen extends StatelessWidget {
  const ConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlobalScaffold(
      title: l10n.configurations,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            ProfileScreenCard(
              icon: Icons.volume_up_rounded,
              header: l10n.posFeedbackSettings,
              onTap: () {
                Navigator.push(
                  context,
                  AppPageRoute(
                    builder: (context) => const PosFeedbackSettingsScreen(),
                  ),
                );
              },
            ),
            ProfileScreenCard(
              icon: Icons.notifications_active_outlined,
              header: l10n.notifications,
              onTap: () {
                Navigator.push(
                  context,
                  AppPageRoute(
                    builder: (context) => const NotificationSettingsScreen(),
                  ),
                );
              },
            ),
            ProfileScreenCard(
              icon: Icons.system_update_rounded,
              header: l10n.checkForUpdates,
              onTap: () {
                AppVersionService.checkUpdate(context, showNoUpdateToast: true);
              },
            ),
          ],
        ),
      ),
    );
  }
}
