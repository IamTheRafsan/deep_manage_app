import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportEvent.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseReport extends StatefulWidget {
  const ExpenseReport({super.key});

  @override
  State<ExpenseReport> createState() => _ExpenseReportState();
}

class _ExpenseReportState extends State<ExpenseReport> {
  @override
  void initState() {
    super.initState();
    context.read<ExpenseReportBloc>().add(FetchExpenseReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Expense Report")),
      body: BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
        builder: (context, state) {
          if (state is ExpenseReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ExpenseReportError) {
            return Center(child: Text(state.message));
          }

          if (state is ExpenseReportLoaded) {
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
                        buildRow("Total Expenses", report.totalExpenses.toString()),
                        buildRow("Total Amount", "৳ ${report.totalAmount}", isBold: true, valueColor: Colors.red),
                      ],
                    ),
                  ),
                ),

                // 🔹 List
                Expanded(
                  child: report.expenses.isEmpty
                      ? const Center(child: Text("No expenses found."))
                      : ListView.builder(
                          itemCount: report.expenses.length,
                          itemBuilder: (context, index) {
                            final item = report.expenses[index];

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
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          item.createdDate,
                                          style: const TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                    const Divider(),
                                    buildRow("Category:", item.categoryName),
                                    buildRow("Status:", item.status),
                                    buildRow("Payment Type:", item.paymentTypeName),
                                    buildRow("Warehouse:", item.warehouseName),
                                    buildRow("Outlet:", item.outletName),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.description,
                                      style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        const Text("Amount: ", style: TextStyle(fontWeight: FontWeight.w500)),
                                        Text(
                                          "৳ ${item.amount}",
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                                        ),
                                      ],
                                    ),
                                  ],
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

  Widget buildRow(String title, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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
