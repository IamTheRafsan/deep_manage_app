import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/StockReport/StockReportBloc.dart';
import '../../Bloc/StockReport/StockReportEvent.dart';
import '../../Bloc/StockReport/StockReportState.dart';
import '../../Model/StockReport/StockReportModel.dart';

class StockReportScreen extends StatefulWidget {
  const StockReportScreen({super.key});

  @override
  State<StockReportScreen> createState() => _StockReportScreenState();
}

class _StockReportScreenState extends State<StockReportScreen> {
  String selectedFilter = "ALL";

  final TextEditingController brandIdController = TextEditingController();
  final TextEditingController categoryIdController = TextEditingController();
  final TextEditingController thresholdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<StockReportBloc>().add(LoadAllProductsStockReport());
  }

  @override
  void dispose() {
    brandIdController.dispose();
    categoryIdController.dispose();
    thresholdController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  void _loadReport() {
    if (selectedFilter == "ALL") {
      context.read<StockReportBloc>().add(LoadAllProductsStockReport());
    } else if (selectedFilter == "LOW_STOCK") {
      final threshold = double.tryParse(thresholdController.text.trim()) ?? 10;
      context.read<StockReportBloc>().add(
        LoadLowStockReport(threshold: threshold),
      );
    } else if (selectedFilter == "OUT_OF_STOCK") {
      context.read<StockReportBloc>().add(LoadOutOfStockReport());
    } else if (selectedFilter == "AVAILABLE") {
      context.read<StockReportBloc>().add(
        LoadStockByStatus(status: "AVAILABLE"),
      );
    } else if (selectedFilter == "BY_BRAND") {
      final brandId = int.tryParse(brandIdController.text.trim());

      if (brandId == null) return;

      context.read<StockReportBloc>().add(
        LoadStockByBrand(brandId: brandId),
      );
    } else if (selectedFilter == "BY_CATEGORY") {
      final categoryId = int.tryParse(categoryIdController.text.trim());

      if (categoryId == null) return;

      context.read<StockReportBloc>().add(
        LoadStockByCategory(categoryId: categoryId),
      );
    } else if (selectedFilter == "BY_BRAND_CATEGORY") {
      final brandId = int.tryParse(brandIdController.text.trim());
      final categoryId = int.tryParse(categoryIdController.text.trim());

      if (brandId == null || categoryId == null) return;

      context.read<StockReportBloc>().add(
        LoadStockByBrandAndCategory(
          brandId: brandId,
          categoryId: categoryId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Stock Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<StockReportBloc, StockReportState>(
              builder: (context, state) {
                if (state is StockReportLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is StockReportError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppText.BodyText(),
                    ),
                  );
                }

                if (state is StockReportLoaded) {
                  final report = state.report;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _headerCard(report),

                        const SizedBox(height: 28),

                        Text(
                          "Filter Report",
                          style: AppText.SubHeadingText(),
                        ),
                        const SizedBox(height: 12),

                        _filterCard(),

                        const SizedBox(height: 28),

                        Text(
                          "Stock Summary",
                          style: AppText.SubHeadingText(),
                        ),
                        const SizedBox(height: 16),

                        InfoCard(
                          icon: Icons.inventory_2_outlined,
                          title: "Total Products",
                          value: report.totalProducts.toString(),
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.warehouse_outlined,
                          title: "Total Stock Quantity",
                          value: report.totalStockQuantity.toStringAsFixed(2),
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.account_balance_wallet_outlined,
                          title: "Total Stock Value",
                          value: _money(report.totalStockValue),
                        ),

                        const SizedBox(height: 28),

                        Text(
                          "Products",
                          style: AppText.SubHeadingText(),
                        ),
                        const SizedBox(height: 12),

                        if (report.products.isEmpty)
                          InfoCard(
                            icon: Icons.inventory_outlined,
                            title: "Products",
                            value: "No product found",
                          )
                        else
                          Column(
                            children: report.products.map((product) {
                              return _productCard(product);
                            }).toList(),
                          ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                }

                return const Center(
                  child: Text("No stock report available"),
                );
              },
            ),
          ),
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
          DropdownButtonFormField<String>(
            value: selectedFilter,
            decoration: const InputDecoration(
              labelText: "Select Filter",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: "ALL",
                child: Text("All Products"),
              ),
              DropdownMenuItem(
                value: "LOW_STOCK",
                child: Text("Low Stock"),
              ),
              DropdownMenuItem(
                value: "OUT_OF_STOCK",
                child: Text("Out Of Stock"),
              ),
              DropdownMenuItem(
                value: "AVAILABLE",
                child: Text("Available"),
              ),
              DropdownMenuItem(
                value: "BY_BRAND",
                child: Text("By Brand"),
              ),
              DropdownMenuItem(
                value: "BY_CATEGORY",
                child: Text("By Category"),
              ),
              DropdownMenuItem(
                value: "BY_BRAND_CATEGORY",
                child: Text("By Brand + Category"),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedFilter = value;
              });
            },
          ),

          if (selectedFilter == "LOW_STOCK") ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: thresholdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Threshold",
                hintText: "Default 10",
                border: OutlineInputBorder(),
              ),
            ),
          ],

          if (selectedFilter == "BY_BRAND" ||
              selectedFilter == "BY_BRAND_CATEGORY") ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: brandIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Brand ID",
                border: OutlineInputBorder(),
              ),
            ),
          ],

          if (selectedFilter == "BY_CATEGORY" ||
              selectedFilter == "BY_BRAND_CATEGORY") ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: categoryIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Category ID",
                border: OutlineInputBorder(),
              ),
            ),
          ],

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loadReport,
              icon: const Icon(Icons.search),
              label: const Text("Apply Filter"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCard(StockReportModel report) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.primaryColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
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
                  "Current Stock Value",
                  style: AppText.BodyText(),
                ),
                const SizedBox(height: 4),
                Text(
                  _money(report.totalStockValue),
                  style: AppText.HeadingText(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(StockProductModel product) {
    final bool isLowStock = product.status == "LOW_STOCK";
    final bool isOutOfStock = product.status == "OUT_OF_STOCK";

    Color statusColor = color.primaryColor;
    IconData statusIcon = Icons.check_circle_outline;

    if (isLowStock) {
      statusColor = Colors.orange;
      statusIcon = Icons.warning_amber_outlined;
    }

    if (isOutOfStock) {
      statusColor = Colors.red;
      statusIcon = Icons.cancel_outlined;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: statusColor.withOpacity(0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: AppText.SubHeadingText(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Code: ${product.code}",
                      style: AppText.BodyText(),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _detailRow(
            icon: Icons.business_outlined,
            title: "Brand",
            value: product.brand?.name ?? "N/A",
          ),
          const SizedBox(height: 8),

          _detailRow(
            icon: Icons.category_outlined,
            title: "Category",
            value: product.category?.name ?? "N/A",
          ),
          const SizedBox(height: 8),

          _detailRow(
            icon: Icons.info_outline,
            title: "Status",
            value: product.status,
          ),
          const SizedBox(height: 8),

          _detailRow(
            icon: Icons.price_change_outlined,
            title: "Price",
            value: _money(product.price),
          ),
          const SizedBox(height: 8),

          _detailRow(
            icon: Icons.warehouse_outlined,
            title: "Stock",
            value: product.stock.toStringAsFixed(2),
          ),

          if (product.description != null &&
              product.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _detailRow(
              icon: Icons.description_outlined,
              title: "Description",
              value: product.description!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: color.primaryColor,
        ),
        const SizedBox(width: 8),
        Text(
          "$title: ",
          style: AppText.BodyText(),
        ),
        Expanded(
          child: Text(
            value,
            style: AppText.BodyText(),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}