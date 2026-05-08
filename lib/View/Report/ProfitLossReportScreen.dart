import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/ProfitLossReport/ProfitLossReportBloc.dart';
import '../../Bloc/ProfitLossReport/ProfitLossReportState.dart';
import '../../Bloc/ProfitLossReport/ProfitLossReportEvent.dart';
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

class ProfitLossReportScreen extends StatefulWidget {
  const ProfitLossReportScreen({super.key});

  @override
  State<ProfitLossReportScreen> createState() => _ProfitLossReportScreenState();
}

class _ProfitLossReportScreenState extends State<ProfitLossReportScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfitLossReportBloc>().add(LoadOverallProfitLoss());
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Profit & Loss Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<ProfitLossReportBloc, ProfitLossReportState>(
        builder: (context, state) {
          if (state is ProfitLossReportLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProfitLossReportError) {
            return Center(
              child: Text(
                state.message,
                style: AppText.BodyText(),
              ),
            );
          }

          if (state is ProfitLossReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerCard(report),

                  const SizedBox(height: 28),

                  Text(
                    "Financial Summary",
                    style: AppText.SubHeadingText(),
                  ),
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

                  Text(
                    "Profit Details",
                    style: AppText.SubHeadingText(),
                  ),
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

          return const Center(
            child: Text("No profit loss report available"),
          );
        },
      ),
    );
  }

  Widget _headerCard(ProfitLossReportModel report) {
    final bool isProfit = report.netProfit >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isProfit ? Colors.green : Colors.red,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isProfit ? Colors.green : Colors.red,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isProfit
                  ? Icons.trending_up_outlined
                  : Icons.trending_down_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isProfit ? "Net Profit" : "Net Loss",
                  style: AppText.BodyText(),
                ),
                const SizedBox(height: 4),
                Text(
                  _money(report.netProfit),
                  style: AppText.HeadingText(),
                ),
              ],
            ),
          ),
        ],
      ),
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
        Text(
          title,
          style: AppText.SubHeadingText(),
        ),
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
}