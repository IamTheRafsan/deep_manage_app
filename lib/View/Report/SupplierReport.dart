import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportBloc.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportEvent.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SupplierReport extends StatefulWidget {
  const SupplierReport({super.key});

  @override
  State<SupplierReport> createState() => _SupplierReportState();
}

class _SupplierReportState extends State<SupplierReport> {
  @override
  void initState() {
    super.initState();
    context.read<SupplierReportBloc>().add(FetchSupplierReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Supplier Report")),
      body: BlocBuilder<SupplierReportBloc, SupplierReportState>(
        builder: (context, state) {
          if (state is SupplierReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SupplierReportError) {
            return Center(child: Text(state.message));
          }

          if (state is SupplierReportLoaded) {
            final reportList = state.report;

            if (reportList.isEmpty) {
              return const Center(child: Text("No supplier reports found."));
            }

            return ListView.builder(
              itemCount: reportList.length,
              itemBuilder: (context, index) {
                final item = reportList[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.reference,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              item.purchaseDate,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const Divider(),
                        buildRow("Supplier:", item.supplierName),
                        buildRow("Product:", item.productName),
                        buildRow("Quantity:", item.quantity.toString()),
                        buildRow("Price:", "৳ ${item.price}"),
                        buildRow("SubTotal:", "৳ ${item.subTotal}", isBold: true, valueColor: Colors.red),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget buildRow(String title, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
