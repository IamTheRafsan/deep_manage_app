import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportBloc.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportEvent.dart';
import 'package:deep_manage_app/Bloc/SaleReport/SaleReportState.dart';

import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';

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
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Model/SaleReport/SaleReportModel.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

class SaleReportScreen extends StatefulWidget {
  const SaleReportScreen({super.key});

  @override
  State<SaleReportScreen> createState() => _SaleReportScreenState();
}

class _SaleReportScreenState extends State<SaleReportScreen> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  int? selectedOutletId;
  String? selectedCustomerId;
  String? selectedSoldById;
  int? selectedProductId;
  int? selectedPaymentTypeId;
  PresetType selectedPreset = PresetType.custom;

  @override
  void initState() {
    super.initState();

    context.read<SaleReportBloc>().add(const LoadSaleReport());

    context.read<OutletBloc>().add(LoadOutlet());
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
    context.read<SaleReportBloc>().add(
      LoadSaleReport(
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
        outletId: selectedOutletId,
        customerId: selectedCustomerId,
        soldById: selectedSoldById,
        productId: selectedProductId,
        paymentTypeId: selectedPaymentTypeId,
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedOutletId = null;
      selectedCustomerId = null;
      selectedSoldById = null;
      selectedProductId = null;
      selectedPaymentTypeId = null;
      selectedPreset = PresetType.custom;
    });

    context.read<SaleReportBloc>().add(const LoadSaleReport());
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
      title: AppLocalizations.of(context).saleReports,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<SaleReportBloc, SaleReportState>(
        builder: (context, state) {
          if (state is SaleReportLoading) {
            return const Center(child: CustomCircularIndicator());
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
                  // Header Card showing Net Revenue (actual revenue after returns)
                  ReportHeaderCard(
                    icon: Icons.point_of_sale_outlined,
                    title: AppLocalizations.of(context).netRevenue,
                    value: _money(report.netRevenue),
                    subtitle:
                        "${report.totalSales} sales • ${report.totalReturns} returns",
                  ),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).filterReports),
                  const SizedBox(height: 12),
                  _filterCard(),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).saleSummary),
                  const SizedBox(height: 16),
                  _summaryCards(report),

                  const SizedBox(height: 28),

                  ReportSectionTitle(title: AppLocalizations.of(context).sales),
                  const SizedBox(height: 12),

                  if (report.sales.isEmpty)
                    InfoCard(
                      icon: Icons.info_outline,
                      title: AppLocalizations.of(context).sales,
                      value: "No sales found",
                    )
                  else
                    Column(
                      children: report.sales
                          .map((sale) => _saleCard(sale))
                          .toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noSaleReportAvailable, style: AppText.BodyText()),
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

          _outletDropdown(),
          const SizedBox(height: 12),

          _customerDropdown(),
          const SizedBox(height: 12),

          _soldByDropdown(),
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

  Widget _outletDropdown() {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: AppLocalizations.of(context).outlet,
            hintText: AppLocalizations.of(context).selectOutlet,
            items: state.outlets.map<DropdownMenuItem<int>>((outlet) {
              return DropdownMenuItem<int>(
                value: int.parse(outlet.id.toString()),
                child: Text(outlet.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedOutletId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedOutletId,
          label: AppLocalizations.of(context).outlet,
          hintText: AppLocalizations.of(context).noOutletFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _customerDropdown() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedCustomerId,
            label: AppLocalizations.of(context).customer,
            hintText: AppLocalizations.of(context).selectCustomer,
            items: state.users.map<DropdownMenuItem<String>>((customer) {
              return DropdownMenuItem<String>(
                value: customer.userId,
                child: Text("${customer.firstName} ${customer.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCustomerId = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedCustomerId,
          label: AppLocalizations.of(context).customer,
          hintText: AppLocalizations.of(context).noCustomerFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _soldByDropdown() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedSoldById,
            label: AppLocalizations.of(context).soldBy,
            hintText: AppLocalizations.of(context).selectUser,
            items: state.users.map<DropdownMenuItem<String>>((user) {
              return DropdownMenuItem<String>(
                value: user.userId,
                child: Text("${user.firstName} ${user.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedSoldById = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedSoldById,
          label: AppLocalizations.of(context).soldBy,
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
            items: state.paymentTypes.map<DropdownMenuItem<int>>((payment) {
              return DropdownMenuItem<int>(
                value: int.parse(payment.id.toString()),
                child: Text(payment.name),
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

  Widget _summaryCards(SaleReportResponseDto report) {
    return Column(
      children: [
        InfoCard(
          icon: Icons.receipt_long_outlined,
          title: AppLocalizations.of(context).totalSales,
          value: report.totalSales.toString(),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.assignment_return_outlined,
          title: AppLocalizations.of(context).totalReturns,
          value: report.totalReturns.toString(),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.shopping_cart_outlined,
          title: AppLocalizations.of(context).netQuantitySold,
          value: "${report.netQuantity.toStringAsFixed(2)} units",
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).grossRevenue,
          value: _money(report.grossRevenue),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).returnsValue,
          value: _money(report.returnRevenue),
        ),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.account_balance_wallet_outlined,
          title: AppLocalizations.of(context).netRevenue,
          value: _money(report.netRevenue),
        ),
      ],
    );
  }

  Widget _saleCard(SaleReportSaleDto sale) {
    return ReportItemCard(
      icon: Icons.point_of_sale_outlined,
      title: sale.reference ?? "Sale #${sale.id}",
      subtitle: "Customer: ${sale.customerName ?? 'N/A'}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: AppLocalizations.of(context).saleDate,
          value: sale.saleDate ?? "-",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.store_outlined,
          title: AppLocalizations.of(context).outlet,
          value: sale.outletName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.person_outline,
          title: AppLocalizations.of(context).soldBy,
          value: sale.soldByName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.payment_outlined,
          title: AppLocalizations.of(context).paymentType,
          value: sale.paymentTypeName ?? "N/A",
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.shopping_cart_outlined,
          title: AppLocalizations.of(context).grossQuantity,
          value: sale.grossQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).returnedQuantity,
          value: sale.returnedQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.production_quantity_limits_outlined,
          title: AppLocalizations.of(context).netQuantity,
          value: sale.netQuantity.toStringAsFixed(2),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).grossRevenue,
          value: _money(sale.grossRevenue),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.assignment_returned_outlined,
          title: AppLocalizations.of(context).returnRevenue,
          value: _money(sale.returnRevenue),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: AppLocalizations.of(context).netRevenue,
          value: _money(sale.netRevenue),
        ),
        const SizedBox(height: 8),
        if (sale.items.isNotEmpty) ...[
          ReportDetailRow(
            icon: Icons.production_quantity_limits_outlined,
            title: AppLocalizations.of(context).items,
            value: "",
          ),
          const SizedBox(height: 8),
          ...sale.items.map(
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
