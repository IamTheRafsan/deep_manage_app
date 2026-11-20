import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';
import 'package:deep_manage_app/Component/Cards/ProfileScreenCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/View/Profile/ChangePasswordScreen.dart';
import 'package:deep_manage_app/View/Profile/RolePermissionsScreen.dart';
import 'package:deep_manage_app/View/Profile/SettingScreen.dart';
import 'package:deep_manage_app/View/Profile/ConfigurationScreen.dart';
import 'package:deep_manage_app/View/Subscription/SubscriptionScreen.dart';
import 'package:deep_manage_app/View/User/UpdateUserScreen.dart';
import 'package:deep_manage_app/View/AuditLog/AuditLogScreen.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';
import '../../Service/ConnectivityService.dart';
import '../NoInternet/NoInternetScreen.dart';
import 'package:deep_manage_app/View/Onboarding/OnboardingDialog.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {

  const ProfileScreen({super.key});


  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  String? _userId;
  UserModel? _cachedUser;
  bool _isLoadingUserId = true;

  @override
  void initState(){
    super.initState();
    _loadUserIdFromSharedPrefs();
  }

  Future<void> _loadUserIdFromSharedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      setState(() {
        _userId = userId;
        _isLoadingUserId = false;
      });

      // Load user data using BLoC
      if (userId != null) {
        context.read<UserBloc>().add(LoadUserById(userId));
      }
    } catch (e) {
      if (kDebugMode) print('Error loading userId: $e');
      setState(() {
        _isLoadingUserId = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserLoadedSingle && state.user.userId == _userId) {
          setState(() {
            _cachedUser = state.user;
          });
        } else if (state is UserLoaded && _userId != null) {
          final user = state.users.where((u) => u.userId == _userId).firstOrNull;
          if (user != null) {
            setState(() {
              _cachedUser = user;
            });
          } else {
            context.read<UserBloc>().add(LoadUserById(_userId!));
          }
        } else if (state is UserUpdated && _userId != null) {
          context.read<UserBloc>().add(LoadUserById(_userId!));
        }
      },
      builder: (context, state) {
        if (state is UserLoadedSingle && state.user.userId == _userId) {
          _cachedUser = state.user;
          return _buildProfileScreen(context, state.user);
        }

        if (state is UserLoaded && _userId != null) {
          final user = state.users.where((u) => u.userId == _userId).firstOrNull;
          if (user != null) {
            _cachedUser = user;
            return _buildProfileScreen(context, user);
          }
        }

        if (_cachedUser != null) {
          return _buildProfileScreen(context, _cachedUser!);
        }

        if (state is UserLoading || _isLoadingUserId) {
          return GlobalScaffold(
            title: AppLocalizations.of(context).userProfile,
            showBackButton: false,
            body: const Center(
              child: CustomCircularIndicator(),
            ),
          );
        }

        if (state is UserError) {
          final bool isConnectionErr = !ConnectivityService.isCurrentlyOnline ||
              ConnectivityService.isConnectionError(state.message);
          if (isConnectionErr) {
            ConnectivityService.setOnline(false);
          }

          return GlobalScaffold(
            title: AppLocalizations.of(context).userProfile,
            showBackButton: false,
            onRetry: () {
              if (_userId != null) {
                context.read<UserBloc>().add(LoadUserById(_userId!));
              }
            },
            body: Center(
              child: isConnectionErr
                  ? NoInternetWidget(
                      showLanguageToggle: true,
                      onRetry: () async {
                        if (_userId != null) {
                          context.read<UserBloc>().add(LoadUserById(_userId!));
                        }
                      },
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        if (_userId != null)
                          ElevatedButton(
                            onPressed: () {
                              context.read<UserBloc>().add(LoadUserById(_userId!));
                            },
                            child: Text(AppLocalizations.of(context).retry),
                          ),
                      ],
                    ),
            ),
          );
        }

        if (_userId != null && !_isLoadingUserId) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.read<UserBloc>().add(LoadUserById(_userId!));
            }
          });
        }

        return GlobalScaffold(
          title: AppLocalizations.of(context).userProfile,
          showBackButton: false,
          body: const Center(
            child: CustomCircularIndicator(),
          ),
        );
      },
    );
  }
}

