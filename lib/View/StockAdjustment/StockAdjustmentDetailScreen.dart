import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentBloc.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentEvent.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentState.dart';
import '../../Component/Cards/InfoCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Model/StockAdjustment/StockAdjustmentModel.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class StockAdjustmentDetailScreen extends StatefulWidget {
  final String stockAdjustmentId;

  const StockAdjustmentDetailScreen({super.key, required this.stockAdjustmentId});

  @override
  State<StockAdjustmentDetailScreen> createState() =>
      _StockAdjustmentDetailScreenState();
}

class _StockAdjustmentDetailScreenState
    extends State<StockAdjustmentDetailScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<StockAdjustmentBloc>()
        .add(LoadStockAdjustmentById(widget.stockAdjustmentId));
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).stockAdjustmentDetails,
      body: BlocBuilder<StockAdjustmentBloc, StockAdjustmentState>(
        builder: (context, state) {
          if (state is StockAdjustmentLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is StockAdjustmentLoadedSingle) {
            return _buildDetails(state.stockAdjustment);
          } else if (state is StockAdjustmentError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetails(StockAdjustmentModel adjustment) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoCard(
            icon: Icons.confirmation_number_outlined,
            title: AppLocalizations.of(context).reference,
            value: adjustment.reference,
          ),
          const SizedBox(height: 12),
          InfoCard(
            icon: Icons.tune_outlined,
            title: AppLocalizations.of(context).adjustmentType,
            value: adjustment.adjustmentType,
          ),
          const SizedBox(height: 12),
          if ((adjustment.warehouseName ?? '').isNotEmpty) ...[
            InfoCard(
              icon: Icons.warehouse_outlined,
              title: AppLocalizations.of(context).warehouse,
              value: adjustment.warehouseName!,
            ),
            const SizedBox(height: 12),
          ],
          if ((adjustment.outletName ?? '').isNotEmpty) ...[
            InfoCard(
              icon: Icons.store_outlined,
              title: AppLocalizations.of(context).outlet,
              value: adjustment.outletName!,
            ),
            const SizedBox(height: 12),
          ],
          if ((adjustment.adjustedByName ?? '').isNotEmpty) ...[
            InfoCard(
              icon: Icons.person_outline,
              title: AppLocalizations.of(context).adjustedBy,
              value: adjustment.adjustedByName!,
            ),
            const SizedBox(height: 12),
          ],
          if ((adjustment.reason ?? '').isNotEmpty) ...[
            InfoCard(
              icon: Icons.notes_outlined,
              title: AppLocalizations.of(context).reason,
              value: adjustment.reason!,
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text("Items (${adjustment.stockItems.length})",
              style: AppText.SubHeadingText()),
          const SizedBox(height: 12),
          ...adjustment.stockItems.map(_buildItemRow),
        ],
      ),
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['productName']?.toString() ?? 'Unknown Product',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color.textPrimaryColor,
                  ),
                ),
                if ((item['type']?.toString() ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    "Type: ${item['type']}",
                    style: TextStyle(fontSize: 12, color: color.textSecondaryColor),
                  ),
                ],
              ],
            ),
          ),
          Text(
            "Qty: ${item['quantity'] ?? 0}",
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: color.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
