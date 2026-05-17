import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportBloc.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportEvent.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportState.dart';

import 'package:deep_manage_app/Bloc/Product/ProductBloc.dart';
import 'package:deep_manage_app/Bloc/Product/ProductEvent.dart';
import 'package:deep_manage_app/Bloc/Product/ProductState.dart';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';

import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/SupplierReport/SupplierReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';

class SupplierReportScreen extends StatefulWidget {
  const SupplierReportScreen({super.key});

  @override
  State<SupplierReportScreen> createState() => _SupplierReportScreenState();
}

class _SupplierReportScreenState extends State<SupplierReportScreen> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  String selectedReportType = "Summary";
  String? selectedSupplierId;
  int? selectedProductId;

  final List<String> reportTypes = const ["Summary", "Details"];

  @override
  void initState() {
    super.initState();

    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(reportType: selectedReportType),
    );

    context.read<UserBloc>().add(LoadUser());
    context.read<ProductBloc>().add(LoadProduct());
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  String? _textOrNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _loadReport() {
    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(
        reportType: selectedReportType,
        supplierId: selectedSupplierId,
        productId: selectedProductId,
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedReportType = "Summary";
      selectedSupplierId = null;
      selectedProductId = null;
    });

    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(reportType: selectedReportType),
    );
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );

    if (pickedDate == null) return;

    controller.text =
    "${pickedDate.year.toString().padLeft(4, '0')}-"
        "${pickedDate.month.toString().padLeft(2, '0')}-"
        "${pickedDate.day.toString().padLeft(2, '0')}";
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
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<SupplierReportBloc, SupplierReportState>(
        builder: (context, state) {
          if (state is SupplierReportLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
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

          return Center(
            child: Text(
              "No supplier report available",
              style: AppText.BodyText(),
            ),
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
          ReportHeaderCard(
            icon: Icons.groups_outlined,
            title: "Supplier Summary",
            value: _money(totalAmount),
            subtitle: "${summary.length} rows",
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Filter Reports"),
          const SizedBox(height: 12),
          _filterCard(),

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
          const SizedBox(height: 12),

          if (summary.isEmpty)
            const InfoCard(
              icon: Icons.info_outline,
              title: "Supplier Summary",
              value: "No data found",
            )
          else
            Column(
              children: summary.map((item) => _summaryCard(item)).toList(),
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
          ReportHeaderCard(
            icon: Icons.receipt_long_outlined,
            title: "Supplier Details",
            value: _money(totalAmount),
            subtitle: "${details.length} items",
          ),

          const SizedBox(height: 28),

          const ReportSectionTitle(title: "Filter Reports"),
          const SizedBox(height: 12),
          _filterCard(),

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
          const SizedBox(height: 12),

          if (details.isEmpty)
            const InfoCard(
              icon: Icons.info_outline,
              title: "Purchase Details",
              value: "No data found",
            )
          else
            Column(
              children: details.map((item) => _detailsCard(item)).toList(),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          DropDownInputField<String>(
            value: selectedReportType,
            label: "Report Type",
            hintText: "Select report type",
            items: reportTypes.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedReportType = value;
              });

              _loadReport();
            },
          ),
          const SizedBox(height: 12),

          _supplierDropdown(),
          const SizedBox(height: 12),

          _productDropdown(),
          const SizedBox(height: 12),

          TextInputField(
            controller: startDateController,
            label: "Start Date",
            hintText: "YYYY-MM-DD",
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(startDateController),
          ),
          const SizedBox(height: 12),

          TextInputField(
            controller: endDateController,
            label: "End Date",
            hintText: "YYYY-MM-DD",
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(endDateController),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: "Clear",
                  icon: Icons.clear_outlined,
                  onPressed: _clearFilters,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  text: "Apply",
                  icon: Icons.filter_alt_outlined,
                  onPressed: _loadReport,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _supplierDropdown() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedSupplierId,
            label: "Supplier",
            hintText: "Select supplier",
            items: state.users.map<DropdownMenuItem<String>>((supplier) {
              return DropdownMenuItem<String>(
                value: supplier.userId,
                child: Text("${supplier.firstName} ${supplier.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedSupplierId = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedSupplierId,
          label: "Supplier",
          hintText: "No supplier found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _productDropdown() {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is ProductLoaded) {
          return DropDownInputField<int>(
            value: selectedProductId,
            label: "Product",
            hintText: "Select product",
            items: state.products.map<DropdownMenuItem<int>>((product) {
              return DropdownMenuItem<int>(
                value: int.parse(product.id.toString()),
                child: Text(product.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedProductId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedProductId,
          label: "Product",
          hintText: "No product found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _summaryCard(SupplierReportSummaryModel item) {
    return ReportItemCard(
      icon: Icons.inventory_2_outlined,
      title: item.productName ?? "-",
      subtitle: "Supplier: ${item.supplierName ?? '-'}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.person_outline,
          title: "Supplier ID",
          value: item.supplierId ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.inventory_2_outlined,
          title: "Product ID",
          value: item.productId?.toString() ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.shopping_cart_outlined,
          title: "Quantity",
          value: item.totalQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: "Amount",
          value: _money(item.totalAmount),
        ),
      ],
    );
  }

  Widget _detailsCard(SupplierReportDetailsModel item) {
    return ReportItemCard(
      icon: Icons.receipt_long_outlined,
      title: item.reference ?? "Purchase #${item.purchaseId}",
      subtitle: "Supplier: ${item.supplierName ?? '-'}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: "Purchase Date",
          value: item.purchaseDate ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.inventory_2_outlined,
          title: "Product",
          value: item.productName ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: "Price",
          value: _money(item.price),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.shopping_cart_outlined,
          title: "Quantity",
          value: item.quantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: "Subtotal",
          value: _money(item.subTotal),
        ),
      ],
    );
  }
}