import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Notification/NotificationBloc.dart';
import '../../Bloc/Notification/NotificationEvent.dart';
import '../../Bloc/Notification/NotificationState.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/Notification/NotificationModel.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(LoadNotifications());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).notifications,
      showBackButton: false,
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is NotificationError) {
            return _buildEmptyState(
              context,
              icon: Icons.error_outline,
              title: AppLocalizations.of(context).couldnTLoadNotifications,
              subtitle: AppLocalizations.of(context).pleaseCheckYourConnectionAndTryAgain,
            );
          }

          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) {
              return _buildEmptyState(
                context,
                icon: Icons.notifications_none_outlined,
                title: AppLocalizations.of(context).noNotifications,
                subtitle: "You're all caught up!\nNew notifications will appear here",
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(LoadNotifications());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.notifications.length,
                      itemBuilder: (context, index) =>
                          _buildNotificationCard(state.notifications[index]),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isDesktop(context) ? 2 : 2,
                        childAspectRatio: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: state.notifications.length,
                      itemBuilder: (context, index) =>
                          _buildNotificationCard(state.notifications[index]),
                    ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    final bool unread = !notification.readStatus;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unread
            ? color.primaryColor.withOpacity(0.06)
            : color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.primaryColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              unread ? Icons.notifications_active_outlined : Icons.notifications_none_outlined,
              color: color.primaryColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                          color: color.textPrimaryColor,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 6, left: 8),
                        decoration: const BoxDecoration(
                          color: color.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: TextStyle(
                    fontSize: 13,
                    color: color.textSecondaryColor,
                  ),
                ),
                if ((notification.created_date ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    "${notification.created_date} ${notification.created_time ?? ''}".trim(),
                    style: TextStyle(
                      fontSize: 11,
                      color: color.neutralColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: color.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 64, color: color.primaryColor),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: AppText.HeadingText().copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: AppText.BodyText().copyWith(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 32),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<NotificationBloc>().add(LoadNotifications());
                      },
                      icon: const Icon(Icons.refresh_outlined, size: 18),
                      label: Text(AppLocalizations.of(context).checkForUpdates),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: color.primaryColor,
                        side: BorderSide(color: color.primaryColor.withOpacity(0.5)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
