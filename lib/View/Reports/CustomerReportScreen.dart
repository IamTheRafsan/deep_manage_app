import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportBloc.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportFilterCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/customerReport/CustomerReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
// import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerReport extends StatefulWidget {
  const CustomerReport({super.key});

  @override
  State<CustomerReport> createState() => _CustomerReportState();
}

class _CustomerReportState extends State<CustomerReport> {
  String selectedFilter = "ALL";

  final TextEditingController customerIdController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CustomerReportBloc>().add(LoadCustomerReport());
  }

  @override
  void dispose() {
    customerIdController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  void _loadReport() {
    if (selectedFilter == "ALL") {
      context.read<CustomerReportBloc>().add(LoadCustomerReport());
      return;
    }

    if (selectedFilter == "BY_CUSTOMER") {
      final customerId = customerIdController.text.trim();
      if (customerId.isEmpty) return;

      context.read<CustomerReportBloc>().add(
        LoadCustomerReportByCustomer(customerId: customerId),
      );
      return;
    }

    if (selectedFilter == "BY_DATE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();

      if (startDate.isEmpty || endDate.isEmpty) return;

      context.read<CustomerReportBloc>().add(
        LoadCustomerReportByDate(startDate: startDate, endDate: endDate),
      );
      return;
    }

    if (selectedFilter == "BY_CUSTOMER_DATE") {
      final customerId = customerIdController.text.trim();
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();

      if (customerId.isEmpty || startDate.isEmpty || endDate.isEmpty) return;

      context.read<CustomerReportBloc>().add(
        LoadCustomerReportByCustomerAndDate(
          customerId: customerId,
          startDate: startDate,
          endDate: endDate,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Customer Reports",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<CustomerReportBloc, CustomerReportState>(
        builder: (context, state) {
          if (state is CustomerReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CustomerReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is CustomerReportLoaded) {
            final reportList = state.report;
            final totalAmount = reportList.fold(
              0.0,
              (sum, item) => sum + item.totalAmount,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerCard(
                    totalAmount: totalAmount,
                    totalSales: reportList.length,
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Filter Reports"),
                  const SizedBox(height: 12),

                  _filterCard(),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Sales Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Sales",
                    value: reportList.length.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Amount",
                    value: _money(totalAmount),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Sales"),
                  const SizedBox(height: 12),

                  if (reportList.isEmpty)
                    InfoCard(
                      icon: Icons.receipt_long_outlined,
                      title: "Sales",
                      value: "No customer reports found",
                    )
                  else
                    Column(
                      children: reportList.map((item) {
                        return _saleCard(item);
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No customer report available"));
        },
      ),
    );
  }

  Widget _filterCard() {
    return ReportFilterCard(
      selectedValue: selectedFilter,
      items: const [
        DropdownMenuItem(value: "ALL", child: Text("All Sales")),
        DropdownMenuItem(value: "BY_CUSTOMER", child: Text("By Customer")),
        DropdownMenuItem(value: "BY_DATE", child: Text("By Date Range")),
        DropdownMenuItem(
          value: "BY_CUSTOMER_DATE",
          child: Text("By Customer + Date"),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          selectedFilter = value;
        });
      },
      fields: [
        if (selectedFilter == "BY_CUSTOMER" ||
            selectedFilter == "BY_CUSTOMER_DATE")
          TextFormField(
            controller: customerIdController,
            decoration: const InputDecoration(
              labelText: "Customer ID",
              border: OutlineInputBorder(),
            ),
          ),
        if (selectedFilter == "BY_DATE" ||
            selectedFilter == "BY_CUSTOMER_DATE") ...[
          if (selectedFilter == "BY_CUSTOMER" ||
              selectedFilter == "BY_CUSTOMER_DATE")
            const SizedBox(height: 12),
          TextFormField(
            controller: startDateController,
            decoration: const InputDecoration(
              labelText: "Start Date",
              hintText: "YYYY-MM-DD",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: endDateController,
            decoration: const InputDecoration(
              labelText: "End Date",
              hintText: "YYYY-MM-DD",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
      onApply: _loadReport,
    );
  }

  Widget _headerCard({required double totalAmount, required int totalSales}) {
    return ReportHeaderCard(
      icon: Icons.receipt_long_outlined,
      title: "Total Sales Amount",
      value: _money(totalAmount),
      subtitle: "$totalSales sales",
    );
  }

  Widget _saleCard(CustomerReportModel item) {
    return ReportItemCard(
      icon: Icons.person_outline,
      title: item.customerName,
      subtitle: "Ref: ${item.reference}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: "Sale Date",
          value: item.saleDate,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.store_outlined,
          title: "Outlet",
          value: item.outletName,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.credit_card_outlined,
          title: "Payment Type",
          value: item.paymentTypeName,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: "Total Amount",
          value: _money(item.totalAmount),
        ),
      ],
    );
  }
}
