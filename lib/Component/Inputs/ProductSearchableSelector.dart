import 'package:flutter/material.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Styles/Color.dart';
import '../../l10n/app_localizations.dart';

/// An interactive, searchable product selector tile that opens a bottom sheet
/// with real-time search filtering across name, product code, barcode, and category.
/// Designed specifically to handle 500-1000+ products seamlessly without dropdown lag.
class ProductSearchableSelector extends StatelessWidget {
  final String? selectedProductId;
  final List<ProductModel> products;
  final Map<String, double>? stockMap;
  final String? stockLabel;
  final String? label;
  final String? hintText;
  final bool isSale;
  final ValueChanged<ProductModel> onProductSelected;

  const ProductSearchableSelector({
    super.key,
    required this.selectedProductId,
    required this.products,
    this.stockMap,
    this.stockLabel,
    this.label,
    this.hintText,
    this.isSale = true,
    required this.onProductSelected,
  });

  void _showSelectionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProductSelectionSheet(
        products: products,
        selectedProductId: selectedProductId,
        stockMap: stockMap,
        stockLabel: stockLabel,
        isSale: isSale,
        onProductSelected: onProductSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final effectiveLabel = label ?? l.product2;

    ProductModel? selectedProduct;
    if (selectedProductId != null) {
      selectedProduct = products.where((p) => p.id == selectedProductId).firstOrNull;
    }

    final double stock = (selectedProduct != null && stockMap != null)
        ? (stockMap![selectedProduct.id] ?? 0.0)
        : (selectedProduct?.stock ?? 0.0);
    final int stockDp = stock.truncateToDouble() == stock ? 0 : 2;
    final bool isOut = isSale && stockMap != null && stock <= 0;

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
          onTap: () => _showSelectionModal(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selectedProduct != null
                  ? color.primaryColor.withValues(alpha: 0.04)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selectedProduct != null
                    ? (isOut ? Colors.red.shade400 : color.primaryColor)
                    : Colors.grey.shade300,
                width: selectedProduct != null ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: selectedProduct != null
                      ? (isOut
                          ? Colors.red.shade100
                          : color.primaryColor.withValues(alpha: 0.15))
                      : Colors.grey.shade200,
                  child: Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: selectedProduct != null
                        ? (isOut ? Colors.red : color.primaryColor)
                        : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: selectedProduct != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedProduct.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isOut ? Colors.red.shade900 : Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (selectedProduct.code.isNotEmpty)
                                  'Code: ${selectedProduct.code}',
                                if (stockMap != null)
                                  '${stockLabel ?? 'Stock'}: ${stock.toStringAsFixed(stockDp)}${isOut ? ' [OUT]' : ''}',
                                if (isSale)
                                  'Price: BDT ${selectedProduct.price.toStringAsFixed(2)}'
                                else
                                  'Cost: BDT ${(selectedProduct.costPrice ?? selectedProduct.price).toStringAsFixed(2)}',
                              ].join(' • '),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isOut ? Colors.red.shade700 : Colors.grey.shade600,
                                fontWeight: isOut ? FontWeight.bold : FontWeight.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )
                      : Text(
                          hintText ?? 'Tap to search and select product...',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                ),
                Icon(
                  selectedProduct != null ? Icons.swap_vert_rounded : Icons.search,
                  color: selectedProduct != null ? color.primaryColor : Colors.grey.shade400,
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

class _ProductSelectionSheet extends StatefulWidget {
  final List<ProductModel> products;
  final String? selectedProductId;
  final Map<String, double>? stockMap;
  final String? stockLabel;
  final bool isSale;
  final ValueChanged<ProductModel> onProductSelected;

  const _ProductSelectionSheet({
    required this.products,
    required this.selectedProductId,
    this.stockMap,
    this.stockLabel,
    required this.isSale,
    required this.onProductSelected,
  });

  @override
  State<_ProductSelectionSheet> createState() => _ProductSelectionSheetState();
}

class _ProductSelectionSheetState extends State<_ProductSelectionSheet> {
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

    final filteredProducts = query.isEmpty
        ? widget.products
        : widget.products.where((p) {
            final name = p.name.toLowerCase();
            final code = p.code.toLowerCase();
            final barcode = (p.barcode ?? '').toLowerCase();
            final brand = (p.brandName ?? '').toLowerCase();
            final category = (p.categoryName ?? '').toLowerCase();
            return name.contains(query) ||
                code.contains(query) ||
                barcode.contains(query) ||
                brand.contains(query) ||
                category.contains(query);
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
                  const Icon(Icons.inventory_2_rounded, color: color.primaryColor, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.selectProduct,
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
                            '${filteredProducts.length}',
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
                  hintText: 'Search by name, code or barcode...',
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

            // Product List
            Expanded(
              child: filteredProducts.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 36, color: Colors.grey.shade400),
                            const SizedBox(height: 6),
                            Text(
                              query.isEmpty
                                  ? 'No products available'
                                  : 'No products found matching "$query"',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredProducts.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        indent: 64,
                        color: Colors.grey.shade200,
                      ),
                      itemBuilder: (ctx, idx) {
                        final p = filteredProducts[idx];
                        final isSelected = p.id == widget.selectedProductId;
                        final double stock = widget.stockMap != null
                            ? (widget.stockMap![p.id] ?? 0.0)
                            : p.stock;
                        final bool isOut = widget.isSale && widget.stockMap != null && stock <= 0;
                        final int stockDp = stock.truncateToDouble() == stock ? 0 : 2;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? color.primaryColor
                                : (isOut
                                    ? Colors.red.shade50
                                    : color.primaryColor.withValues(alpha: 0.12)),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              size: 20,
                              color: isSelected
                                  ? Colors.white
                                  : (isOut ? Colors.red : color.primaryColor),
                            ),
                          ),
                          title: Text(
                            p.name,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              fontSize: 14,
                              color: isOut ? Colors.red.shade900 : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (p.code.isNotEmpty) 'Code: ${p.code}',
                              if (widget.stockMap != null)
                                '${widget.stockLabel ?? 'Stock'}: ${stock.toStringAsFixed(stockDp)}${isOut ? ' [OUT]' : ''}',
                              if (widget.isSale)
                                'BDT ${p.price.toStringAsFixed(2)}'
                              else
                                'Cost: BDT ${(p.costPrice ?? p.price).toStringAsFixed(2)}',
                            ].join(' • '),
                            style: TextStyle(
                              fontSize: 12,
                              color: isOut ? Colors.red.shade700 : Colors.grey.shade700,
                              fontWeight: isOut ? FontWeight.bold : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: color.primaryColor, size: 22)
                              : null,
                          onTap: () {
                            widget.onProductSelected(p);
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
