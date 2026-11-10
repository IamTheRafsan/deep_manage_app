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
import '../../Service/AppSetup.dart';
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
                subtitle: AppLocalizations.of(context).caughtUpNotifications,
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(LoadNotifications());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: state.notifications.length,
                      itemBuilder: (context, index) =>
                          _buildNotificationCard(state.notifications[index]),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isDesktop(context) ? 2 : 2,
                        childAspectRatio: 2.5,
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
    final String? imageUrl = notification.imageUrl;
    final bool hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    final String fullImageUrl = hasImage
        ? (imageUrl.startsWith('http')
            ? imageUrl
            : '${AppSetup.baseUrl}$imageUrl')
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: unread
            ? color.primaryColor.withOpacity(0.04)
            : color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unread
              ? color.primaryColor.withOpacity(0.35)
              : color.borderColor,
          width: unread ? 1.2 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Feature Image Area (1:4 ratio)
            Expanded(
              flex: 1,
              child: hasImage
                  ? Image.network(
                      fullImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholderFeature(),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: color.primaryColor.withOpacity(0.06),
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                    )
                  : _buildPlaceholderFeature(),
            ),

            // Right Content Area (3:4 ratio)
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                              color: color.textPrimaryColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 4, left: 6),
                            decoration: const BoxDecoration(
                              color: color.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 12,
                        color: color.textSecondaryColor,
                        height: 1.35,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((notification.created_date ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 11,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${notification.created_date} ${notification.created_time ?? ''}".trim(),
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderFeature() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.primaryColor.withOpacity(0.18),
            color.primaryColor.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.campaign_outlined,
          color: color.primaryColor,
          size: 28,
        ),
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
