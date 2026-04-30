import 'package:deep_manage_app/Bloc/SaleReport/SaleReportBloc.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportEvent.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaleReport extends StatefulWidget {
  const SaleReport({super.key});

  @override
  State<SaleReport> createState() => _SaleReportState();
}

class _SaleReportState extends State<SaleReport> {

  @override
  void initState() {
    super.initState();
    context.read<SaleReportBloc>().add(FetchSaleReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sale Report")),
      body: BlocBuilder<SaleReportBloc, SaleReportState>(
        builder: (context, state) {

          if (state is SaleReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SaleReportError) {
            return Center(child: Text(state.message));
          }

          if (state is SaleReportLoaded) {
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
                        buildRow("Total Sales", report.totalSales),
                        buildRow("Total Amount", "৳ ${report.totalAmount}"),
                        buildRow("Total Quantity", report.totalQuantity),
                      ],
                    ),
                  ),
                ),

                // 🔹 List
                Expanded(
                  child: ListView.builder(
                    itemCount: report.sales.length,
                    itemBuilder: (context, index) {
                      final item = report.sales[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(item.reference),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Customer: ${item.customerName}"),
                              Text("Outlet: ${item.outletName}"),
                            ],
                          ),
                          trailing: Text(
                            "৳ ${item.totalAmount}",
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
