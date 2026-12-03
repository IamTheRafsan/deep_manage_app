import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Styles/AppTheme.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/Language/LanguageCubit.dart';
import 'LoginScreen.dart';
import 'RegisterScreen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Intentionally kept on the pre-refresh theme so this screen looks
    // exactly as before the UI refresh.
    return Theme(
      data: buildLegacyTheme(),
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 52,
        automaticallyImplyLeading: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0, top: 4.0),
            child: _WelcomeLanguageSelector(),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxHeight < 680;
            final logoHeight = isSmallScreen ? 48.0 : 64.0;
            final imageHeight = isSmallScreen ? 180.0 : 230.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 24.0,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Logo at the top of the UI
                          Center(
                            child: Image.asset(
                              'assets/images/shopaide_logo.png',
                              height: logoHeight,
                              fit: BoxFit.contain,
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 12 : 18),

                          // 2. Welcome illustration image
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxHeight: imageHeight,
                                  maxWidth: 380,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/welcome_image.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 28 : 36),

                          // 3. Question heading
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              l10n.alreadyUsingShopAideQuestion,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: color.textPrimaryColor,
                                height: 1.35,
                              ),
                            ),
                          ),
                          SizedBox(height: isSmallScreen ? 20 : 28),

                          // 4. Button 1: Log In (Existing merchant)
                          _WelcomeOptionButton(
                            title: l10n.welcomeLoginButtonTitle,
                            subtitle: l10n.welcomeLoginButtonSubtitle,
                            isPrimary: true,
                            icon: Icons.login_rounded,
                            onTap: () {
                              Navigator.push(
                                context,
                                AppPageRoute(builder: (_) => const LoginScreen()),
                              );
                            },
                          ),
                          const SizedBox(height: 20),

                          // 5. Button 2: Create New Account (First time merchant)
                          _WelcomeOptionButton(
                            title: l10n.welcomeRegisterButtonTitle,
                            subtitle: l10n.welcomeRegisterButtonSubtitle,
                            isPrimary: false,
                            icon: Icons.storefront_outlined,
                            onTap: () {
                              Navigator.push(
                                context,
                                AppPageRoute(builder: (_) => const RegisterScreen()),
                              );
                            },
                          ),

                          const Spacer(),
                          const SizedBox(height: 20),

                          // 6. Footer branding
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.poweredBy,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Image.asset(
                                'assets/images/logo_aloq.png',
                                height: 20,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.allRightsReserved,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      ),
    );
  }
}

/// Styled Welcome Option Button with a prominent title, descriptive subtitle, and arrow
class _WelcomeOptionButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isPrimary;
  final IconData icon;
  final VoidCallback onTap;

  const _WelcomeOptionButton({
    required this.title,
    required this.subtitle,
    required this.isPrimary,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: isPrimary ? color.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPrimary ? color.primaryColor : color.borderColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isPrimary
                    ? color.primaryColor.withValues(alpha: 0.25)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: isPrimary ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? Colors.white.withValues(alpha: 0.18)
                      : color.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isPrimary ? Colors.white : color.primaryColor,
                ),
              ),
              const SizedBox(width: 14),

              // Title and Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isPrimary ? Colors.white : color.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: isPrimary
                            ? Colors.white.withValues(alpha: 0.88)
                            : color.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.85)
                    : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Language Selector with dropdown for Bengali & English
class _WelcomeLanguageSelector extends StatelessWidget {
  const _WelcomeLanguageSelector();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        final isBn = locale.languageCode == 'bn';
        return PopupMenuButton<String>(
          onSelected: (code) {
            context.read<LanguageCubit>().setLocale(code);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'bn',
              child: Row(
                children: [
                  Text('🇧🇩 ', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Text('বাংলা', style: TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'en',
              child: Row(
                children: [
                  Text('🇺🇸 ', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Text('English', style: TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, size: 18, color: color.primaryColor),
                const SizedBox(width: 6),
                Text(
                  isBn ? 'বাংলা' : 'English',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: color.primaryColor,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, size: 18, color: color.primaryColor),
              ],
            ),
          ),
        );
      },
    );
  }
}
