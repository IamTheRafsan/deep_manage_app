import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';
import '../../Bloc/Authentication/AuthState.dart';
import '../../Bloc/Language/LanguageCubit.dart';
import '../../Service/ConnectivityService.dart';
import '../../Styles/AppText.dart';
import '../NoInternet/NoInternetScreen.dart';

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
  final TextEditingController _phoneController = TextEditingController();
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
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (!ConnectivityService.isCurrentlyOnline) {
      final reachable = await ConnectivityService.checkInternetReachability();
      if (!reachable && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NoInternetScreen(
              onRetry: () async {
                _handleRegister();
              },
            ),
          ),
        );
        return;
      }
    }

    if (mounted) {
      // Flag that this is a first registration so AuthGate shows the
      // onboarding popup exactly once after the user lands on the home screen.
      SharedPreferences.getInstance()
          .then((prefs) => prefs.setBool('show_onboarding', true));

      context.read<AuthBloc>().add(
            RegisterEvent(
              email: _emailController.text.trim(),
              // Not trimmed: a password's leading or trailing space is part of it,
              // and silently dropping one here would store a different password
              // than the one the person typed and will type again at sign-in.
              password: _passwordController.text,
              displayName: _nameController.text.trim(),
              businessName: _businessNameController.text.trim(),
              phoneNumber: _phoneController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // AuthSuccess needs nothing here. AuthGate listens for it too and pops
        // back to the root route, which removes this screen and shows the app.
        if (state is AuthRegistrationFailure) {
          final cleanError = state.error.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
          if (cleanError == 'NO_INTERNET' || ConnectivityService.isConnectionError(cleanError)) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoInternetScreen(
                  onRetry: () async {
                    _handleRegister();
                  },
                ),
              ),
            );
            return;
          }
          WarningSnackBar.show(context, message: cleanError.isNotEmpty ? cleanError : state.error);
        }
      },
      child: Scaffold(
        backgroundColor: color.backgroundColor,
        appBar: AppBar(
          backgroundColor: color.backgroundColor,
          elevation: 0,
          toolbarHeight: 48,
          iconTheme: IconThemeData(color: color.primaryColor),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16.0, top: 4.0),
              child: _LanguageSelector(),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.createYourShopTitle,
                      style: AppText.HeadingText(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.createYourShopSubtitle,
                      style: AppText.BodyText(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextInputField(
                            label: l10n.businessName,
                            controller: _businessNameController,
                            prefixIcon: const Icon(Icons.storefront),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnterBusinessName;
                              }
                              if (value.trim().length > 200) {
                                return l10n.businessNameTooLong;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          TextInputField(
                            label: l10n.yourName,
                            controller: _nameController,
                            prefixIcon: const Icon(Icons.person),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnterYourName;
                              }
                              if (value.trim().length > 100) {
                                return l10n.nameTooLong;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),

                          TextInputField(
                            label: l10n.phoneNumber,
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: const Icon(Icons.phone),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnterPhoneNumber;
                              }
                              // Bangladeshi mobile phone numbers: 013-019 followed by 8 digits
                              final phoneClean = value.trim().replaceAll(RegExp(r'[\s\-]'), '');
                              final phoneRegex = RegExp(r'^(\+?88)?01[3-9]\d{8}$');
                              if (!phoneRegex.hasMatch(phoneClean)) {
                                return l10n.invalidPhoneNumber;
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
                                return l10n.pleaseEnterEmail;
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
                                return l10n.pleaseEnterPassword;
                              }
                              if (value.length < 8) {
                                return l10n.passwordMinLength;
                              }
                              if (!RegExp(r'[A-Z]').hasMatch(value)) {
                                return l10n.passwordUppercase;
                              }
                              if (!RegExp(r'[a-z]').hasMatch(value)) {
                                return l10n.passwordLowercase;
                              }
                              if (!RegExp(r'[0-9]').hasMatch(value)) {
                                return l10n.passwordNumber;
                              }
                              if (value.length > 100) {
                                return l10n.passwordTooLong;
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
                                return l10n.pleaseConfirmPassword;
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
                                text: busy ? l10n.creatingShop : l10n.createShop,
                                isLoading: busy,
                                onPressed: busy ? null : _handleRegister,
                              );
                            },
                          ),
                          const SizedBox(height: 15),

                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              l10n.alreadyHaveAnAccount,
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
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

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
              value: 'en',
              child: Row(
                children: [
                  Text('🇺🇸 ', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Text('English', style: TextStyle(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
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
