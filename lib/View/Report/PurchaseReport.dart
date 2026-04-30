import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportBloc.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PurchaseReport extends StatefulWidget {
  const PurchaseReport({super.key});

  @override
  State<PurchaseReport> createState() => _PurchaseReportState();
}

class _PurchaseReportState extends State<PurchaseReport> {

  @override
  void initState() {
    super.initState();
    context.read<PurchaseReportBloc>().add(FetchPurchaseReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Purchase Report")),
      body: BlocBuilder<PurchaseReportBloc, PurchaseReportState>(
        builder: (context, state) {

          if (state is PurchaseReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PurchaseReportError) {
            return Center(child: Text(state.message));
          }

          if (state is PurchaseReportLoaded) {
            final report = state.report;

            return Column(
              children: [

                // 🔹 Summary Card
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        buildRow("Total Purchases", report.totalPurchases),
                        buildRow("Total Cost", "৳ ${report.totalCost}"),
                        buildRow("Total Quantity", report.totalQuantity),
                      ],
                    ),
                  ),
                ),

                // 🔹 List
                Expanded(
                  child: ListView.builder(
                    itemCount: report.purchases.length,
                    itemBuilder: (context, index) {
                      final item = report.purchases[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(item.reference),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Supplier: ${item.supplierName}"),
                              Text("Warehouse: ${item.warehouseName}"),
                            ],
                          ),
                          trailing: Text(
                            "৳ ${item.totalCost}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red),
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget buildRow(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            value.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}