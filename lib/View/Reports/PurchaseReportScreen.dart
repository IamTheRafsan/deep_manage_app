import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportBloc.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';

import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';

import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';

import 'package:deep_manage_app/Bloc/Product/ProductBloc.dart';
import 'package:deep_manage_app/Bloc/Product/ProductEvent.dart';
import 'package:deep_manage_app/Bloc/Product/ProductState.dart';

import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeBloc.dart';
import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeEvent.dart';
import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeState.dart';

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
import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

class PurchaseReport extends StatefulWidget {
  const PurchaseReport({super.key});

  @override
  State<PurchaseReport> createState() => _PurchaseReportState();
}

class _PurchaseReportState extends State<PurchaseReport> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  int? selectedWarehouseId;
  String? selectedSupplierId;
  String? selectedPurchasedById;
  int? selectedProductId;
  int? selectedPaymentTypeId;
  PresetType selectedPreset = PresetType.custom;

  @override
  void initState() {
    super.initState();

    context.read<PurchaseReportBloc>().add(LoadPurchaseReport());

    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<UserBloc>().add(LoadUser());
    context.read<UserBloc>().add(LoadUser());
    context.read<ProductBloc>().add(LoadProduct());
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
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
    context.read<PurchaseReportBloc>().add(
      LoadPurchaseReport(
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
        warehouseId: selectedWarehouseId,
        supplierId: selectedSupplierId,
        purchasedById: selectedPurchasedById,
        productId: selectedProductId,
        paymentTypeId: selectedPaymentTypeId,
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedWarehouseId = null;
      selectedSupplierId = null;
      selectedPurchasedById = null;
      selectedProductId = null;
      selectedPaymentTypeId = null;
      selectedPreset = PresetType.custom;
    });

    context.read<PurchaseReportBloc>().add(LoadPurchaseReport());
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
    setState(() {
      selectedPreset = PresetType.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).purchaseReports,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<PurchaseReportBloc, PurchaseReportState>(
        builder: (context, state) {
          if (state is PurchaseReportLoading) {
            return const Center(child: CustomCircularIndicator());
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
                    title: AppLocalizations.of(context).netPurchaseCost,
                    value: _money(report.netCost),
                    subtitle:
                        "${report.totalPurchases} purchases • ${report.totalReturns} returns",
                  ),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).filterReports),
                  const SizedBox(height: 12),
                  _filterCard(),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).purchaseSummary),
                  const SizedBox(height: 16),
                  _summaryCards(report),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).purchases),
                  const SizedBox(height: 12),

                  if (report.purchases.isEmpty)
                    InfoCard(
                      icon: Icons.inventory_2_outlined,
                      title: AppLocalizations.of(context).purchases,
                      value: "No purchases found",
                    )
                  else
                    Column(
                      children: report.purchases
                          .map((purchase) => _purchaseCard(purchase))
                          .toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noPurchaseReportAvailable,
              style: AppText.BodyText(),
            ),
          );
        },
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
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          ReportPeriodPresets(
            selectedPreset: selectedPreset,
            onPresetSelected: (preset, range) {
              setState(() {
                selectedPreset = preset;
              });
              if (range != null) {
                startDateController.text =
                    "${range.start.year.toString().padLeft(4, '0')}-${range.start.month.toString().padLeft(2, '0')}-${range.start.day.toString().padLeft(2, '0')}";
                endDateController.text =
                    "${range.end.year.toString().padLeft(4, '0')}-${range.end.month.toString().padLeft(2, '0')}-${range.end.day.toString().padLeft(2, '0')}";
                _loadReport();
              }
            },
          ),
          const SizedBox(height: 16),
          TextInputField(
            controller: startDateController,
            label: AppLocalizations.of(context).startDate,
            hintText: AppLocalizations.of(context).yyyyMmDd,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(startDateController),
          ),
          const SizedBox(height: 12),

          TextInputField(
            controller: endDateController,
            label: AppLocalizations.of(context).endDate,
            hintText: AppLocalizations.of(context).yyyyMmDd,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(endDateController),
          ),
          const SizedBox(height: 12),

          _warehouseDropdown(),
          const SizedBox(height: 12),

          _supplierDropdown(),
          const SizedBox(height: 12),

          _purchasedByDropdown(),
          const SizedBox(height: 12),

          _productDropdown(),
          const SizedBox(height: 12),

          _paymentTypeDropdown(),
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

  Widget _warehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: AppLocalizations.of(context).warehouse,
            hintText: AppLocalizations.of(context).selectWarehouse2,
            items: state.warehouses.map<DropdownMenuItem<int>>((warehouse) {
              return DropdownMenuItem<int>(
                value: int.parse(warehouse.id),
                child: Text(warehouse.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedWarehouseId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedWarehouseId,
          label: AppLocalizations.of(context).warehouse,
          hintText: AppLocalizations.of(context).noWarehouseFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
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
            label: AppLocalizations.of(context).supplier,
            hintText: AppLocalizations.of(context).selectSupplier,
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
          label: AppLocalizations.of(context).supplier,
          hintText: AppLocalizations.of(context).noSupplierFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _purchasedByDropdown() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedPurchasedById,
            label: AppLocalizations.of(context).purchasedBy,
            hintText: AppLocalizations.of(context).selectUser,
            items: state.users.map<DropdownMenuItem<String>>((user) {
              return DropdownMenuItem<String>(
                value: user.userId,
                child: Text("${user.firstName} ${user.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedPurchasedById = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedPurchasedById,
          label: AppLocalizations.of(context).purchasedBy,
          hintText: AppLocalizations.of(context).noUserFound,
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
            label: AppLocalizations.of(context).product,
            hintText: AppLocalizations.of(context).selectProduct2,
            items: state.products.map<DropdownMenuItem<int>>((product) {
              return DropdownMenuItem<int>(
                value: int.parse(product.id),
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
          label: AppLocalizations.of(context).product,
          hintText: AppLocalizations.of(context).noProductFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _paymentTypeDropdown() {
    return BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
      builder: (context, state) {
        if (state is PaymentTypeLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is PaymentTypeLoaded) {
          return DropDownInputField<int>(
            value: selectedPaymentTypeId,
            label: AppLocalizations.of(context).paymentType,
            hintText: AppLocalizations.of(context).selectPaymentType,
            items: state.paymentTypes.map<DropdownMenuItem<int>>((paymentType) {
              return DropdownMenuItem<int>(
                value: int.parse(paymentType.id),
                child: Text(paymentType.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedPaymentTypeId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedPaymentTypeId,
          label: AppLocalizations.of(context).paymentType,
          hintText: AppLocalizations.of(context).noPaymentTypeFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _summaryCards(PurchaseReportModel report) {
    return Column(
      children: [
        InfoCard(
          icon: Icons.receipt_long_outlined,
          title: AppLocalizations.of(context).totalPurchases,
          value: report.totalPurchases.toString(),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.assignment_return_outlined,
          title: AppLocalizations.of(context).totalReturns,
          value: report.totalReturns.toString(),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.scale_outlined,
          title: AppLocalizations.of(context).netQuantity,
          value: "${report.netQuantity.toStringAsFixed(2)} units",
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).grossPurchaseCost,
          value: _money(report.grossCost),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).purchaseReturns,
          value: _money(report.returnCost),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.account_balance_wallet_outlined,
          title: AppLocalizations.of(context).netPurchaseCost,
          value: _money(report.netCost),
        ),
      ],
    );
  }

  Widget _purchaseCard(PurchaseReportPurchase purchase) {
    return ReportItemCard(
      icon: Icons.inventory_2_outlined,
      title: purchase.reference ?? "Purchase #${purchase.id}",
      subtitle: "Supplier: ${purchase.supplierName ?? 'N/A'}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: AppLocalizations.of(context).purchaseDate,
          value: purchase.purchaseDate ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.warehouse_outlined,
          title: AppLocalizations.of(context).warehouse,
          value: purchase.warehouseName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.person_outline,
          title: AppLocalizations.of(context).purchasedBy,
          value: purchase.purchasedByName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.payment_outlined,
          title: AppLocalizations.of(context).paymentType,
          value: purchase.paymentTypeName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.shopping_cart_outlined,
          title: AppLocalizations.of(context).grossQuantity,
          value: purchase.grossQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).returnedQuantity,
          value: purchase.returnedQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.production_quantity_limits_outlined,
          title: AppLocalizations.of(context).netQuantity,
          value: purchase.netQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).grossPurchaseCost,
          value: _money(purchase.grossCost),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).purchaseReturns,
          value: _money(purchase.returnCost),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: AppLocalizations.of(context).netPurchaseCost,
          value: _money(purchase.netCost),
        ),
        const SizedBox(height: 8),
        if (purchase.items.isNotEmpty) ...[
          ReportDetailRow(
            icon: Icons.production_quantity_limits_outlined,
            title: AppLocalizations.of(context).items,
            value: "",
          ),
          const SizedBox(height: 8),
          ...purchase.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${item.productName} (${item.productCode})",
                    style: AppText.BodyText(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Qty: ${item.netQuantity} x ${_money(item.price)} = ${_money(item.netTotal)}",
                    style: AppText.BodyText(),
                  ),
                  if (item.returnedQuantity > 0)
                    Text(
                      "Returned: ${item.returnedQuantity} units (${_money(item.returnTotal)})",
                      style: AppText.BodyText(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
