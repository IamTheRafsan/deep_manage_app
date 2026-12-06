import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/View/Onboarding/OnboardingDialog.dart';
import 'package:deep_manage_app/View/SplashScreen/SplashScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Bloc/Authentication/AuthBloc.dart';
import '../Bloc/Authentication/AuthState.dart';
import '../Bloc/Navigation/NavigationBloc.dart';
import '../Bloc/Navigation/NavigationEvent.dart';
import '../Bloc/Subscription/SubscriptionCubit.dart';
import '../Component/NavigationBar/CustomBottomNavigationBar.dart';
import '../Component/SnackBar/WarningSnackBar.dart';
import '../Service/ConnectivityService.dart';
import '../Service/OfflineSyncService.dart';
import '../View/Authentication/LoginScreen.dart';
import '../View/Authentication/WelcomeScreen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  /// Replaced on each sign-in so the main tree re-mounts, discarding anything
  /// the previous session cached.
  Key _contentKey = UniqueKey();

  /// Whether the initial startup login check has completed.
  bool _isInitialized = false;

  /// Tracks whether the user has logged out during this app session.
  /// When true, [LoginScreen] is shown instead of [WelcomeScreen].
  bool _hasLoggedOut = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is! AuthInitial && state is! AuthLoading) {
          _isInitialized = true;
        }

        if (state is AuthFailure) {
          if (!state.error.contains('NO_INTERNET') &&
              !ConnectivityService.isConnectionError(state.error)) {
            WarningSnackBar.show(
              context,
              message: AppLocalizations.of(context).loginFailedPleaseEnterCorrectEmailAndPassword,
            );
          }
        }

        if (state is AuthLoggedOut) {
          // AuthGate lives in the first route, so swapping its child is not
          // enough: any dialog or pushed screen still sits above it and would
          // keep covering the LoginScreen. Clear the stack down to this route.
          // Also covers logouts triggered by the 401 interceptor from any screen.
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<SubscriptionCubit>().reset();
          if (state is AuthSessionExpired) {
            WarningSnackBar.show(
              context,
              message: AppLocalizations.of(context).sessionExpiredMessage,
            );
          }
          setState(() {
            _hasLoggedOut = true;
          });
          // The queue stays on the phone; it just stops counting for this shop.
          OfflineSyncService.refreshStatus();
        }

        if (state is AuthSuccess) {
          // A different person may have just signed in on this device. Reset the
          // nav to Home and force the tree to rebuild rather than letting the
          // previous session's screens and cached lists show through.
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<NavigationBloc>().add(NavigationTabChanged(0));
          // Send any sales this shop saved offline before signing in again.
          OfflineSyncService.syncNow();
          setState(() {
            _contentKey = UniqueKey();
            _hasLoggedOut = false;
          });
          // Load subscription status so feature gates are correct immediately.
          context.read<SubscriptionCubit>().loadStatus();

          // Show the one-time onboarding popup after first registration.
          // RegisterScreen sets 'show_onboarding = true' before dispatching
          // RegisterEvent; we consume the flag here so it fires exactly once.
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final prefs = await SharedPreferences.getInstance();
            if (prefs.getBool('show_onboarding') == true) {
              await prefs.setBool('show_onboarding', false);
              if (context.mounted) {
                await showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const OnboardingDialog(),
                );
              }
            }
          });
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (!_isInitialized && (state is AuthLoading || state is AuthInitial)) {
            return const SplashScreen();
          }

          if (state is AuthSuccess) {
            return CustomBottomNavigationBar(key: _contentKey);
          }

          if (_hasLoggedOut || state is AuthLoggedOut) {
            return const LoginScreen();
          }

          return const WelcomeScreen(); // AuthUnauthenticated or fresh cold start
        },
      ),
    );
  }
}