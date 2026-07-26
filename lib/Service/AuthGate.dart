import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/View/SplashScreen/SplashScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Bloc/Authentication/AuthBloc.dart';
import '../Bloc/Authentication/AuthState.dart';
import '../Component/NavigationBar/CustomBottomNavigationBar.dart';
import '../Component/SnackBar/WarningSnackBar.dart';
import '../View/Authentication/LoginScreen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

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
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading || state is AuthInitial) {
            return const SplashScreen();
          }

          if (state is AuthSuccess) {
            return const CustomBottomNavigationBar();
          }

          return const LoginScreen(); // AuthLoggedOut or AuthFailure
        },
      ),
    );
  }
}