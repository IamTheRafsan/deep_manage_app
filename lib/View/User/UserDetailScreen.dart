import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Buttons/RedButton.dart';
import '../../Component/Buttons/SecondaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Permission/PermissionGuard.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import '../../Utility/ConfirmDialog.dart';

import '../../Model/User/UserModel.dart';
import '../../Styles/Color.dart';
import 'ResetPasswordDialog.dart';
import 'UpdateUserScreen.dart';

class UserDetailScreen extends StatefulWidget {
  final String userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  /// The last user this screen managed to load.
  ///
  /// Kept because every action on this screen shares one bloc and one state:
  /// a refused reset or update emits [UserError], which carries no user, so the
  /// builder had nothing left to draw and the whole page collapsed into an error
  /// screen behind the snackbar. The refusal is worth a snackbar, not the loss
  /// of the record being worked on.
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(LoadUserById(widget.userId));
  }

  /// Collects the new password, then hands it to the bloc.
  ///
  /// The bloc is read before awaiting the dialog: this widget's context may be
  /// gone by the time it closes, and reading it afterwards is what makes
  /// "don't use BuildContext across an async gap" a real crash rather than a
  /// lint.
  Future<void> _resetPassword(String userId, String userName) async {
    final userBloc = context.read<UserBloc>();
    final newPassword = await showResetPasswordDialog(context, userName);
    if (newPassword == null) {
      return;
    }
    userBloc.add(ResetUserPassword(userId, newPassword));
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).userDetails,
      onBackPressed: () {
        final userBloc = context.read<UserBloc>();
        Navigator.of(context).pop();
        userBloc.add(LoadUser());
      },
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoadedSingle) {
            _user = state.user;
          }

          if (state is UserDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).userDeletedSuccessfully);
            context.read<UserBloc>().add(LoadUser());
            Navigator.pop(context);
          }

          if (state is UserUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).userUpdatedSuccessfully);
            context.read<UserBloc>().add(LoadUserById(widget.userId));
          }

          if (state is UserRestored) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).userRestoredSuccessfully);
            context.read<UserBloc>().add(LoadUserById(widget.userId));
          }

          if (state is UserPasswordReset) {
            SuccessSnackBar.show(context,
                message: AppLocalizations.of(context).passwordResetGiveNew);
            // Back to the detail view: UserPasswordReset carries no user, so
            // the builder below would otherwise fall through to "no user
            // information available" and the screen would appear to break.
            context.read<UserBloc>().add(LoadUserById(widget.userId));
          }

          if (state is UserError) {
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          final user = state is UserLoadedSingle ? state.user : _user;

          // Only spin before there is anything to show. Once there is, an
          // in-flight action leaves the record on screen instead of replacing
          // it with a spinner and then rebuilding it.
          if (user == null && state is UserLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (user != null) {
            return Column(
              children: [
                Expanded(
                    child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User Header Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: color.cardBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: color.primaryColor,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.badge_outlined,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          user.firstName+user.lastName,
                                          style: AppText.HeadingText()
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                          "Roles: ${user.roles}",
                                          style: AppText.BodyText()
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Personal Information Section
                      Text(AppLocalizations.of(context).personalDetails,
                          style: AppText.SubHeadingText()
                      ),
                      const SizedBox(height: 16),

                      InfoCard(
                        icon: Icons.email,
                        title: AppLocalizations.of(context).email,
                        value: user.email,
                      ),
                      const SizedBox(height: 12),

                      InfoCard(
                        icon: Icons.phone,
                        title: AppLocalizations.of(context).mobile,
                        value: user.mobile,
                      ),
                      const SizedBox(height: 12),

                      InfoCard(
                        icon: Icons.male,
                        title: AppLocalizations.of(context).gender,
                        value: user.gender,
                      ),

                      const SizedBox(height: 28),

                      // Address Information Section
                      Text(AppLocalizations.of(context).addressInformation,
                          style: AppText.SubHeadingText()
                      ),
                      const SizedBox(height: 16),

                      InfoCard(
                        icon: Icons.location_city_outlined,
                        title: AppLocalizations.of(context).address,
                        value: user.address,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: InfoCard(
                              icon: Icons.flag,
                              title: AppLocalizations.of(context).country,
                              value: user.country,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InfoCard(
                              icon: Icons.location_pin,
                              title: AppLocalizations.of(context).city,
                              value: user.city,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // User Info
                      Text(AppLocalizations.of(context).statusInformation,
                          style: AppText.SubHeadingText()
                      ),
                      const SizedBox(height: 16),

                      InfoCard(
                        icon: Icons.calendar_today_outlined,
                        title: AppLocalizations.of(context).createdDate,
                        value: "${user.created_date} at ${user.created_time}",
                      ),
                      const SizedBox(height: 12),

                      InfoCard(
                        icon: Icons.update_outlined,
                        title: AppLocalizations.of(context).lastUpdated,
                        value: "${user.updated_date} at ${user.updated_time}",
                      ),

                      const SizedBox(height: 28),

                      // // Roles Section
                      // Text(
                      //     "Roles & Permissions",
                      //     style: AppText.SubHeadingText()
                      // ),
                      // const SizedBox(height: 12),
                      // if (user.roles.isNotEmpty)
                      //   Wrap(
                      //     spacing: 8,
                      //     runSpacing: 8,
                      //     children: user.roles
                      //         .map(
                      //           (role) => Chip(
                      //         label: Text(role),
                      //         backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      //         labelStyle: AppText.BodyText().copyWith(
                      //           color: Theme.of(context).primaryColor,
                      //           fontWeight: FontWeight.w500,
                      //         ),
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(8),
                      //           side: BorderSide(
                      //             color: Theme.of(context).primaryColor.withOpacity(0.3),
                      //           ),
                      //         ),
                      //       ),
                      //     )
                      //         .toList(),
                      //   )
                      // else
                      //   Container(
                      //     padding: const EdgeInsets.all(16),
                      //     decoration: BoxDecoration(
                      //       color: Colors.grey[100],
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //     child: Text(
                      //       "No roles assigned",
                      //       style: AppText.BodyText().copyWith(
                      //         color: Colors.grey[600],
                      //       ),
                      //     ),
                      //   ),

                      //const SizedBox(height: 40),

                      // // Status Badge
                      // Container(
                      //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      //   decoration: BoxDecoration(
                      //     color: user.deleted ? Colors.red.shade100 : Colors.green.shade100,
                      //     borderRadius: BorderRadius.circular(20),
                      //   ),
                      //   child: Row(
                      //     mainAxisSize: MainAxisSize.min,
                      //     children: [
                      //       Icon(
                      //         user.deleted ? Icons.block : Icons.check_circle,
                      //         size: 16,
                      //         color: user.deleted ? Colors.red : Colors.green,
                      //       ),
                      //       const SizedBox(width: 8),
                      //       Text(
                      //         user.deleted ? "Inactive" : "Active",
                      //         style: AppText.BodyText().copyWith(
                      //           color: user.deleted ? Colors.red : Colors.green,
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),

                      const SizedBox(height: 16),
                    ],
                  ),
                )
                    ),

                CustomSafeArea(
                    child: Column(
                      children: [
                        // The only route back for a staff member who has
                        // forgotten their password — there is no self-service
                        // reset, because sending a link needs an email channel
                        // this deployment does not have yet.
                        PermissionGuard(
                          permission: 'UPDATE_USER',
                          child: SecondaryButton(
                            text: AppLocalizations.of(context).resetPassword,
                            icon: Icons.lock_reset,
                            onPressed: () => _resetPassword(user.userId,
                                '${user.firstName} ${user.lastName}'.trim()),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (user.deleted)
                          PermissionGuard(
                            permission: 'UPDATE_USER',
                            child: PrimaryButton(
                              text: AppLocalizations.of(context).restoreUser,
                              onPressed: () async {
                                final confirmed = await ConfirmDialog.showRestore(context);
                                if (confirmed && context.mounted) {
                                  context.read<UserBloc>().add(RestoreUser(user.userId));
                                }
                              },
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: PermissionGuard(
                                  permission: 'DELETE_USER',
                                  child: RedButton(
                                    text: AppLocalizations.of(context).deleteUser,
                                    onPressed: () async {
                                      final confirmed = await ConfirmDialog.show(context);
                                      if (confirmed && context.mounted) {
                                        context.read<UserBloc>().add(DeleteUser(user.userId));
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: PermissionGuard(
                                  permission: 'UPDATE_USER',
                                  child: PrimaryButton(
                                    text: AppLocalizations.of(context).updateUser,
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        AppPageRoute(
                                          builder: (context) => UpdateUserScreen(userId: user.userId),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                ),
                //const SizedBox(height: 20),
              ],
            );
          }

          if (state is UserError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).errorLoadingUser,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<UserBloc>().add(LoadUserById(widget.userId));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noUserInformationAvailable),
          );
        },
      ),
    );
  }
}