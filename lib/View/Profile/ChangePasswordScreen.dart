import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/View/Profile/ProfileScreen.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).changePassword,
      body: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserPasswordChanged) {
            setState(() => _isLoading = false);
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).passwordChangedSuccessfully);

            // Clear fields
            _currentPasswordController.clear();
            _newPasswordController.clear();
            _confirmPasswordController.clear();

            // Go back after 1.5 seconds
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                Navigator.push(
                    context,
                    AppPageRoute(builder: (context) => ProfileScreen())
                );
              }
            });
          }

          if (state is UserError) {
            setState(() => _isLoading = false);
            WarningSnackBar.show(context, message: state.message);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: color.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.primaryColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context).security,
                            style: AppText.HeadingText(),
                          ),
                          const SizedBox(height: 4),
                          Text(AppLocalizations.of(context).changeYourAccountPassword,
                            style: AppText.BodyText(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Password Change Form
              Text(AppLocalizations.of(context).passwordInformation,
                style: AppText.SubHeadingText(),
              ),
              const SizedBox(height: 16),

              // Current Password
              TextInputField(
                controller: _currentPasswordController,
                label: AppLocalizations.of(context).currentPassword,
                obscureText: _obscureCurrentPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
                    color: color.textMuted,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureCurrentPassword = !_obscureCurrentPassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),

              // New Password
              TextInputField(
                controller: _newPasswordController,
                label: AppLocalizations.of(context).newPassword,
                obscureText: _obscureNewPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                    color: color.textMuted,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Confirm Password
              TextInputField(
                controller: _confirmPasswordController,
                label: AppLocalizations.of(context).confirmNewPassword,
                obscureText: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    color: color.textMuted,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Password Requirements
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.inputBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context).passwordRequirements,
                      style: AppText.BodyText().copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: _newPasswordController.text.length >= 6 ? Colors.green : color.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).atLeast6CharactersLong,
                          style: AppText.BodyText().copyWith(
                            fontSize: 12,
                            color: _newPasswordController.text.length >= 6 ? Colors.green : color.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: _newPasswordController.text.isNotEmpty &&
                              _newPasswordController.text != _currentPasswordController.text
                              ? Colors.green : color.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).differentFromCurrentPassword,
                          style: AppText.BodyText().copyWith(
                            fontSize: 12,
                            color: _newPasswordController.text.isNotEmpty &&
                                _newPasswordController.text != _currentPasswordController.text
                                ? Colors.green : color.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: _newPasswordController.text.isNotEmpty &&
                              _confirmPasswordController.text.isNotEmpty &&
                              _newPasswordController.text == _confirmPasswordController.text
                              ? Colors.green : color.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).passwordsMatch,
                          style: AppText.BodyText().copyWith(
                            fontSize: 12,
                            color: _newPasswordController.text.isNotEmpty &&
                                _confirmPasswordController.text.isNotEmpty &&
                                _newPasswordController.text == _confirmPasswordController.text
                                ? Colors.green : color.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Change Password Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: PrimaryButton(
                  onPressed: _isLoading ? null : _changePassword,
                  text: _isLoading ? AppLocalizations.of(context).changingPasswordEllipsis : AppLocalizations.of(context).changePassword,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    // Validation
    if (_currentPasswordController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterYourCurrentPassword);
      return;
    }

    if (_newPasswordController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterANewPassword);
      return;
    }

    if (_confirmPasswordController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseConfirmYourNewPassword);
      return;
    }

    if (_newPasswordController.text.length < 6) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).passwordMustBeAtLeast6CharactersLong);
      return;
    }

    if (_newPasswordController.text == _currentPasswordController.text) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).newPasswordCannotBeTheSameAsCurrentPassword);
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).newPasswordsDoNotMatch);
      return;
    }

    setState(() => _isLoading = true);

    final changeData = {
      "currentPassword": _currentPasswordController.text.trim(),
      "newPassword": _newPasswordController.text.trim(),
      "confirmPassword": _confirmPasswordController.text.trim(),
    };

    // Dispatch event to UserBloc
    context.read<UserBloc>().add(ChangeUserPassword(changeData));
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}