Widget _buildProfileScreen(BuildContext context, UserModel user){
  return GlobalScaffold(
      title: AppLocalizations.of(context).userProfile,
      showBackButton: false,
      onRetry: () {
        context.read<UserBloc>().add(LoadUserById(user.userId));
      },
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 30,),
            Center(
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.grey.shade100,
                child: CircleAvatar(
                  radius: 52,
                  backgroundImage: const AssetImage('assets/images/user_icon.png'),
                  backgroundColor: Colors.grey.shade100,
                ),
              ),
            ),
            SizedBox(height: 16,),
            Text(user.firstName, style: AppText.SubHeadingText(),),
            Text(
              user.roles.isNotEmpty
                  ? user.roles.map((r) => _getLocalizedRoleName(r, context)).join(', ')
                  : AppLocalizations.of(context).noRolesAssigned,
              style: AppText.BodyText(),
            ),
            SizedBox(height: 16,),
            ProfileScreenCard(icon: Icons.supervised_user_circle_outlined, header: AppLocalizations.of(context).userInformation, onTap: (){
              Navigator.push(
                  context,
                  AppPageRoute(builder: (context) => UpdateUserScreen(userId: user.userId))
              );
            },),
            // ProfileScreenCard(icon: Icons.lock_clock_rounded, header: AppLocalizations.of(context).permissions, onTap: (){
            //   Navigator.push(
            //       context,
            //       AppPageRoute(builder: (context) => RolePermissionsScreen())
            //   );
            // },),
            BlocBuilder<LanguageCubit, Locale>(
              builder: (context, locale) => ProfileScreenCard(
                icon: Icons.language,
                header: locale.languageCode == 'bn' ? "ভাষা: বাংলা (English করুন)" : "Language: English (Switch to বাংলা)",
                onTap: () => context.read<LanguageCubit>().toggle(),
              ),
            ),
            ProfileScreenCard(icon: Icons.password, header: AppLocalizations.of(context).changePassword, onTap: (){
              Navigator.push(
                  context,
                  AppPageRoute(builder: (context) => ChangePasswordScreen())
              );
            },),
            // ProfileScreenCard(icon: Icons.settings, header: AppLocalizations.of(context).settings, onTap: (){
            //   Navigator.push(
            //       context,
            //       AppPageRoute(builder: (context) => SettingScreen())
            //   );
            // },),
            ProfileScreenCard(icon: Icons.tune_rounded, header: AppLocalizations.of(context).configurations, onTap: (){
              Navigator.push(
                  context,
                  AppPageRoute(builder: (context) => const ConfigurationScreen())
              );
            },),
            // Subscription card
            BlocBuilder<SubscriptionCubit, SubscriptionStatusModel>(
              builder: (context, sub) => _SubscriptionCard(
                sub: sub,
                onTap: () => Navigator.push(
                  context,
                  AppPageRoute(builder: (_) => BlocProvider.value(
                    value: context.read<SubscriptionCubit>(),
                    child: const SubscriptionScreen(),
                  )),
                ).then((_) => context.read<SubscriptionCubit>().loadStatus()),
              ),
            ),
            ProfileScreenCard(icon: Icons.history_rounded, header: AppLocalizations.of(context).activityLog, onTap: (){
              Navigator.push(
                  context,
                  AppPageRoute(builder: (context) => const AuditLogScreen())
              );
            },),
            ProfileScreenCard(
              icon: Icons.play_lesson_rounded,
              header: AppLocalizations.of(context).trainingCenter,
              onTap: () => showDialog(
                context: context,
                barrierDismissible: true,
                builder: (_) => const OnboardingDialog(),
              ),
            ),
            ProfileScreenCard(
              icon: Icons.privacy_tip_outlined, 
              header: AppLocalizations.of(context).privacyPolicy, 
              onTap: () => _launchPrivacyPolicy(context),
            ),
            ProfileScreenCard(
              icon: Icons.delete_forever_outlined, 
              header: AppLocalizations.of(context).deleteAccount,
              onTap: () => _showDeleteAccountDialog(context),
            ),
            ProfileScreenCard(icon: Icons.logout, header: AppLocalizations.of(context).logout, iconColor: color.primaryColor, onTap: (){
              _handleLogout(context);
            }),
                        FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                final info = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 20),
                  child: Text(
                    'ShopAide v${info.version} (${info.buildNumber})',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                );
              },
            ),
            SizedBox(height: 30,)
          ],
        ),
      )
  );
}

