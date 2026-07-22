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
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading || state is AuthInitial) {
            return SplashScreen();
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