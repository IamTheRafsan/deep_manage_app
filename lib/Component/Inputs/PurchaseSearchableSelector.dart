import 'package:flutter/material.dart';
import '../../Model/Purchase/PurchaseModel.dart';
import '../../Styles/Color.dart';
import '../../l10n/app_localizations.dart';

/// An interactive, searchable purchase selector tile that opens a bottom sheet
/// with real-time search filtering across purchase reference, supplier, date, and warehouse.
/// Built to comfortably handle 500-1000+ purchases without dropdown lag.
class PurchaseSearchableSelector extends StatelessWidget {
  final String? selectedPurchaseId;
  final List<PurchaseModel> purchases;
  final ValueChanged<PurchaseModel> onPurchaseSelected;
  final String? label;
  final String? hintText;
  final bool isLoading;

  const PurchaseSearchableSelector({
    super.key,
    required this.selectedPurchaseId,
    required this.purchases,
    required this.onPurchaseSelected,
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
      builder: (ctx) => _PurchaseSelectionSheet(
        purchases: purchases,
        selectedPurchaseId: selectedPurchaseId,
        onPurchaseSelected: onPurchaseSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final effectiveLabel = label ?? l.selectPurchase;

    PurchaseModel? selectedPurchase;
    if (selectedPurchaseId != null) {
      selectedPurchase = purchases.where((p) => p.id == selectedPurchaseId).firstOrNull;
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
              color: selectedPurchase != null
                  ? color.primaryColor.withValues(alpha: 0.04)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selectedPurchase != null ? color.primaryColor : Colors.grey.shade300,
                width: selectedPurchase != null ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: selectedPurchase != null
                      ? color.primaryColor.withValues(alpha: 0.15)
                      : Colors.grey.shade200,
                  child: Icon(
                    Icons.receipt_long_rounded,
                    size: 18,
                    color: selectedPurchase != null ? color.primaryColor : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: isLoading
                      ? Row(
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Loading...',
                              style: TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        )
                      : selectedPurchase != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedPurchase.reference.isNotEmpty
                                      ? selectedPurchase.reference
                                      : 'Purchase #${selectedPurchase.id}',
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
                                    if (selectedPurchase.supplierName != null &&
                                        selectedPurchase.supplierName!.isNotEmpty)
                                      selectedPurchase.supplierName!,
                                    if (selectedPurchase.purchaseDate != null &&
                                        selectedPurchase.purchaseDate!.isNotEmpty)
                                      selectedPurchase.purchaseDate!,
                                    'BDT ${(selectedPurchase.totalAmount ?? 0).toStringAsFixed(2)}',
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
                              hintText ?? 'Tap to search and select purchase...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                            ),
                ),
                Icon(
                  selectedPurchase != null ? Icons.swap_vert_rounded : Icons.search,
                  color: selectedPurchase != null ? color.primaryColor : Colors.grey.shade400,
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

class _PurchaseSelectionSheet extends StatefulWidget {
  final List<PurchaseModel> purchases;
  final String? selectedPurchaseId;
  final ValueChanged<PurchaseModel> onPurchaseSelected;

  const _PurchaseSelectionSheet({
    required this.purchases,
    required this.selectedPurchaseId,
    required this.onPurchaseSelected,
  });

  @override
  State<_PurchaseSelectionSheet> createState() => _PurchaseSelectionSheetState();
}

class _PurchaseSelectionSheetState extends State<_PurchaseSelectionSheet> {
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

    final filteredPurchases = query.isEmpty
        ? widget.purchases
        : widget.purchases.where((p) {
            final ref = p.reference.toLowerCase();
            final id = p.id.toLowerCase();
            final supplier = (p.supplierName ?? '').toLowerCase();
            final warehouse = (p.warehouseName ?? '').toLowerCase();
            final date = (p.purchaseDate ?? '').toLowerCase();
            final status = (p.paymentStatus ?? '').toLowerCase();
            return ref.contains(query) ||
                id.contains(query) ||
                supplier.contains(query) ||
                warehouse.contains(query) ||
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
                  const Icon(Icons.receipt_long_rounded, color: color.primaryColor, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.selectPurchase,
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
                            '${filteredPurchases.length}',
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
                  hintText: 'Search by reference, supplier, date, warehouse...',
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

            // Purchases List
            Expanded(
              child: filteredPurchases.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 36, color: Colors.grey.shade400),
                            const SizedBox(height: 6),
                            Text(
                              query.isEmpty
                                  ? 'No purchases available'
                                  : 'No purchases found matching "$query"',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredPurchases.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        indent: 64,
                        color: Colors.grey.shade200,
                      ),
                      itemBuilder: (ctx, idx) {
                        final p = filteredPurchases[idx];
                        final isSelected = p.id == widget.selectedPurchaseId;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? color.primaryColor
                                : color.primaryColor.withValues(alpha: 0.12),
                            child: Icon(
                              Icons.receipt_long_outlined,
                              size: 20,
                              color: isSelected ? Colors.white : color.primaryColor,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.reference.isNotEmpty ? p.reference : 'Purchase #${p.id}',
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (p.paymentStatus != null && p.paymentStatus!.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: p.paymentStatus?.toUpperCase() == 'PAID'
                                        ? Colors.green.shade50
                                        : Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: p.paymentStatus?.toUpperCase() == 'PAID'
                                          ? Colors.green.shade300
                                          : Colors.amber.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    p.paymentStatus!.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: p.paymentStatus?.toUpperCase() == 'PAID'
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
                              if (p.supplierName != null && p.supplierName!.isNotEmpty)
                                'Supplier: ${p.supplierName}',
                              if (p.purchaseDate != null && p.purchaseDate!.isNotEmpty)
                                'Date: ${p.purchaseDate}',
                              'Total: BDT ${(p.totalAmount ?? 0).toStringAsFixed(2)}',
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
                            widget.onPurchaseSelected(p);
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
