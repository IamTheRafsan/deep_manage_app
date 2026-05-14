import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/SupplierReport/SupplierReportBloc.dart';
import '../../Bloc/SupplierReport/SupplierReportEvent.dart';
import '../../Bloc/SupplierReport/SupplierReportState.dart';
import '../../Model/SupplierReport/SupplierReportModel.dart';

class SupplierReportScreen extends StatefulWidget {
  const SupplierReportScreen({super.key});

  @override
  State<SupplierReportScreen> createState() => _SupplierReportScreenState();
}

class _SupplierReportScreenState extends State<SupplierReportScreen> {
  final TextEditingController _supplierIdController = TextEditingController();
  final TextEditingController _productIdController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  String _selectedReportType = "Summary";

  final List<String> _reportTypes = [
    "Summary",
    "Details",
  ];

  @override
  void initState() {
    super.initState();
    context.read<SupplierReportBloc>().add(
      LoadSupplierReportSummary(),
    );
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  void _loadReport() {
    final supplierId = _supplierIdController.text.trim();
    final productIdText = _productIdController.text.trim();
    final startDate = _startDateController.text.trim();
    final endDate = _endDateController.text.trim();

    int? productId;

    if (productIdText.isNotEmpty) {
      productId = int.tryParse(productIdText);

      if (productId == null) {
        _showMessage("Please enter a valid product ID");
        return;
      }
    }

    final String? finalSupplierId = supplierId.isEmpty ? null : supplierId;
    final String? finalStartDate = startDate.isEmpty ? null : startDate;
    final String? finalEndDate = endDate.isEmpty ? null : endDate;

    if ((finalStartDate == null && finalEndDate != null) ||
        (finalStartDate != null && finalEndDate == null)) {
      _showMessage("Please enter both start date and end date");
      return;
    }

    if (_selectedReportType == "Summary") {
      context.read<SupplierReportBloc>().add(
        LoadSupplierReportSummary(
          supplierId: finalSupplierId,
          productId: productId,
          startDate: finalStartDate,
          endDate: finalEndDate,
        ),
      );
    } else {
      context.read<SupplierReportBloc>().add(
        LoadSupplierReportDetails(
          supplierId: finalSupplierId,
          productId: productId,
          startDate: finalStartDate,
          endDate: finalEndDate,
        ),
      );
    }
  }

  void _clearFilter() {
    _supplierIdController.clear();
    _productIdController.clear();
    _startDateController.clear();
    _endDateController.clear();

    setState(() {
      _selectedReportType = "Summary";
    });

    context.read<SupplierReportBloc>().add(
      LoadSupplierReportSummary(),
    );
  }

  void _onReportTypeChanged(String? value) {
    if (value == null) return;

    setState(() {
      _selectedReportType = value;
    });

    if (value == "Summary") {
      context.read<SupplierReportBloc>().add(
        LoadSupplierReportSummary(),
      );
    } else {
      context.read<SupplierReportBloc>().add(
        LoadSupplierReportDetails(),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double _detailsTotalAmount(List<SupplierReportDetailsModel> details) {
    double total = 0.0;

    for (final item in details) {
      total += item.subTotal;
    }

    return total;
  }

  double _detailsTotalQuantity(List<SupplierReportDetailsModel> details) {
    double total = 0.0;

    for (final item in details) {
      total += item.quantity;
    }

    return total;
  }

  double _summaryTotalAmount(List<SupplierReportSummaryModel> summary) {
    double total = 0.0;

    for (final item in summary) {
      total += item.totalAmount;
    }

    return total;
  }

  double _summaryTotalQuantity(List<SupplierReportSummaryModel> summary) {
    double total = 0.0;

    for (final item in summary) {
      total += item.totalQuantity;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Supplier Reports",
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
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  state.message,
                  style: AppText.BodyText(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state is SupplierReportSummaryLoaded) {
            return _summaryBody(state.summary);
          }

          if (state is SupplierReportDetailsLoaded) {
            return _detailsBody(state.details);
          }

          return const Center(
            child: Text("No supplier report available"),
          );
        },
      ),
    );
  }

  Widget _summaryBody(List<SupplierReportSummaryModel> summary) {
    final totalAmount = _summaryTotalAmount(summary);
    final totalQuantity = _summaryTotalQuantity(summary);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filterCard(),

          const SizedBox(height: 24),

          ReportHeaderCard(
            icon: Icons.groups_outlined,
            title: "Supplier Summary",
            value: _money(totalAmount),
            borderColor: Colors.green,
            iconBackgroundColor: Colors.green,
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Summary"),
          const SizedBox(height: 16),

          InfoCard(
            icon: Icons.receipt_long_outlined,
            title: "Total Rows",
            value: summary.length.toString(),
          ),
          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.shopping_cart_outlined,
            title: "Total Quantity",
            value: totalQuantity.toStringAsFixed(2),
          ),
          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.attach_money_outlined,
            title: "Total Amount",
            value: _money(totalAmount),
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Supplier Product Summary"),
          const SizedBox(height: 16),

          if (summary.isEmpty)
            InfoCard(
              icon: Icons.info_outline,
              title: "Supplier Summary",
              value: "No data found",
            )
          else
            Column(
              children: summary.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _summaryCard(item),
                );
              }).toList(),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _detailsBody(List<SupplierReportDetailsModel> details) {
    final totalAmount = _detailsTotalAmount(details);
    final totalQuantity = _detailsTotalQuantity(details);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filterCard(),

          const SizedBox(height: 24),

          ReportHeaderCard(
            icon: Icons.receipt_long_outlined,
            title: "Supplier Details",
            value: _money(totalAmount),
            borderColor: Colors.blue,
            iconBackgroundColor: Colors.blue,
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Details Summary"),
          const SizedBox(height: 16),

          InfoCard(
            icon: Icons.list_alt_outlined,
            title: "Total Items",
            value: details.length.toString(),
          ),
          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.shopping_cart_outlined,
            title: "Total Quantity",
            value: totalQuantity.toStringAsFixed(2),
          ),
          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.attach_money_outlined,
            title: "Total Amount",
            value: _money(totalAmount),
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Purchase Details"),
          const SizedBox(height: 16),

          if (details.isEmpty)
            InfoCard(
              icon: Icons.info_outline,
              title: "Purchase Details",
              value: "No data found",
            )
          else
            Column(
              children: details.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _detailsCard(item),
                );
              }).toList(),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Filter Reports", style: AppText.SubHeadingText()),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedReportType,
            decoration: InputDecoration(
              labelText: "Reports Type",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: _reportTypes.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: _onReportTypeChanged,
          ),

