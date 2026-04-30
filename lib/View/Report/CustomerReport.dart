import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportBloc.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerReport extends StatefulWidget {
  const CustomerReport({super.key});

  @override
  State<CustomerReport> createState() => _CustomerReportState();
}

class _CustomerReportState extends State<CustomerReport> {
  @override
  void initState() {
    super.initState();
    context.read<CustomerReportBloc>().add(FetchCustomerReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Customer Report")),
      body: BlocBuilder<CustomerReportBloc, CustomerReportState>(
        builder: (context, state) {
          if (state is CustomerReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CustomerReportError) {
            return Center(child: Text(state.message));
          }

          if (state is CustomerReportLoaded) {
            final reportList = state.report;

            if (reportList.isEmpty) {
              return const Center(child: Text("No customer reports found."));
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
                              item.saleDate,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const Divider(),
                        buildRow("Customer:", item.customerName),
                        buildRow("Outlet:", item.outletName),
                        buildRow("Payment Type:", item.paymentTypeName),
                        buildRow("Total Amount:", "৳ ${item.totalAmount}", isBold: true, valueColor: Colors.red),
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
