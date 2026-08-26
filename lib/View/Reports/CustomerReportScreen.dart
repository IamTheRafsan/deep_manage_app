import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportBloc.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportEvent.dart';
import 'package:deep_manage_app/Bloc/CustomerReport/CustomerReportState.dart';

import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionBloc.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionEvent.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionState.dart';
import 'package:deep_manage_app/Repository/PartyOptionRepository.dart';

import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';

import 'package:deep_manage_app/Model/CustomerReport/CustomerReportModel.dart';

import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

class CustomerReportScreen extends StatefulWidget {
  const CustomerReportScreen({super.key});

  @override
  State<CustomerReportScreen> createState() => _CustomerReportScreenState();
}

class _CustomerReportScreenState extends State<CustomerReportScreen> {
  final TextEditingController startDateController = TextEditingController();

  final TextEditingController endDateController = TextEditingController();

  String selectedReportType = "Summary";

  String? selectedCustomerId;
  PresetType selectedPreset = PresetType.custom;

  final List<String> reportTypes = const ["Summary", "Details"];

  @override
  void initState() {
    super.initState();

    context.read<CustomerReportBloc>().add(
      LoadCustomerReport(reportType: selectedReportType),
    );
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
    context.read<CustomerReportBloc>().add(
      LoadCustomerReport(
        reportType: selectedReportType,
        customerId: selectedCustomerId,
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
      selectedCustomerId = null;
      selectedPreset = PresetType.custom;
    });

    context.read<CustomerReportBloc>().add(
      LoadCustomerReport(reportType: selectedReportType),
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
    setState(() {
      selectedPreset = PresetType.custom;
    });
  }

  double _detailsTotalAmount(List<CustomerReportModel> details) {
    double total = 0.0;

    for (final item in details) {
      total += item.totalAmount;
    }

    return total;
  }

  double _summaryTotalAmount(List<CustomerSummaryModel> summary) {
    double total = 0.0;

    for (final item in summary) {
      total += item.totalAmount;
    }

    return total;
  }

  int _summaryTotalSales(List<CustomerSummaryModel> summary) {
    int total = 0;

    for (final item in summary) {
      total += item.totalSales;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PartyOptionBloc>(
      create: (context) => PartyOptionBloc(
        partyOptionRepository: context.read<PartyOptionRepository>(),
      )..add(LoadCustomerParties()),
      child: GlobalScaffold(
        title: AppLocalizations.of(context).customerReports,
        onBackPressed: () => Navigator.of(context).pop(),

        body: BlocBuilder<CustomerReportBloc, CustomerReportState>(
          builder: (context, state) {
            if (state is CustomerReportLoading) {
              return const Center(child: CustomCircularIndicator());
            }

            if (state is CustomerReportError) {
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

            if (state is CustomerReportSummaryLoaded) {
              return _summaryBody(state.summary);
            }

            if (state is CustomerReportDetailsLoaded) {
              return _detailsBody(state.details);
            }

            return Center(
              child: Text(AppLocalizations.of(context).noCustomerReportAvailable,
                style: AppText.BodyText(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _summaryBody(List<CustomerSummaryModel> summary) {
    final totalAmount = _summaryTotalAmount(summary);

    final totalSales = _summaryTotalSales(summary);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportHeaderCard(
            icon: Icons.people_outline,
            title: AppLocalizations.of(context).customerSummary,
            value: _money(totalAmount),
            subtitle: "${summary.length} customers",
          ),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).filterReports),

          const SizedBox(height: 12),

          _filterCard(),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).summary),

          const SizedBox(height: 16),

          InfoCard(
            icon: Icons.groups_outlined,
            title: AppLocalizations.of(context).totalCustomers,
            value: summary.length.toString(),
          ),

          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.receipt_long_outlined,
            title: AppLocalizations.of(context).totalSales,
            value: totalSales.toString(),
          ),

          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.attach_money_outlined,
            title: AppLocalizations.of(context).totalAmount,
            value: _money(totalAmount),
          ),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).customerSummary),

          const SizedBox(height: 12),

          if (summary.isEmpty)
            InfoCard(
              icon: Icons.info_outline,
              title: AppLocalizations.of(context).customerSummary,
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

  Widget _detailsBody(List<CustomerReportModel> details) {
    final totalAmount = _detailsTotalAmount(details);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportHeaderCard(
            icon: Icons.receipt_long_outlined,
            title: AppLocalizations.of(context).customerDetails,
            value: _money(totalAmount),
            subtitle: "${details.length} sales",
          ),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).filterReports),

          const SizedBox(height: 12),

          _filterCard(),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).detailsSummary),

          const SizedBox(height: 16),

          InfoCard(
            icon: Icons.receipt_long_outlined,
            title: AppLocalizations.of(context).totalSales,
            value: details.length.toString(),
          ),

          const SizedBox(height: 12),

          InfoCard(
            icon: Icons.attach_money_outlined,
            title: AppLocalizations.of(context).totalAmount,
            value: _money(totalAmount),
          ),

          const SizedBox(height: 28),

          ReportSectionTitle(title: AppLocalizations.of(context).salesDetails),

          const SizedBox(height: 12),

          if (details.isEmpty)
            InfoCard(
              icon: Icons.info_outline,
              title: AppLocalizations.of(context).salesDetails,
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
            label: AppLocalizations.of(context).reportType,
            hintText: AppLocalizations.of(context).selectReportType,

            items: reportTypes.map((type) {
              return DropdownMenuItem<String>(value: type, child: Text(type));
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

          _customerDropdown(),

          const SizedBox(height: 12),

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

  Widget _customerDropdown() {
    return BlocBuilder<PartyOptionBloc, PartyOptionState>(
      builder: (context, state) {
        if (state is PartyOptionLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is PartyOptionLoaded) {
          return DropDownInputField<String>(
            value: selectedCustomerId,

            label: AppLocalizations.of(context).customer,

            hintText: AppLocalizations.of(context).selectCustomer,

            items: state.parties.map<DropdownMenuItem<String>>((customer) {
              return DropdownMenuItem<String>(
                value: customer.id,

                child: Text(customer.name),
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

  Widget _summaryCard(CustomerSummaryModel item) {
    return ReportItemCard(
      icon: Icons.person_outline,

      title: item.customerName,

      subtitle: "Customer ID: ${item.customerId}",

      detailRows: [
        ReportDetailRow(
          icon: Icons.receipt_long_outlined,
          title: AppLocalizations.of(context).totalSales,
          value: item.totalSales.toString(),
        ),

        const SizedBox(height: 8),

        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).totalAmount,
          value: _money(item.totalAmount),
        ),
      ],
    );
  }

  Widget _detailsCard(CustomerReportModel item) {
    return ReportItemCard(
      icon: Icons.receipt_long_outlined,

      title: item.customerName,

      subtitle: "Ref: ${item.reference}",

      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: AppLocalizations.of(context).saleDate,
          value: item.saleDate,
        ),

        const SizedBox(height: 8),

        ReportDetailRow(
          icon: Icons.store_outlined,
          title: AppLocalizations.of(context).outlet,
          value: item.outletName,
        ),

        const SizedBox(height: 8),

        ReportDetailRow(
          icon: Icons.credit_card_outlined,
          title: AppLocalizations.of(context).paymentType,
          value: item.paymentTypeName,
        ),

        const SizedBox(height: 8),

        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: AppLocalizations.of(context).totalAmount,
          value: _money(item.totalAmount),
        ),
      ],
    );
  }
}
