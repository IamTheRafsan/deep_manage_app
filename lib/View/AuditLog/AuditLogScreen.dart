import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/AuditLog/AuditLogBloc.dart';
import '../../Bloc/AuditLog/AuditLogEvent.dart';
import '../../Bloc/AuditLog/AuditLogState.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/AuditLog/AuditLogModel.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<AuditLogBloc>().add(const LoadAuditLogs());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      context.read<AuditLogBloc>().add(const LoadMoreAuditLogs());
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).activityLog,
      showBackButton: true,
      body: BlocBuilder<AuditLogBloc, AuditLogState>(
        builder: (context, state) {
          if (state is AuditLogLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is AuditLogError) {
            return _buildEmptyState(
              context,
              icon: Icons.error_outline,
              title: AppLocalizations.of(context).couldnTLoadActivityLog,
              subtitle: state.message,
            );
          }

          if (state is AuditLogLoaded) {
            if (state.logs.isEmpty) {
              return _buildEmptyState(
                context,
                icon: Icons.history_outlined,
                title: AppLocalizations.of(context).noActivity,
                subtitle: "You're all caught up!\nNew activities will appear here",
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<AuditLogBloc>().add(const LoadAuditLogs());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: state.logs.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == state.logs.length) {
                          return const Center(child: CustomCircularIndicator());
                        }
                        return _buildAuditLogCard(state.logs[index]);
                      },
                    )
                  : GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isDesktop(context) ? 2 : 2,
                        childAspectRatio: 4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: state.logs.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == state.logs.length) {
                          return const Center(child: CustomCircularIndicator());
                        }
                        return _buildAuditLogCard(state.logs[index]);
                      },
                    ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAuditLogCard(AuditLogModel log) {
    IconData iconData = Icons.history_rounded;
    Color iconColor = Colors.grey;
    Color bgColor = Colors.grey.withOpacity(0.12);

    if (log.entityType == 'PRODUCT_STOCK') {
      if (log.action == 'SALE') {
        iconData = Icons.point_of_sale_rounded;
        iconColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.12);
      } else if (log.action == 'PURCHASE') {
        iconData = Icons.shopping_bag_rounded;
        iconColor = Colors.blue;
        bgColor = Colors.blue.withOpacity(0.12);
      } else if (log.action == 'POSITIVE_ADJUSTMENT' || log.action == 'NEGATIVE_ADJUSTMENT') {
        iconData = Icons.inventory_rounded;
        iconColor = Colors.orange;
        bgColor = Colors.orange.withOpacity(0.12);
      } else if (log.action == 'DELETE') {
        iconData = Icons.delete_outline_rounded;
        iconColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.12);
      }
    } else {
      if (log.action == 'CREATE') {
        iconData = Icons.add_circle_outline_rounded;
        iconColor = Colors.blue;
        bgColor = Colors.blue.withOpacity(0.12);
      } else if (log.action == 'UPDATE') {
        iconData = Icons.edit_rounded;
        iconColor = Colors.orange;
        bgColor = Colors.orange.withOpacity(0.12);
      } else if (log.action == 'DELETE') {
        iconData = Icons.delete_outline_rounded;
        iconColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.12);
      }
    }

    String subtitleText = "";
    if (log.oldValue != null && log.newValue != null) {
      subtitleText = "${log.oldValue} → ${log.newValue}";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              iconData,
              color: iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${log.entityType} · ${log.action}",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color.textPrimaryColor,
                  ),
                ),
                if (subtitleText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitleText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: color.textSecondaryColor,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  "${log.createdDate} ${log.createdTime} • User: ${log.userId}".trim(),
                  style: TextStyle(
                    fontSize: 11,
                    color: color.neutralColor,
                  ),
                ),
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
                        context.read<AuditLogBloc>().add(const LoadAuditLogs());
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
