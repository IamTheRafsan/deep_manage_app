import 'package:deep_manage_app/Bloc/SaleReport/SaleReportBloc.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportEvent.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportState.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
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

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Sale Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<SaleReportBloc, SaleReportState>(
        builder: (context, state) {
          if (state is SaleReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SaleReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is SaleReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportHeaderCard(
                    icon: Icons.shopping_cart_outlined,
                    title: "Total Sales Amount",
                    value: _money(report.totalAmount),
                    subtitle: "${report.totalSales} sales",
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Sales Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Sales",
                    value: report.totalSales.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Amount",
                    value: _money(report.totalAmount),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.scale_outlined,
                    title: "Total Quantity",
                    value: report.totalQuantity.toStringAsFixed(2),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Sales"),
                  const SizedBox(height: 12),

                  if (report.sales.isEmpty)
                    InfoCard(
                      icon: Icons.shopping_cart_outlined,
                      title: "Sales",
                      value: "No sales found",
                    )
                  else
                    Column(
                      children: report.sales.map((item) {
                        return _saleCard(item);
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No sale report available"));
        },
      ),
    );
  }

  Widget _saleCard(SaleReportItem item) {
    return ReportItemCard(
      icon: Icons.shopping_cart_outlined,
      title: item.reference,
      subtitle: "Customer: ${item.customerName}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.store_outlined,
          title: "Outlet",
          value: item.outletName,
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
