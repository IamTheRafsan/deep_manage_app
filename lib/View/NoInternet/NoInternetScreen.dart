import 'package:flutter/material.dart';
import '../../Component/Buttons/LanguageToggle.dart';
import '../../Service/ConnectivityService.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';
import '../../l10n/app_localizations.dart';

/// Full-screen standalone page shown when there is no internet connection.
class NoInternetScreen extends StatefulWidget {
  final Future<void> Function()? onRetry;

  const NoInternetScreen({super.key, this.onRetry});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: color.pageBackgroundTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: Navigator.canPop(context),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0, top: 4.0),
            child: LanguageToggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: NoInternetWidget(
              showLanguageToggle: false,
              onRetry: () async {
                if (widget.onRetry != null) {
                  await widget.onRetry!();
                }
                if (context.mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable embedded widget that renders a user-friendly "No Internet Connection" state.
class NoInternetWidget extends StatefulWidget {
  final Future<void> Function()? onRetry;
  final bool showLanguageToggle;

  const NoInternetWidget({
    super.key,
    this.onRetry,
    this.showLanguageToggle = true,
  });

  @override
  State<NoInternetWidget> createState() => _NoInternetWidgetState();
}

class _NoInternetWidgetState extends State<NoInternetWidget> {
  bool _isChecking = false;

  Future<void> _handleRetry() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    try {
      if (widget.onRetry != null) {
        await widget.onRetry!();
      }
      final isOnline = await ConnectivityService.checkConnectivity();
      if (isOnline) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: color.success,
              content: Text(AppLocalizations.of(context).connectionRestored),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: color.danger,
              content: Text(
                AppLocalizations.of(context).pleaseCheckYourConnectionAndTryAgain,
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.showLanguageToggle) ...[
              const Align(
                alignment: Alignment.topRight,
                child: LanguageToggle(),
              ),
              const SizedBox(height: 16),
            ],

            // Visual: Double ring WiFi off badge with brand gradient
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.primaryColor.withValues(alpha: 0.08),
                border: Border.all(
                  color: color.primaryColor.withValues(alpha: 0.18),
                  width: 2,
                ),
              ),
              child: Center(
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.primary,
                    boxShadow: [
                      BoxShadow(
                        color: color.primaryColor.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Title
            Text(
              l10n.noInternetConnection,
              textAlign: TextAlign.center,
              style: AppTextStyles.headline,
            ),

            const SizedBox(height: 12),

            // Description
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                l10n.noInternetHelpTip,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: color.textMuted, height: 1.5),
              ),
            ),

            const SizedBox(height: 32),

            // Retry Button
            SizedBox(
              width: 220,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isChecking ? null : _handleRetry,
                icon: _isChecking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  _isChecking ? l10n.checkingConnection : l10n.retry,
                  style: AppTextStyles.button,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: color.primaryColor.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.controlAll,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

