import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';
import 'package:deep_manage_app/Component/Cards/ProfileScreenCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/View/Profile/ChangePasswordScreen.dart';
import 'package:deep_manage_app/View/Profile/RolePermissionsScreen.dart';
import 'package:deep_manage_app/View/Profile/SettingScreen.dart';
import 'package:deep_manage_app/View/User/UpdateUserScreen.dart';
import 'package:deep_manage_app/View/AuditLog/AuditLogScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Bloc/Language/LanguageCubit.dart';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthEvent.dart';

class ProfileScreen extends StatefulWidget {

  const ProfileScreen({super.key});


  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  String? _userId;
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
      print('Error loading userId: $e');
      setState(() {
        _isLoadingUserId = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserUpdated && _userId != null) {
          context.read<UserBloc>().add(LoadUserById(_userId!));
        }
      },
      builder: (context, state) {
        if (state is UserLoading) {
          return const Scaffold(
            body: Center(
              child: CustomCircularIndicator(),
            ),
          );
        }

        if (state is UserLoadedSingle) {
          final user = state.user;
          return _buildProfileScreen(context, user);
        }

        if (state is UserUpdated) {
          if (_userId != null) {
            context.read<UserBloc>().add(LoadUserById(_userId!));
          }
          return const Scaffold(
            body: Center(
              child: CustomCircularIndicator(),
            ),
          );
        }

        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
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
              user.roles.isNotEmpty ? user.roles.join(', ') : 'No roles assigned',
              style: AppText.BodyText(),
            ),
            SizedBox(height: 16,),
            ProfileScreenCard(icon: Icons.edit, header: "Edit Profile", onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UpdateUserScreen(userId: user.userId))
              );
            },),
            ProfileScreenCard(icon: Icons.lock_clock_rounded, header: "Permissions", onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RolePermissionsScreen())
              );
            },),
            ProfileScreenCard(icon: Icons.password, header: "Change Password", onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChangePasswordScreen())
              );
            },),
            ProfileScreenCard(icon: Icons.settings, header: "Settings", onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SettingScreen())
              );
            },),
            ProfileScreenCard(icon: Icons.history_rounded, header: "Activity Log", onTap: (){
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AuditLogScreen())
              );
            },),
            BlocBuilder<LanguageCubit, Locale>(
              builder: (context, locale) => ProfileScreenCard(
                icon: Icons.language,
                header: locale.languageCode == 'en' ? "ভাষা: বাংলা" : "Language: English",
                onTap: () => context.read<LanguageCubit>().toggle(),
              ),
            ),
            ProfileScreenCard(icon: Icons.logout, header: "Logout", iconColor: Colors.red, onTap: (){
              _handleLogout(context);
            }),
            SizedBox(height: 30,)
          ],
        ),
      )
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
