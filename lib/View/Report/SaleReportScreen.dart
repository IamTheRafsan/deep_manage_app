import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/SaleReport/SaleReportBloc.dart';
import '../../Bloc/SaleReport/SaleReportEvent.dart';
import '../../Bloc/SaleReport/SaleReportState.dart';
import '../../Model/SaleReport/SaleReportModel.dart';

class SaleReportScreen extends StatefulWidget {
  const SaleReportScreen({super.key});

  @override
  State<SaleReportScreen> createState() => _SaleReportScreenState();
}

class _SaleReportScreenState extends State<SaleReportScreen> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _filterValueController = TextEditingController();

  String _selectedFilter = "All";

  final List<String> _filters = [
    "All",
    "Date Range",
    "Outlet",
    "Customer",
    "Sold By",
    "Product",
    "Payment Type",
  ];

  @override
  void initState() {
    super.initState();
    context.read<SaleReportBloc>().add(LoadAllSaleReports());
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  void _loadReport() {
    final startDate = _startDateController.text.trim();
    final endDate = _endDateController.text.trim();
    final value = _filterValueController.text.trim();

    switch (_selectedFilter) {
      case "All":
        context.read<SaleReportBloc>().add(LoadAllSaleReports());
        break;

      case "Date Range":
        if (startDate.isEmpty || endDate.isEmpty) {
          _showMessage("Please enter start date and end date");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsByDate(
            startDate: startDate,
            endDate: endDate,
          ),
        );
        break;

      case "Outlet":
        final outletId = int.tryParse(value);

        if (outletId == null) {
          _showMessage("Please enter a valid outlet ID");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsByOutlet(outletId),
        );
        break;

      case "Customer":
        if (value.isEmpty) {
          _showMessage("Please enter customer ID");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsByCustomer(value),
        );
        break;

      case "Sold By":
        if (value.isEmpty) {
          _showMessage("Please enter sold by ID");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsBySoldBy(value),
        );
        break;

      case "Product":
        final productId = int.tryParse(value);

        if (productId == null) {
          _showMessage("Please enter a valid product ID");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsByProduct(productId),
        );
        break;

      case "Payment Type":
        final paymentTypeId = int.tryParse(value);

        if (paymentTypeId == null) {
          _showMessage("Please enter a valid payment type ID");
          return;
        }

        context.read<SaleReportBloc>().add(
          LoadSaleReportsByPaymentType(paymentTypeId),
        );
        break;
    }
  }

  void _clearFilter() {
    setState(() {
      _selectedFilter = "All";
      _startDateController.clear();
      _endDateController.clear();
      _filterValueController.clear();
    });

    context.read<SaleReportBloc>().add(LoadAllSaleReports());
  }

  String _getInputLabel() {
    switch (_selectedFilter) {
      case "Outlet":
        return "Outlet ID";
      case "Customer":
        return "Customer ID";
      case "Sold By":
        return "Sold By ID";
      case "Product":
        return "Product ID";
      case "Payment Type":
        return "Payment Type ID";
      default:
        return "Value";
    }
  }

  String _getInputHint() {
    switch (_selectedFilter) {
      case "Outlet":
        return "Enter outlet id";
      case "Customer":
        return "Enter customer id";
      case "Sold By":
        return "Enter salesperson id";
      case "Product":
        return "Enter product id";
      case "Payment Type":
        return "Enter payment type id";
      default:
        return "Enter value";
    }
  }

  TextInputType _getInputType() {
    if (_selectedFilter == "Outlet" ||
        _selectedFilter == "Product" ||
        _selectedFilter == "Payment Type") {
      return TextInputType.number;
    }

    return TextInputType.text;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Sale Report",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<SaleReportBloc, SaleReportState>(
        builder: (context, state) {
          if (state is SaleReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SaleReportError) {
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

          if (state is SaleReportLoaded) {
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

                  const ReportSectionTitle(title: "Sale Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Sales",
                    value: report.totalSales.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.attach_money_outlined,
                    title: "Total Revenue",
                    value: _money(report.totalRevenue),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.shopping_cart_outlined,
                    title: "Total Quantity",
                    value: report.totalQuantity.toStringAsFixed(2),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Sales List"),
                  const SizedBox(height: 16),

                  if (report.sales.isEmpty)
                    InfoCard(
                      icon: Icons.info_outline,
                      title: "Sales",
                      value: "No sale report found",
                    )
                  else
                    Column(
                      children: report.sales.map((sale) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _saleCard(sale),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(
            child: Text("No sale report available"),
          );
        },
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
          Text("Filter Report", style: AppText.SubHeadingText()),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedFilter,
            decoration: InputDecoration(
              labelText: "Filter Type",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: _filters.map((filter) {
              return DropdownMenuItem<String>(
                value: filter,
                child: Text(filter),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _selectedFilter = value;
                _startDateController.clear();
                _endDateController.clear();
                _filterValueController.clear();
              });
            },
          ),

          const SizedBox(height: 16),

          if (_selectedFilter == "Date Range") ...[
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
          ],

          if (_selectedFilter != "All" && _selectedFilter != "Date Range") ...[
            TextInputField(
              controller: _filterValueController,
              label: _getInputLabel(),
              hintText: _getInputHint(),
              keyboardType: _getInputType(),
            ),
          ],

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

  Widget _headerCard(SaleReportResponseModel report) {
    return ReportHeaderCard(
      icon: Icons.point_of_sale_outlined,
      title: "Total Revenue",
      value: _money(report.totalRevenue),
      borderColor: Colors.green,
      iconBackgroundColor: Colors.green,
    );
  }

  Widget _saleCard(SaleReportSaleModel sale) {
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
          sale.reference ?? "Sale #${sale.id}",
          style: AppText.SubHeadingText(),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            "${sale.saleDate ?? "-"} • ${sale.customerName ?? "Unknown Customer"}",
            style: AppText.BodyText(),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _money(sale.totalRevenue),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Qty: ${sale.totalQuantity.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        children: [
          _saleInfoSection(sale),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 18),
              const SizedBox(width: 8),
              Text(
                "Items",
                style: AppText.SubHeadingText(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (sale.items.isEmpty)
            InfoCard(
              icon: Icons.info_outline,
              title: "Items",
              value: "No items found",
            )
          else
            Column(
              children: sale.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _itemCard(item),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _saleInfoSection(SaleReportSaleModel sale) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _infoRow("Sale ID", sale.id.toString()),
          _infoRow("Reference", sale.reference ?? "-"),
          _infoRow("Sale Date", sale.saleDate ?? "-"),
          _infoRow("Customer", sale.customerName ?? "-"),
          _infoRow("Customer ID", sale.customerId ?? "-"),
          _infoRow("Sold By", sale.soldByName ?? "-"),
          _infoRow("Sold By ID", sale.soldById ?? "-"),
          _infoRow("Outlet", sale.outletName ?? "-"),
          _infoRow("Payment", sale.paymentTypeName ?? "-"),
          _infoRow("Total Quantity", sale.totalQuantity.toStringAsFixed(2)),
          _infoRow("Total Revenue", _money(sale.totalRevenue)),
        ],
      ),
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

  Widget _itemCard(SaleReportItemModel item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 20,
            child: Icon(Icons.inventory_2_outlined, size: 20),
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
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Code: ${item.productCode ?? "-"}",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Brand: ${item.brandName ?? "-"}",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Category: ${item.categoryName ?? "-"}",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(item.total),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "${item.quantity.toStringAsFixed(2)} × ${_money(item.price)}",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _filterValueController.dispose();
    super.dispose();
  }
}