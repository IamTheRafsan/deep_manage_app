import 'package:deep_manage_app/Component/NavigationBar/CustomBottomNavigationBar.dart';
import 'package:deep_manage_app/Component/SnackBar/ErrorSnackBar.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:deep_manage_app/View/Notifications/NotificationsScreen.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.onBackPressed,
    this.showBackButton = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Future<void> _openWhatsApp(BuildContext context) async {
    const phoneNumber = '8801795584109';
    final Uri whatsappAppUri = Uri.parse("whatsapp://send?phone=$phoneNumber");
    final Uri whatsappWebUri = Uri.parse("https://wa.me/$phoneNumber");

    // 1. Attempt native WhatsApp app launch
    try {
      final launched = await launchUrl(
        whatsappAppUri,
        mode: LaunchMode.externalNonBrowserApplication,
      );
      if (launched) return;
    } catch (_) {
      // Fall through to universal link
    }

    // 2. Attempt universal link (handles WhatsApp, WhatsApp Business, or browser)
    try {
      final launchedWeb = await launchUrl(
        whatsappWebUri,
        mode: LaunchMode.externalApplication,
      );
      if (launchedWeb) return;
    } catch (_) {
      // Fall through
    }

    // 3. Fallback to api.whatsapp.com
    try {
      final Uri fallbackUri = Uri.parse("https://api.whatsapp.com/send?phone=$phoneNumber");
      final launchedFallback = await launchUrl(
        fallbackUri,
        mode: LaunchMode.externalApplication,
      );
      if (launchedFallback) return;
    } catch (_) {
      // Failed all attempts
    }

    if (context.mounted) {
      ErrorSnackBar.show(context,
          message: AppLocalizations.of(context).whatsAppUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: titleWidget != null
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: titleWidget!,
            )
          : Padding(
              padding: const EdgeInsets.all(0.0),
              child: Text(title ?? '', style: AppText.AppBarHeading()),
            ),
      backgroundColor: color.primaryColor,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      leading: _buildLeading(context),
      automaticallyImplyLeading: showBackButton,
      actions: [
        // WhatsApp Business Chat Button (left of notification icon)
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.chat_rounded, color: Colors.white),
            iconSize: 22.0,
            tooltip: AppLocalizations.of(context).whatsAppSupportTooltip,
            onPressed: () => _openWhatsApp(context),
          ),
        ),
        // Notification Icon
        Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.only(right: 4.0),
            child: IconButton(
              icon: const Icon(Icons.notifications_active, color: Colors.white),
              iconSize: 22.0,
              tooltip: AppLocalizations.of(context).notifications,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
            ),
          ),
        ),
        // Custom actions passed from screen
        ...?actions,
      ],
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (showBackButton) {
      return IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: color.buttonTextPrimaryColor,),
        iconSize: 20.0,
        onPressed: onBackPressed ?? () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              AppPageRoute(builder: (_) => const CustomBottomNavigationBar()),
              (route) => false,
            );
          }
        },
        tooltip: AppLocalizations.of(context).back,
      );
    }

    return null;
  }
}
