import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';
import '../../Bloc/Authentication/AuthState.dart';
import '../../Bloc/Language/LanguageCubit.dart';
import '../../Service/ConnectivityService.dart';
import '../../Styles/AppText.dart';
import '../NoInternet/NoInternetScreen.dart';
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

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      if (!ConnectivityService.isCurrentlyOnline) {
        final reachable = await ConnectivityService.checkInternetReachability();
        if (!reachable && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoInternetScreen(
                onRetry: () async {
                  _handleLogin();
                },
              ),
            ),
          );
          return;
        }
      }
      _authBloc.add(
        LoginEvent(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        ),
      );
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.resetPassword),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.enterRegisteredEmailInstructions,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.emailAddress,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color.primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final email = resetEmailController.text.trim();
                if (email.isEmpty || !email.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.pleaseEnterValidEmail)),
                  );
                  return;
                }
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green,
                    content: Text(l10n.resetInstructionsSent),
                  ),
                );
              },
              child: Text(l10n.sendInstructions),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {

        // AuthSuccess is handled by AuthGate, which swaps this screen for the
        // CustomBottomNavigationBar. Pushing it here instead would replace the
        // AuthGate route itself, leaving nothing to react to a later logout.
        if (state is AuthFailure) {
          final cleanError = state.error.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
          if (cleanError == 'NO_INTERNET' || ConnectivityService.isConnectionError(cleanError)) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoInternetScreen(
                  onRetry: () async {
                    _handleLogin();
                  },
                ),
              ),
            );
            return;
          }
          WarningSnackBar.show(
            context,
            message: cleanError.isNotEmpty
                ? cleanError
                : l10n.loginFailedPleaseEnterCorrectEmailAndPassword,
          );
        }
      },
      child: Scaffold(
        backgroundColor: color.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 48,
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16.0, top: 4.0),
              child: _LanguageSelector(),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isSmallHeight = constraints.maxHeight < 680;
              final lottieHeight = isSmallHeight ? 110.0 : 140.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 16.0,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(flex: 1),

                            // Lottie Animation
                            Center(
                              child: SizedBox(
                                height: lottieHeight,
                                child: Lottie.asset(
                                  'assets/lotties/cctv.json',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Heading
                            Center(
                              child: Text(
                                l10n.login,
                                style: AppText.HeadingText(),
                              ),
                            ),
                            SizedBox(height: isSmallHeight ? 16 : 24),

                            // Form
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  TextInputField(
                                    label: l10n.email,
                                    controller: _emailController,
                                    prefixIcon: const Icon(Icons.email_outlined),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return l10n.pleaseEnterEmail;
                                      }
                                      final emailRegex = RegExp(
                                        r'^[^@]+@[^@]+\.[^@]+',
                                      );

                                      if (!emailRegex.hasMatch(value.trim())) {
                                        return l10n.invalidEmail;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),

                                  TextInputField(
                                    label: l10n.password,
                                    controller: _passwordController,
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    obscureText: _obsecurePassword,
                                    suffixIcon: Icon(
                                      _obsecurePassword ? Icons.visibility : Icons.visibility_off,
                                    ),
                                    onSuffixPressed: () {
                                      setState(() {
                                        _obsecurePassword = !_obsecurePassword;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return l10n.pleaseEnterPassword;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 4),

                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () => _showForgotPasswordDialog(context),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        l10n.forgotPassword,
                                        style: TextStyle(
                                          color: color.primaryColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      return SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: PrimaryButton(
                                          text: state is AuthLoading
                                              ? l10n.signingIn
                                              : l10n.signIn,
                                          onPressed: state is AuthLoading
                                              ? null
                                              : _handleLogin,
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 10),

                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      return TextButton(
                                        onPressed: state is AuthLoading
                                            ? null
                                            : () => Navigator.of(context).push(
                                                  AppPageRoute(
                                                    builder: (_) => const RegisterScreen(),
                                                  ),
                                                ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                        ),
                                        child: Text(
                                          l10n.createNewShop,
                                          style: AppText.BodyTextBold(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(flex: 2),
                            const SizedBox(height: 16),
                            _buildPoweredBySection(),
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

// Method to build the "Powered by" section
Widget _buildPoweredBySection() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Divider(
        color: Colors.grey.shade300,
        thickness: 0.8,
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "Powered by",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/images/logo_aloq.png',
            height: 24,
            fit: BoxFit.contain,
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        "© ${DateTime.now().year} All Rights Reserved",
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade400,
          letterSpacing: 0.2,
        ),
      ),
      const SizedBox(height: 4),
    ],
  );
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
