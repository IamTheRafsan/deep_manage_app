import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockTransfer/StockTransferBloc.dart';
import '../../Bloc/StockTransfer/StockTransferEvent.dart';
import '../../Bloc/StockTransfer/StockTransferState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class StockTransferDetailScreen extends StatefulWidget {
  final int? stockTransferId;

  const StockTransferDetailScreen({super.key, this.stockTransferId});

  @override
  State<StockTransferDetailScreen> createState() => _StockTransferDetailScreenState();
}

class _StockTransferDetailScreenState extends State<StockTransferDetailScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.stockTransferId != null) {
      context.read<StockTransferBloc>().add(LoadStockTransferById(widget.stockTransferId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).stockTransferDetail,
      body: BlocBuilder<StockTransferBloc, StockTransferState>(
        builder: (context, state) {
          if (state is StockTransferLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is StockTransferDetailLoaded) {
            final transfer = state.stockTransfer;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context).transferInformation, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(),
                          const SizedBox(height: 8),
                          _buildInfoRow("Reference", transfer.reference ?? "-"),
                          _buildInfoRow("Date", transfer.transferDate ?? "-"),
                          _buildInfoRow("From Warehouse", transfer.fromWarehouseName ?? "-"),
                          _buildInfoRow("To Outlet", transfer.toOutletName ?? "-"),
                          _buildInfoRow("Reason", transfer.reason ?? "-"),
                          _buildInfoRow("Transferred By", transfer.transferredByName ?? "-"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context).items, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: transfer.items.length,
                            itemBuilder: (context, index) {
                              final item = transfer.items[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                  child: Icon(Icons.inventory_2, color: Theme.of(context).primaryColor),
                                ),
                                title: Text(item.productName ?? "Unknown Product"),
                                subtitle: Text("${AppLocalizations.of(context).lblCode}: ${item.productCode ?? '-'}"),
                                trailing: Text(
                                  "${AppLocalizations.of(context).lblQty}: ${item.quantity.toStringAsFixed(2)}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (state is StockTransferError) {
            return Center(child: Text(state.message, style: const TextStyle(color: color.danger)));
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: color.textMuted))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