          const SizedBox(height: 16),

          TextInputField(
            controller: _supplierIdController,
            label: "Supplier ID",
            hintText: "Optional supplier id",
          ),
          const SizedBox(height: 12),

          TextInputField(
            controller: _productIdController,
            label: "Product ID",
            hintText: "Optional product id",
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),

          TextInputField(
            controller: _startDateController,
            label: "Start Date",
            hintText: "YYYY-MM-DD",
          ),
          const SizedBox(height: 12),

          TextInputField(
            controller: _endDateController,
            label: "End Date",
            hintText: "YYYY-MM-DD",
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: "Apply Filter",
                  onPressed: _loadReport,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _clearFilter,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text("Clear"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(SupplierReportSummaryModel item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                child: Icon(Icons.inventory_2_outlined),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName ?? "-",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.supplierName ?? "-",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _money(item.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Qty: ${item.totalQuantity.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          _smallInfoBox(
            leftTitle: "Supplier ID",
            leftValue: item.supplierId ?? "-",
            rightTitle: "Product ID",
            rightValue: item.productId?.toString() ?? "-",
          ),
        ],
      ),
    );
  }

  Widget _detailsCard(SupplierReportDetailsModel item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          item.reference ?? "Purchase #${item.purchaseId}",
          style: AppText.SubHeadingText(),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            "${item.purchaseDate ?? "-"} • ${item.supplierName ?? "-"}",
            style: AppText.BodyText(),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _money(item.subTotal),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Qty: ${item.quantity.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        children: [
          _detailsInfoSection(item),
        ],
      ),
    );
  }

  Widget _detailsInfoSection(SupplierReportDetailsModel item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _infoRow("Purchase ID", item.purchaseId.toString()),
          _infoRow("Reference", item.reference ?? "-"),
          _infoRow("Purchase Date", item.purchaseDate ?? "-"),
          _infoRow("Supplier", item.supplierName ?? "-"),
          _infoRow("Supplier ID", item.supplierId ?? "-"),
          _infoRow("Product", item.productName ?? "-"),
          _infoRow("Product ID", item.productId?.toString() ?? "-"),
          _infoRow("Price", _money(item.price)),
          _infoRow("Quantity", item.quantity.toStringAsFixed(2)),
          _infoRow("Subtotal", _money(item.subTotal)),
        ],
      ),
    );
  }

  Widget _smallInfoBox({
    required String leftTitle,
    required String leftValue,
    required String rightTitle,
    required String rightValue,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _miniInfo(leftTitle, leftValue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _miniInfo(rightTitle, rightValue),
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _supplierIdController.dispose();
    _productIdController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }
}