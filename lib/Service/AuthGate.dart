import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/View/SplashScreen/SplashScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Bloc/Authentication/AuthBloc.dart';
import '../Bloc/Authentication/AuthState.dart';
import '../Bloc/Navigation/NavigationBloc.dart';
import '../Bloc/Navigation/NavigationEvent.dart';
import '../Bloc/Subscription/SubscriptionCubit.dart';
import '../Component/NavigationBar/CustomBottomNavigationBar.dart';
import '../Component/SnackBar/WarningSnackBar.dart';
import '../View/Authentication/LoginScreen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  /// Replaced on each sign-in so the main tree re-mounts, discarding anything
  /// the previous session cached.
  Key _contentKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          WarningSnackBar.show(
            context,
            message: AppLocalizations.of(context).loginFailedPleaseEnterCorrectEmailAndPassword,
          );
        }

        if (state is AuthLoggedOut) {
          // AuthGate lives in the first route, so swapping its child is not
          // enough: any dialog or pushed screen still sits above it and would
          // keep covering the LoginScreen. Clear the stack down to this route.
          // Also covers logouts triggered by the 401 interceptor from any screen.
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<SubscriptionCubit>().reset();
        }

        if (state is AuthSuccess) {
          // A different person may have just signed in on this device. Reset the
          // nav to Home and force the tree to rebuild rather than letting the
          // previous session's screens and cached lists show through.
          Navigator.of(context).popUntil((route) => route.isFirst);
          context.read<NavigationBloc>().add(NavigationTabChanged(0));
          setState(() => _contentKey = UniqueKey());
          // Load subscription status so feature gates are correct immediately.
          context.read<SubscriptionCubit>().loadStatus();
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading || state is AuthInitial) {
            return const SplashScreen();
          }

          if (state is AuthSuccess) {
            return CustomBottomNavigationBar(key: _contentKey);
          }

          return const LoginScreen(); // AuthLoggedOut or AuthFailure
        },
      ),
    );
  }
}