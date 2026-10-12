import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Styles/Color.dart';

class AppVersionService {
  static Future<PackageInfo> getPackageInfo() async {
    return await PackageInfo.fromPlatform();
  }

  /// Checks for updates directly from Google Play Store using Play Core SDK.
  /// Falls back to local/dialog check if Play Store SDK is unavailable.
  static Future<void> checkUpdate(BuildContext context, {bool showNoUpdateToast = false}) async {
    final info = await getPackageInfo();

    // 1. Try Native Google Play Store In-App Update API first
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

        if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
          if (updateInfo.immediateUpdateAllowed) {
            // High priority / mandatory update flow managed by Google Play
            await InAppUpdate.performImmediateUpdate();
            return;
          } else if (updateInfo.flexibleUpdateAllowed) {
            // Flexible background download flow managed by Google Play
            await InAppUpdate.startFlexibleUpdate();
            await InAppUpdate.completeFlexibleUpdate();
            return;
          }
        } else if (showNoUpdateToast && context.mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.appIsUpToDate(info.version)),
              backgroundColor: color.primaryColor,
            ),
          );
          return;
        }
      } catch (e) {
        if (kDebugMode) {
          print('[AppVersionService] Play Store in-app update not available (likely debug/emulator build): $e');
        }
      }
    }

    // 2. Fallback check for debug/emulator environments or non-Play builds
    _fallbackCheck(context, info: info, showNoUpdateToast: showNoUpdateToast);
  }

  static void _fallbackCheck(
    BuildContext context, {
    required PackageInfo info,
    required bool showNoUpdateToast,
  }) {
    if (showNoUpdateToast && context.mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.appIsUpToDate(info.version)),
          backgroundColor: color.primaryColor,
        ),
      );
    }
  }

  /// Manually launches the Google Play Store page for ShopAide
  static Future<void> openPlayStore() async {
    const playStoreUrl = 'https://play.google.com/store/apps/details?id=com.aloq.shopaide';
    final url = Uri.parse(playStoreUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}
