import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';
import '../../Bloc/Authentication/AuthState.dart';
import '../../Styles/AppText.dart';
import 'RegisterScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late AuthBloc _authBloc;
  bool _obsecurePassword = true;

  @override
  void initState() {
    super.initState();
    _authBloc = context.read<AuthBloc>();
    // No CheckLoginStatusEvent here. AuthBloc already runs it once at startup,
    // and re-running it on mount creates a loop after logout:
    // AuthLoggedOut -> LoginScreen mounts -> check -> AuthLoading -> SplashScreen
    // -> AuthLoggedOut -> LoginScreen mounts -> ... (endless spinner).
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      _authBloc.add(
        LoginEvent(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {

        // AuthSuccess is handled by AuthGate, which swaps this screen for the
        // CustomBottomNavigationBar. Pushing it here instead would replace the
        // AuthGate route itself, leaving nothing to react to a later logout.
        if (state is AuthFailure) {
          final cleanError = state.error.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
          WarningSnackBar.show(
            context,
            message: cleanError.isNotEmpty
                ? cleanError
                : AppLocalizations.of(context).loginFailedPleaseEnterCorrectEmailAndPassword,
          );
        }
      },
      child: Scaffold(
        backgroundColor: color.backgroundColor,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/lotties/cctv.json'),
                  const SizedBox(height: 20),

                  Text(AppLocalizations.of(context).login,
                    style: AppText.HeadingText(),
                  ),
                  const SizedBox(height: 40),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextInputField(
                          label: AppLocalizations.of(context).email,
                          controller: _emailController,
                          prefixIcon: const Icon(Icons.email),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter email';
                            }
                            final emailRegex = RegExp(
                              r'^[^@]+@[^@]+\.[^@]+',
                            );

                            if (!emailRegex.hasMatch(value.trim())) {
                              return 'Invalid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),

                        TextInputField(
                          label: AppLocalizations.of(context).password,
                          controller: _passwordController,
                          prefixIcon: const Icon(Icons.lock),
                          obscureText: _obsecurePassword,
                          suffixIcon: Icon(
                            _obsecurePassword ? Icons.visibility : Icons.visibility_off,
                          ),
                          onSuffixPressed: () {
                            setState(() {
                              _obsecurePassword = !_obsecurePassword; // Toggle the value
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter password';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {

                            return SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: PrimaryButton(
                                text: state is AuthLoading
                                    ? "Signing In..."
                                    : "Sign In",
                                onPressed: state is AuthLoading
                                    ? null
                                    : _handleLogin,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        // Sign-up creates a whole business, so it is deliberately
                        // the quieter of the two actions: most people opening this
                        // screen already have a shop and are signing back in.
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            return TextButton(
                              onPressed: state is AuthLoading
                                  ? null
                                  : () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterScreen(),
                                        ),
                                      ),
                              child: Text(
                                "New here? Create your shop",
                                style: AppText.BodyText(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Add "Powered by" section here
                  const SizedBox(height: 40),
                  _buildPoweredBySection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// Method to build the "Powered by" section
Widget _buildPoweredBySection() {
  return Column(
    children: [
      const Divider(
        color: Colors.grey,
        thickness: 0.5,
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              Text(
                "Powered by -",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              Image.asset(
                'assets/images/logo_aloq.png', // Replace with your logo path
                height: 80,
                width: 80,
                fit: BoxFit.contain,
              ),

            ],
          ),
          Text(
            "", // Replace with your company name
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[800],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      Text(
        "© ${DateTime.now().year} All Rights Reserved",
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[400],
        ),
      ),
    ],
  );
}
