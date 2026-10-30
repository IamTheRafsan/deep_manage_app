import 'package:flutter/material.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Styles/Color.dart';
import '../../l10n/app_localizations.dart';

/// An interactive, searchable sale selector tile that opens a bottom sheet
/// with real-time search filtering across sale reference, customer name, outlet, date, and status.
/// Built to comfortably handle 500-1000+ sales without dropdown lag.
class SaleSearchableSelector extends StatelessWidget {
  final String? selectedSaleId;
  final List<SaleModel> sales;
  final ValueChanged<SaleModel> onSaleSelected;
  final String? label;
  final String? hintText;
  final bool isLoading;

  const SaleSearchableSelector({
    super.key,
    required this.selectedSaleId,
    required this.sales,
    required this.onSaleSelected,
    this.label,
    this.hintText,
    this.isLoading = false,
  });

  void _showSelectionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SaleSelectionSheet(
        sales: sales,
        selectedSaleId: selectedSaleId,
        onSaleSelected: onSaleSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final effectiveLabel = label ?? l.sale2;

    SaleModel? selectedSale;
    if (selectedSaleId != null) {
      selectedSale = sales.where((s) => s.id == selectedSaleId).firstOrNull;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (effectiveLabel.isNotEmpty) ...[
          Text(
            effectiveLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 6),
        ],
        InkWell(
          onTap: isLoading ? null : () => _showSelectionModal(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selectedSale != null
                  ? color.primaryColor.withValues(alpha: 0.04)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selectedSale != null ? color.primaryColor : Colors.grey.shade300,
                width: selectedSale != null ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: selectedSale != null
                      ? color.primaryColor.withValues(alpha: 0.15)
                      : Colors.grey.shade200,
                  child: Icon(
                    Icons.point_of_sale_rounded,
                    size: 18,
                    color: selectedSale != null ? color.primaryColor : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: isLoading
                      ? const Row(
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Loading...',
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        )
                      : selectedSale != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedSale.reference.isNotEmpty
                                      ? selectedSale.reference
                                      : 'Sale #${selectedSale.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    'Customer: ${selectedSale.customerName ?? 'Walk-in'}',
                                    if (selectedSale.saleDate != null && selectedSale.saleDate!.isNotEmpty)
                                      selectedSale.saleDate!,
                                    'BDT ${(selectedSale.totalAmount ?? 0).toStringAsFixed(2)}',
                                  ].join(' • '),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            )
                          : Text(
                              hintText ?? 'Tap to search and select sale...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                            ),
                ),
                Icon(
                  selectedSale != null ? Icons.swap_vert_rounded : Icons.search,
                  color: selectedSale != null ? color.primaryColor : Colors.grey.shade400,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SaleSelectionSheet extends StatefulWidget {
  final List<SaleModel> sales;
  final String? selectedSaleId;
  final ValueChanged<SaleModel> onSaleSelected;

  const _SaleSelectionSheet({
    required this.sales,
    required this.selectedSaleId,
    required this.onSaleSelected,
  });

  @override
  State<_SaleSelectionSheet> createState() => _SaleSelectionSheetState();
}

class _SaleSelectionSheetState extends State<_SaleSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filteredSales = query.isEmpty
        ? widget.sales
        : widget.sales.where((s) {
            final ref = s.reference.toLowerCase();
            final id = s.id.toLowerCase();
            final customer = (s.customerName ?? '').toLowerCase();
            final outlet = (s.outletName ?? '').toLowerCase();
            final date = (s.saleDate ?? '').toLowerCase();
            final status = (s.paymentStatus ?? '').toLowerCase();
            return ref.contains(query) ||
                id.contains(query) ||
                customer.contains(query) ||
                outlet.contains(query) ||
                date.contains(query) ||
                status.contains(query);
          }).toList();

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final targetHeight = keyboardHeight > 0 ? (screenHeight * 0.90) : (screenHeight * 0.85);

    return Container(
      height: targetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Drag Handle
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.point_of_sale_rounded, color: color.primaryColor, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.selectSale,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${filteredSales.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: color.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'Search by reference, customer, outlet, date...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: color.primaryColor, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            const Divider(height: 16, thickness: 0.8),

            // Sales List
            Expanded(
              child: filteredSales.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.point_of_sale_outlined, size: 36, color: Colors.grey.shade400),
                            const SizedBox(height: 6),
                            Text(
                              query.isEmpty
                                  ? 'No sales available'
                                  : 'No sales found matching "$query"',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredSales.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        indent: 64,
                        color: Colors.grey.shade200,
                      ),
                      itemBuilder: (ctx, idx) {
                        final s = filteredSales[idx];
                        final isSelected = s.id == widget.selectedSaleId;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? color.primaryColor
                                : color.primaryColor.withValues(alpha: 0.12),
                            child: Icon(
                              Icons.point_of_sale_rounded,
                              size: 20,
                              color: isSelected ? Colors.white : color.primaryColor,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.reference.isNotEmpty ? s.reference : 'Sale #${s.id}',
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (s.paymentStatus != null && s.paymentStatus!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: s.paymentStatus?.toUpperCase() == 'PAID'
                                        ? Colors.green.shade50
                                        : Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: s.paymentStatus?.toUpperCase() == 'PAID'
                                          ? Colors.green.shade300
                                          : Colors.amber.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    s.paymentStatus!.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: s.paymentStatus?.toUpperCase() == 'PAID'
                                          ? Colors.green.shade800
                                          : Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            [
                              'Customer: ${s.customerName ?? 'Walk-in'}',
                              if (s.saleDate != null && s.saleDate!.isNotEmpty)
                                'Date: ${s.saleDate}',
                              if (s.outletName != null && s.outletName!.isNotEmpty)
                                'Outlet: ${s.outletName}',
                              'Total: BDT ${(s.totalAmount ?? 0).toStringAsFixed(2)}',
                            ].join(' • '),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: color.primaryColor, size: 22)
                              : null,
                          onTap: () {
                            widget.onSaleSelected(s);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