void _launchPrivacyPolicy(BuildContext context) async {
  final Uri url = Uri.parse("https://www.aloqbd.com/shopaide-privacy-policy");
  try {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).couldNotOpenPrivacyPolicy)),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotOpenPrivacyPolicy)),
      );
    }
  }
}

void _showDeleteAccountDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).requestAccountDeletion),
      content: Text(AppLocalizations.of(context).deleteAccountInstructions),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).ok),
        ),
      ],
    ),
  );
}

// Logout confirmation dialog
Future<bool> _showLogoutConfirmation(BuildContext context) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).logout),
      content: Text(AppLocalizations.of(context).areYouSureYouWantToLogout),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(AppLocalizations.of(context).logout,
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  ) ?? false;
}

// Handle logout
void _handleLogout(BuildContext context) async {
  final shouldLogout = await _showLogoutConfirmation(context);

  if (!shouldLogout || !context.mounted) return;

  // Just fire the event. AuthGate listens on AuthState and swaps this screen
  // out for the LoginScreen. Do not show a dialog or navigate from here: the
  // moment AuthLoggedOut is emitted this widget is unmounted, so any follow-up
  // work guarded by `context.mounted` would silently never run and would leave
  // the dialog stuck on top of the login screen.
  context.read<AuthBloc>().add(LogoutEvent());
}

// ── Subscription Card ──────────────────────────────────────────────────────────

String _getLocalizedRoleName(String role, BuildContext context) {
  final isBn = Localizations.localeOf(context).languageCode == 'bn';
  final normalized = role.toUpperCase().replaceAll('ROLE_', '').trim();
  if (isBn) {
    switch (normalized) {
      case 'ADMIN':
        return 'অ্যাডমিন';
      case 'SUPER_ADMIN':
        return 'সুপার অ্যাডমিন';
      case 'MANAGER':
        return 'ম্যানেজার';
      case 'CASHIER':
        return 'ক্যাশিয়ার';
      case 'STAFF':
        return 'স্টাফ';
      case 'SALESMAN':
      case 'SALES':
        return 'বিক্রয়কর্মী';
      case 'OWNER':
        return 'মালিক';
      case 'ACCOUNTANT':
        return 'হিসাবরক্ষক';
      case 'VIEWER':
        return 'দর্শক';
      default:
        return role;
    }
  }
  switch (normalized) {
    case 'ADMIN':
      return 'Admin';
    case 'SUPER_ADMIN':
      return 'Super Admin';
    case 'MANAGER':
      return 'Manager';
    case 'CASHIER':
      return 'Cashier';
    case 'STAFF':
      return 'Staff';
    case 'SALESMAN':
    case 'SALES':
      return 'Salesman';
    case 'OWNER':
      return 'Owner';
    case 'ACCOUNTANT':
      return 'Accountant';
    case 'VIEWER':
      return 'Viewer';
    default:
      return role;
  }
}

class _SubscriptionCard extends StatelessWidget {
  final SubscriptionStatusModel sub;
  final VoidCallback onTap;

  const _SubscriptionCard({required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String label = sub.isProfessional
        ? l10n.subscriptionProfessional
        : l10n.subscriptionFree;

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.highlightColor.withOpacity(0.5),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Icon(
              sub.isProfessional
                  ? Icons.workspace_premium_rounded
                  : Icons.lock_open_rounded,
              color: color.highlightColor,
              size: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: color.highlightColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.arrow_right_outlined, color: color.highlightColor),
          ],
        ),
      ),
    );
  }
}
