import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';
import '../../Bloc/Authentication/AuthState.dart';
import '../../Styles/AppText.dart';

/// Creates a business and its owner in one step.
///
/// This is sign-up for a *shop*, not for a person: `POST /auth/register`
/// provisions the tenant, the Owner role with every permission, and the
/// starting warehouse, outlet and payment type. Staff are added afterwards from
/// inside the app, which is why this screen asks for a business name and the
/// add-user screen does not.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _businessNameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
          RegisterEvent(
            email: _emailController.text.trim(),
            // Not trimmed: a password's leading or trailing space is part of it,
            // and silently dropping one here would store a different password
            // than the one the person typed and will type again at sign-in.
            password: _passwordController.text,
            displayName: _nameController.text.trim(),
            businessName: _businessNameController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // AuthSuccess needs nothing here. AuthGate listens for it too and pops
        // back to the root route, which removes this screen and shows the app.
        if (state is AuthRegistrationFailure) {
          WarningSnackBar.show(context, message: state.error);
        }
      },
      child: Scaffold(
        backgroundColor: color.backgroundColor,
        appBar: AppBar(
          backgroundColor: color.backgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: color.primaryColor),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Create your shop",
                  style: AppText.HeadingText(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "Set up the business and the owner account that runs it.",
                  style: AppText.BodyText(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextInputField(
                        label: "Business Name",
                        controller: _businessNameController,
                        prefixIcon: const Icon(Icons.storefront),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your business name';
                          }
                          if (value.trim().length > 200) {
                            return 'Business name must be 200 characters or fewer';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextInputField(
                        label: "Your Name",
                        controller: _nameController,
                        prefixIcon: const Icon(Icons.person),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          if (value.trim().length > 100) {
                            return 'Name must be 100 characters or fewer';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextInputField(
                        label: l10n.email,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter email';
                          }
                          final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                          if (!emailRegex.hasMatch(value.trim())) {
                            return l10n.pleaseEnterAValidEmail;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextInputField(
                        label: l10n.password,
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: Icon(
                          _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onSuffixPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter password';
                          }
                          if (value.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          if (!RegExp(r'[A-Z]').hasMatch(value)) {
                            return 'Password must contain at least one uppercase letter';
                          }
                          if (!RegExp(r'[a-z]').hasMatch(value)) {
                            return 'Password must contain at least one lowercase letter';
                          }
                          if (!RegExp(r'[0-9]').hasMatch(value)) {
                            return 'Password must contain at least one number';
                          }
                          if (value.length > 100) {
                            return 'Password must be 100 characters or fewer';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      TextInputField(
                        label: l10n.confirmPassword,
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onSuffixPressed: () {
                          setState(() =>
                              _obscureConfirmPassword = !_obscureConfirmPassword);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return l10n.passwordsDoNotMatch;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 25),

                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final busy = state is AuthLoading;
                          return PrimaryButton(
                            text: busy ? "Creating Shop..." : "Create Shop",
                            isLoading: busy,
                            onPressed: busy ? null : _handleRegister,
                          );
                        },
                      ),
                      const SizedBox(height: 15),

                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          "Already have an account? Sign in",
                          style: AppText.BodyText(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
