import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnBloc.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnEvent.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import 'UpdatePurchaseReturnScreen.dart';

class PurchaseReturnDetailScreen extends StatefulWidget {
  final int id;

  const PurchaseReturnDetailScreen({super.key, required this.id});

  @override
  State<PurchaseReturnDetailScreen> createState() => _PurchaseReturnDetailScreenState();
}

class _PurchaseReturnDetailScreenState extends State<PurchaseReturnDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PurchaseReturnBloc>().add(LoadPurchaseReturnById(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).purchaseReturnDetail,
      actions: [
        BlocBuilder<PurchaseReturnBloc, PurchaseReturnState>(
          builder: (context, state) {
            if (state is PurchaseReturnLoadedSingle) {
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UpdatePurchaseReturnScreen(model: state.purchaseReturn),
                        ),
                      );
                      if (mounted) {
                        context.read<PurchaseReturnBloc>().add(LoadPurchaseReturnById(widget.id));
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(context),
                  ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ],
      body: BlocConsumer<PurchaseReturnBloc, PurchaseReturnState>(
        listener: (context, state) {
          if (state is PurchaseReturnDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          if (state is PurchaseReturnLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PurchaseReturnLoadedSingle) {
            final data = state.purchaseReturn;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context).info, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                          const Divider(),
                          _buildRow("Reference", data.reference ?? "-"),
                          _buildRow("Purchase Ref", data.purchaseReference ?? "-"),
                          _buildRow("Return Date", data.returnDate ?? "-"),
                          _buildRow("Reason", data.reason ?? "-"),
                          _buildRow("Total Amount", "৳${data.totalReturnAmount?.toStringAsFixed(2) ?? '0.00'}"),
                          _buildRow("Total Qty", "${data.totalReturnQuantity?.toStringAsFixed(2) ?? '0'}"),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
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
                            itemCount: data.items.length,
                            itemBuilder: (context, index) {
                              final item = data.items[index];
                              return ListTile(
                                leading: const Icon(Icons.inventory_2),
                                title: Text(item.productName ?? "-"),
                                subtitle: Text("Code: ${item.productCode ?? '-'}\nPrice: ৳${item.price?.toStringAsFixed(2)}"),
                                trailing: Text("Qty: ${item.quantity.toStringAsFixed(2)}\nTotal: ৳${item.total?.toStringAsFixed(2)}", textAlign: TextAlign.right),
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
          } else if (state is PurchaseReturnError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteReturn),
        content: Text(AppLocalizations.of(context).areYouSureYouWantToDeleteThisPurchaseReturn),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(context).cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<PurchaseReturnBloc>().add(DeletePurchaseReturn(widget.id));
            },
            child: Text(AppLocalizations.of(context).delete),
          ),
        ],
      ),
    );
  }
}
