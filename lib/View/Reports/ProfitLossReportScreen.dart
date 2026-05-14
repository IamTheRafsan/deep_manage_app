import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/ProfitLossReport/ProfitLossReportBloc.dart';
import '../../Bloc/ProfitLossReport/ProfitLossReportState.dart';
import '../../Bloc/ProfitLossReport/ProfitLossReportEvent.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

class ProfitLossReportScreen extends StatefulWidget {
  const ProfitLossReportScreen({super.key});

  @override
  State<ProfitLossReportScreen> createState() => _ProfitLossReportScreenState();
}

class _ProfitLossReportScreenState extends State<ProfitLossReportScreen> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _outletIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProfitLossReportBloc>().add(LoadOverallProfitLoss());
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  void _loadReport() {
    final startDate = _startDateController.text.trim();
    final endDate = _endDateController.text.trim();
    final outletIdText = _outletIdController.text.trim();

    final hasDate = startDate.isNotEmpty && endDate.isNotEmpty;
    final hasOutlet = outletIdText.isNotEmpty;

    if (hasDate && hasOutlet) {
      context.read<ProfitLossReportBloc>().add(
        LoadProfitLossByDateAndOutlet(
          startDate: startDate,
          endDate: endDate,
          outletId: int.parse(outletIdText),
        ),
      );
    } else if (hasDate) {
      context.read<ProfitLossReportBloc>().add(
        LoadProfitLossByDate(
          startDate: startDate,
          endDate: endDate,
        ),
      );
    } else if (hasOutlet) {
      context.read<ProfitLossReportBloc>().add(
        LoadProfitLossByOutlet(
          int.parse(outletIdText),
        ),
      );
    } else {
      context.read<ProfitLossReportBloc>().add(LoadOverallProfitLoss());
    }
  }

  void _clearFilter() {
    _startDateController.clear();
    _endDateController.clear();
    _outletIdController.clear();

    context.read<ProfitLossReportBloc>().add(LoadOverallProfitLoss());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Profit & Loss Reports",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<ProfitLossReportBloc, ProfitLossReportState>(
        builder: (context, state) {
          if (state is ProfitLossReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfitLossReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is ProfitLossReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _filterCard(),

                  const SizedBox(height: 24),

                  _headerCard(report),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Financial Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.attach_money_outlined,
                    title: "Total Revenue",
                    value: _money(report.totalRevenue),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.shopping_cart_outlined,
                    title: "Total Sales",
                    value: report.totalSalesCount.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.inventory_2_outlined,
                    title: "Total COGS",
                    value: _money(report.totalCogs),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Purchases",
                    value: report.totalPurchasesCount.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.money_off_csred_outlined,
                    title: "Total Expenses",
                    value: _money(report.totalExpenses),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Deposits",
                    value: _money(report.totalDeposits),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Profit Details"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.trending_up_outlined,
                    title: "Gross Profit",
                    value: _money(report.grossProfit),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.percent_outlined,
                    title: "Gross Profit Margin",
                    value: "${report.grossProfitMargin.toStringAsFixed(2)}%",
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: report.netProfit >= 0
                        ? Icons.arrow_upward_outlined
                        : Icons.arrow_downward_outlined,
                    title: report.netProfit >= 0 ? "Net Profit" : "Net Loss",
                    value: _money(report.netProfit),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.percent_outlined,
                    title: "Net Profit Margin",
                    value: "${report.netProfitMargin.toStringAsFixed(2)}%",
                  ),

                  const SizedBox(height: 28),

                  _breakdownSection(
                    title: "Expense Breakdown",
                    items: report.expenseBreakdown,
                    icon: Icons.money_off_outlined,
                  ),

                  const SizedBox(height: 28),

                  _breakdownSection(
                    title: "Deposit Breakdown",
                    items: report.depositBreakdown,
                    icon: Icons.account_balance_outlined,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No profit loss report available"));
        },
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Filter Reports", style: AppText.SubHeadingText()),
          const SizedBox(height: 16),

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
          const SizedBox(height: 12),

          TextInputField(
            controller: _outletIdController,
            label: "Outlet ID",
            hintText: "Enter outlet id",
            keyboardType: TextInputType.number,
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
                  child: const Text("Clear"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerCard(ProfitLossReportModel report) {
    final bool isProfit = report.netProfit >= 0;
    final Color statusColor = isProfit ? Colors.green : Colors.red;

    return ReportHeaderCard(
      icon: isProfit
          ? Icons.trending_up_outlined
          : Icons.trending_down_outlined,
      title: isProfit ? "Net Profit" : "Net Loss",
      value: _money(report.netProfit),
      borderColor: statusColor,
      iconBackgroundColor: statusColor,
    );
  }

  Widget _breakdownSection({
    required String title,
    required List<BreakdownModel> items,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportSectionTitle(title: title),
        const SizedBox(height: 12),

        if (items.isEmpty)
          InfoCard(
            icon: icon,
            title: title,
            value: "No data found",
          )
        else
          Column(
            children: items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoCard(
                  icon: icon,
                  title: item.categoryName,
                  value:
                  "${_money(item.totalAmount)} • ${item.count} transactions",
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _outletIdController.dispose();
    super.dispose();
  }
}