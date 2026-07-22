import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../Sale/AddSaleScreen.dart';
import '../Purchase/AddPurchaseScreen.dart';
import '../Product/AddProductScreen.dart';
import '../Reports/ProfitLossReportScreen.dart';

import '../../Bloc/HomeScreen/HomeScreenBloc.dart';
import '../../Bloc/HomeScreen/HomeScreenEvent.dart';
import '../../Bloc/HomeScreen/HomeScreenState.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
  }

  String _formatMoney(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  String _formatNumber(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).shopintellInventory,
      showBackButton: false,
      body: BlocBuilder<HomeScreenBloc, HomeScreenState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is HomeError) {
            return _buildErrorState(state.message);
          }

          if (state is HomeLoaded) {
            final data = state.data;
            return RefreshIndicator(
              onRefresh: () async {
                context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGreetingSection(),
                    const SizedBox(height: 20),
                    _buildStatsGrid(context, data),
                    if (data.revenueTrend.isNotEmpty || data.expenseTrend.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      if (ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context))
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: _buildRevenueExpenseChart(data)),
                            const SizedBox(width: 20),
                            Expanded(flex: 5, child: _buildSalesTrendChart(data)),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildRevenueExpenseChart(data),
                            const SizedBox(height: 20),
                            _buildSalesTrendChart(data),
                          ],
                        ),
                    ],
                    const SizedBox(height: 20),
                    if (ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context))
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: _buildStockStatusCard(data)),
                          const SizedBox(width: 20),
                          Expanded(flex: 6, child: _buildRecentActivitiesCard(data)),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _buildStockStatusCard(data),
                          const SizedBox(height: 20),
                          _buildRecentActivitiesCard(data),
                        ],
                      ),
                    const SizedBox(height: 20),
                    _buildTopProductsCard(context, data),
                    const SizedBox(height: 20),
                    _buildQuickActionsCard(context),
                  ],
                ),
              ),
            );
          }

          return Center(child: Text(AppLocalizations.of(context).noDataAvailable));
        },
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(message, style: AppText.BodyText()),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
            },
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.primaryColor, color.primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.store_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Good ${_getTimeOfDay()}!",
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(AppLocalizations.of(context).businessDashboard,
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getFormattedDate(),
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Morning";
    if (hour < 17) return "Afternoon";
    return "Evening";
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year}";
  }

  Widget _buildStatsGrid(BuildContext context, HomeDashboardData data) {
    final stats = [
      _StatItem(
        title: AppLocalizations.of(context).todaySSales,
        value: _formatMoney(data.totalRevenue),
        change: "Today",
        changeColor: Colors.green,
        icon: Icons.trending_up_rounded,
        color: Colors.green,
      ),
      _StatItem(
        title: AppLocalizations.of(context).todaySExpenses,
        value: _formatMoney(data.totalExpenses),
        change: "Today",
        changeColor: Colors.red,
        icon: Icons.trending_down_rounded,
        color: Colors.red,
      ),
      _StatItem(
        title: AppLocalizations.of(context).todaySProfit,
        value: _formatMoney(data.todayProfit),
        change: "Today",
        changeColor: data.todayProfit >= 0 ? Colors.green : Colors.red,
        icon: Icons.account_balance_wallet_rounded,
        color: Colors.blue,
      ),
      _StatItem(
        title: AppLocalizations.of(context).salesOrders,
        value: data.salesCount.toString(),
        change: "${data.salesCount} today",
        changeColor: Colors.grey,
        icon: Icons.shopping_cart_rounded,
        color: Colors.orange,
      ),
      _StatItem(
        title: AppLocalizations.of(context).monthlySales,
        value: _formatMoney(data.monthlySales),
        change: "This Month",
        changeColor: Colors.green,
        icon: Icons.auto_graph_rounded,
        color: Colors.teal,
      ),
      _StatItem(
        title: AppLocalizations.of(context).monthlyProfit,
        value: _formatMoney(data.monthlyProfit),
        change: "This Month",
        changeColor: data.monthlyProfit >= 0 ? Colors.green : Colors.red,
        icon: Icons.monetization_on_rounded,
        color: Colors.indigo,
      ),
      _StatItem(
        title: AppLocalizations.of(context).salesDue,
        value: _formatMoney(data.salesDue),
        change: "Outstanding",
        changeColor: Colors.orange,
        icon: Icons.pending_actions_rounded,
        color: Colors.deepOrange,
      ),
      _StatItem(
        title: AppLocalizations.of(context).purchaseDue,
        value: _formatMoney(data.purchaseDue),
        change: "To Pay",
        changeColor: Colors.red,
        icon: Icons.payment_rounded,
        color: Colors.redAccent,
      ),
    ];

    int crossAxisCount = 2;
    if (ResponsiveLayout.isDesktop(context)) {
      crossAxisCount = 4;
    } else if (ResponsiveLayout.isTablet(context)) {
      crossAxisCount = 3;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return _buildStatCard(stat);
      },
    );
  }

  Widget _buildStatCard(_StatItem stat) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: stat.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(stat.icon, color: stat.color, size: 20),
          ),
          const Spacer(),
          Text(
            stat.value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                stat.title,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: stat.changeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  stat.change,
                  style: TextStyle(fontSize: 10, color: stat.changeColor, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueExpenseChart(HomeDashboardData data) {
    final maxY = (data.totalRevenue > data.totalExpenses ? data.totalRevenue : data.totalExpenses) * 1.2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).revenueVsExpenses, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatNumber(value),
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const titles = ['Revenue', 'Expenses'];
                        if (value.toInt() < titles.length) {
                          return Text(titles[value.toInt()], style: const TextStyle(fontSize: 12));
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: data.totalRevenue,
                        color: Colors.green,
                        width: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: data.totalExpenses,
                        color: Colors.red,
                        width: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendDot(Colors.green, "Revenue"),
              const SizedBox(width: 24),
              _buildLegendDot(Colors.red, "Expenses"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSalesTrendChart(HomeDashboardData data) {
    final spots = <FlSpot>[];
    for (int i = 0; i < data.revenueTrend.length; i++) {
      spots.add(FlSpot(i.toDouble(), data.revenueTrend[i]));
    }

    final maxY = data.revenueTrend.isEmpty
        ? 100.0
        : data.revenueTrend.reduce((a, b) => a > b ? a : b) * 1.2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).salesTrendLast7Days, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true),
                maxY: maxY,
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatNumber(value),
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                      reservedSize: 45,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        if (value.toInt() >= 0 && value.toInt() < days.length) {
                          return Text(days[value.toInt()], style: const TextStyle(fontSize: 11));
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.blue,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.blue.withOpacity(0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(enabled: true),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildStockStatusCard(HomeDashboardData data) {
    final totalProducts = data.inStockCount + data.lowStockCount + data.outOfStockCount;
    final inStockPercentage = totalProducts > 0 ? (data.inStockCount / totalProducts) * 100 : 0.0;
    final lowStockPercentage = totalProducts > 0 ? (data.lowStockCount / totalProducts) * 100 : 0.0;
    final outOfStockPercentage = totalProducts > 0 ? (data.outOfStockCount / totalProducts) * 100 : 0.0;

    final sections = <PieChartSectionData>[];

    if (inStockPercentage > 0) {
      sections.add(
        PieChartSectionData(
          value: inStockPercentage,
          title: "${inStockPercentage.toStringAsFixed(0)}%",
          color: Colors.green,
          radius: 70,
          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    if (lowStockPercentage > 0) {
      sections.add(
        PieChartSectionData(
          value: lowStockPercentage,
          title: "${lowStockPercentage.toStringAsFixed(0)}%",
          color: Colors.orange,
          radius: 70,
          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    if (outOfStockPercentage > 0) {
      sections.add(
        PieChartSectionData(
          value: outOfStockPercentage,
          title: "${outOfStockPercentage.toStringAsFixed(0)}%",
          color: Colors.red,
          radius: 70,
          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).inventoryStatus, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sections: sections,
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                startDegreeOffset: -90,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPieLegend(Colors.green, "In Stock", data.inStockCount),
              _buildPieLegend(Colors.orange, "Low Stock", data.lowStockCount),
              _buildPieLegend(Colors.red, "Out of Stock", data.outOfStockCount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPieLegend(Color color, String label, int count) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text("$label: $count", style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
      ],
    );
  }

  Widget _buildRecentActivitiesCard(HomeDashboardData data) {
    final allActivities = <Map<String, dynamic>>[];

    for (final sale in data.recentSales) {
      allActivities.add({
        'type': 'sale',
        'title': sale.customerName ?? "Customer",
        'amount': sale.totalAmount,
        'time': 'Just now',
      });
    }

    for (final purchase in data.recentPurchases) {
      allActivities.add({
        'type': 'purchase',
        'title': purchase.supplierName ?? "Supplier",
        'amount': purchase.totalAmount,
        'time': 'Just now',
      });
    }

    allActivities.sort((a, b) => b['amount'].compareTo(a['amount']));
    final recentActivities = allActivities.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context).recentActivity, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {},
                child: Text(AppLocalizations.of(context).viewAll, style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentActivities.isEmpty)
            Center(child: Text(AppLocalizations.of(context).noRecentActivity))
          else
            ...recentActivities.map((activity) => _buildActivityItem(activity)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final isSale = activity['type'] == 'sale';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSale ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isSale ? Icons.sell_rounded : Icons.shopping_cart_rounded,
              color: isSale ? Colors.green : Colors.blue,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'],
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                ),
                Text(
                  isSale ? "Sale completed" : "Purchase made",
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatMoney(activity['amount']),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                activity['time'],
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsCard(BuildContext context, HomeDashboardData data) {
    final products = data.topProducts.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).topProducts, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (products.isEmpty)
            Center(child: Text(AppLocalizations.of(context).noProductsFound2))
          else if (ResponsiveLayout.isDesktop(context) || ResponsiveLayout.isTablet(context))
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveLayout.isDesktop(context) ? 2 : 1,
                childAspectRatio: 5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 8,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) => _buildProductItem(index + 1, products[index]),
            )
          else
            ...List.generate(products.length, (index) {
              return _buildProductItem(index + 1, products[index]);
            }),
        ],
      ),
    );
  }

  Widget _buildProductItem(int rank, dynamic product) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: rank <= 3 ? Colors.amber.shade100 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                rank.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: rank <= 3 ? Colors.amber.shade800 : Colors.grey.shade600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.inventory_2_rounded, size: 20, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName ?? "Unknown Product",
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "Sold: ${product.quantitySold} units",
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _formatNumber(product.quantitySold.toDouble()),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    final actions = [
      {"title": "New Sale", "icon": Icons.point_of_sale_rounded, "color": Colors.green, "screen": const AddSaleScreen()},
      {"title": "New Purchase", "icon": Icons.shopping_bag_rounded, "color": Colors.blue, "screen": const AddPurchaseScreen()},
      {"title": "Add Product", "icon": Icons.inventory_2_rounded, "color": Colors.orange, "screen": const AddProductScreen()},
      {"title": "Reports", "icon": Icons.bar_chart_rounded, "color": Colors.purple, "screen": const ProfitLossReportScreen()},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.primaryColor.withOpacity(0.1), color.primaryColor.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).quickActions, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: actions.map((action) {
              return SizedBox(
                width: ResponsiveLayout.isMobile(context)
                    ? (MediaQuery.of(context).size.width - 64) / 2
                    : 150,
                child: _buildActionButton(
                  context,
                  action["title"] as String,
                  action["icon"] as IconData,
                  action["color"] as Color,
                  action["screen"] as Widget,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String title, IconData icon, Color iconColor, Widget screen) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen)).then((_) {
          context.read<HomeScreenBloc>().add(const LoadHomeDashboard());
        });
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final String change;
  final Color changeColor;
  final IconData icon;
  final Color color;

  _StatItem({
    required this.title,
    required this.value,
    required this.change,
    required this.changeColor,
    required this.icon,
    required this.color,
  });
}