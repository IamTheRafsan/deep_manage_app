import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportBloc.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportFilterCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PurchaseReport extends StatefulWidget {
  const PurchaseReport({super.key});

  @override
  State<PurchaseReport> createState() => _PurchaseReportState();
}

class _PurchaseReportState extends State<PurchaseReport> {
  String selectedFilter = "ALL";

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController warehouseIdController = TextEditingController();
  final TextEditingController supplierIdController = TextEditingController();
  final TextEditingController purchasedByIdController = TextEditingController();
  final TextEditingController productIdController = TextEditingController();
  final TextEditingController paymentTypeIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<PurchaseReportBloc>().add(LoadPurchaseReport());
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    warehouseIdController.dispose();
    supplierIdController.dispose();
    purchasedByIdController.dispose();
    productIdController.dispose();
    paymentTypeIdController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  int? _parseInt(TextEditingController controller) {
    return int.tryParse(controller.text.trim());
  }

  void _loadReport() {
    if (selectedFilter == "ALL") {
      context.read<PurchaseReportBloc>().add(LoadPurchaseReport());
      return;
    }

    if (selectedFilter == "BY_DATE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByDate(startDate: startDate, endDate: endDate),
      );
      return;
    }

    if (selectedFilter == "BY_WAREHOUSE") {
      final warehouseId = _parseInt(warehouseIdController);
      if (warehouseId == null) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByWarehouse(warehouseId: warehouseId),
      );
      return;
    }

    if (selectedFilter == "BY_SUPPLIER") {
      final supplierId = supplierIdController.text.trim();
      if (supplierId.isEmpty) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportBySupplier(supplierId: supplierId),
      );
      return;
    }

    if (selectedFilter == "BY_PURCHASED_BY") {
      final userId = purchasedByIdController.text.trim();
      if (userId.isEmpty) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByPurchasedBy(userId: userId),
      );
      return;
    }

    if (selectedFilter == "BY_PRODUCT") {
      final productId = _parseInt(productIdController);
      if (productId == null) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByProduct(productId: productId),
      );
      return;
    }

    if (selectedFilter == "BY_PAYMENT_TYPE") {
      final paymentTypeId = _parseInt(paymentTypeIdController);
      if (paymentTypeId == null) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByPaymentType(paymentTypeId: paymentTypeId),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_WAREHOUSE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final warehouseId = _parseInt(warehouseIdController);
      if (startDate.isEmpty || endDate.isEmpty || warehouseId == null) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByDateAndWarehouse(
          startDate: startDate,
          endDate: endDate,
          warehouseId: warehouseId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_SUPPLIER") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final supplierId = supplierIdController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty || supplierId.isEmpty) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByDateAndSupplier(
          startDate: startDate,
          endDate: endDate,
          supplierId: supplierId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_PURCHASED_BY") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final userId = purchasedByIdController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty || userId.isEmpty) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByDateAndPurchasedBy(
          startDate: startDate,
          endDate: endDate,
          userId: userId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_PAYMENT_TYPE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final paymentTypeId = _parseInt(paymentTypeIdController);
      if (startDate.isEmpty || endDate.isEmpty || paymentTypeId == null) return;

      context.read<PurchaseReportBloc>().add(
        LoadPurchaseReportByDateAndPaymentType(
          startDate: startDate,
          endDate: endDate,
          paymentTypeId: paymentTypeId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Purchase Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<PurchaseReportBloc, PurchaseReportState>(
        builder: (context, state) {
          if (state is PurchaseReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PurchaseReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is PurchaseReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportHeaderCard(
                    icon: Icons.inventory_2_outlined,
                    title: "Total Purchase Cost",
                    value: _money(report.totalCost),
                    subtitle: "${report.totalPurchases} purchases",
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Filter Report"),
                  const SizedBox(height: 12),

                  _filterCard(),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Purchase Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Purchases",
                    value: report.totalPurchases.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Cost",
                    value: _money(report.totalCost),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.scale_outlined,
                    title: "Total Quantity",
                    value: report.totalQuantity.toStringAsFixed(2),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Purchases"),
                  const SizedBox(height: 12),

                  if (report.purchases.isEmpty)
                    InfoCard(
                      icon: Icons.inventory_2_outlined,
                      title: "Purchases",
                      value: "No purchases found",
                    )
                  else
                    Column(
                      children: report.purchases.map((item) {
                        return _purchaseCard(item);
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No purchase report available"));
        },
      ),
    );
  }

  Widget _filterCard() {
    return ReportFilterCard(
      selectedValue: selectedFilter,
      items: const [
        DropdownMenuItem(value: "ALL", child: Text("All Purchases")),
        DropdownMenuItem(value: "BY_DATE", child: Text("By Date Range")),
        DropdownMenuItem(value: "BY_WAREHOUSE", child: Text("By Warehouse")),
        DropdownMenuItem(value: "BY_SUPPLIER", child: Text("By Supplier")),
        DropdownMenuItem(
          value: "BY_PURCHASED_BY",
          child: Text("By Purchased By"),
        ),
        DropdownMenuItem(value: "BY_PRODUCT", child: Text("By Product")),
        DropdownMenuItem(
          value: "BY_PAYMENT_TYPE",
          child: Text("By Payment Type"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_WAREHOUSE",
          child: Text("By Date + Warehouse"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_SUPPLIER",
          child: Text("By Date + Supplier"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_PURCHASED_BY",
          child: Text("By Date + Purchased By"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_PAYMENT_TYPE",
          child: Text("By Date + Payment Type"),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          selectedFilter = value;
        });
      },
      fields: [
        if (_needsDateRange()) ...[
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
        if (_needsWarehouseId()) ...[
          if (_needsDateRange()) const SizedBox(height: 12),
          TextFormField(
            controller: warehouseIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Warehouse ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsSupplierId()) ...[
          if (_needsDateRange() || _needsWarehouseId())
            const SizedBox(height: 12),
          TextFormField(
            controller: supplierIdController,
            decoration: const InputDecoration(
              labelText: "Supplier ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsPurchasedById()) ...[
          if (_needsDateRange() || _needsWarehouseId() || _needsSupplierId())
            const SizedBox(height: 12),
          TextFormField(
            controller: purchasedByIdController,
            decoration: const InputDecoration(
              labelText: "Purchased By (User ID)",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsProductId()) ...[
          if (_needsDateRange() ||
              _needsWarehouseId() ||
              _needsSupplierId() ||
              _needsPurchasedById())
            const SizedBox(height: 12),
          TextFormField(
            controller: productIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Product ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsPaymentTypeId()) ...[
          if (_needsDateRange() ||
              _needsWarehouseId() ||
              _needsSupplierId() ||
              _needsPurchasedById() ||
              _needsProductId())
            const SizedBox(height: 12),
          TextFormField(
            controller: paymentTypeIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Payment Type ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
      onApply: _loadReport,
    );
  }

  bool _needsDateRange() {
    return selectedFilter == "BY_DATE" ||
        selectedFilter == "BY_DATE_WAREHOUSE" ||
        selectedFilter == "BY_DATE_SUPPLIER" ||
        selectedFilter == "BY_DATE_PURCHASED_BY" ||
        selectedFilter == "BY_DATE_PAYMENT_TYPE";
  }

  bool _needsWarehouseId() {
    return selectedFilter == "BY_WAREHOUSE" ||
        selectedFilter == "BY_DATE_WAREHOUSE";
  }

  bool _needsSupplierId() {
    return selectedFilter == "BY_SUPPLIER" ||
        selectedFilter == "BY_DATE_SUPPLIER";
  }

  bool _needsPurchasedById() {
    return selectedFilter == "BY_PURCHASED_BY" ||
        selectedFilter == "BY_DATE_PURCHASED_BY";
  }

  bool _needsProductId() {
    return selectedFilter == "BY_PRODUCT";
  }

  bool _needsPaymentTypeId() {
    return selectedFilter == "BY_PAYMENT_TYPE" ||
        selectedFilter == "BY_DATE_PAYMENT_TYPE";
  }

  Widget _purchaseCard(PurchaseReportPurchase item) {
    return ReportItemCard(
      icon: Icons.inventory_2_outlined,
      title: item.reference,
      subtitle: "Supplier: ${item.supplierName ?? 'N/A'}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.warehouse_outlined,
          title: "Warehouse",
          value: item.warehouseName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: "Purchase Date",
          value: item.purchaseDate,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: "Total Cost",
          value: _money(item.totalCost),
        ),
      ],
    );
  }
}
