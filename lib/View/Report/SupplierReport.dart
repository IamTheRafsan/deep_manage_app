import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportBloc.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportEvent.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportState.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/Report/SupplierReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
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

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Supplier Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<SupplierReportBloc, SupplierReportState>(
        builder: (context, state) {
          if (state is SupplierReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SupplierReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is SupplierReportLoaded) {
            final reportList = state.report;
            final totalAmount = reportList.fold(
              0.0,
              (sum, item) => sum + item.subTotal,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportHeaderCard(
                    icon: Icons.local_shipping_outlined,
                    title: "Total Purchase Amount",
                    value: _money(totalAmount),
                    subtitle: "${reportList.length} items",
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Supplier Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Items",
                    value: reportList.length.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Amount",
                    value: _money(totalAmount),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Purchases"),
                  const SizedBox(height: 12),

                  if (reportList.isEmpty)
                    InfoCard(
                      icon: Icons.receipt_long_outlined,
                      title: "Purchases",
                      value: "No supplier reports found",
                    )
                  else
                    Column(
                      children: reportList.map((item) {
                        return _supplierCard(item);
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No supplier report available"));
        },
      ),
    );
  }

  Widget _supplierCard(SupplierReportModel item) {
    return ReportItemCard(
      icon: Icons.local_shipping_outlined,
      title: item.supplierName,
      subtitle: "Ref: ${item.reference}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: "Purchase Date",
          value: item.purchaseDate,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.inventory_2_outlined,
          title: "Product",
          value: item.productName,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.scale_outlined,
          title: "Quantity",
          value: item.quantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.price_change_outlined,
          title: "Price",
          value: _money(item.price),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: "SubTotal",
          value: _money(item.subTotal),
        ),
      ],
    );
  }
}
