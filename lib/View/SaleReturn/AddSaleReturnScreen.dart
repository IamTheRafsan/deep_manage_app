import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/SaleReturn/SaleReturnBloc.dart';
import '../../Bloc/SaleReturn/SaleReturnEvent.dart';
import '../../Bloc/SaleReturn/SaleReturnState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DateInputField.dart';
import '../../Component/Inputs/SaleSearchableSelector.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Styles/AppText.dart';
import 'ViewSaleReturnScreen.dart';

class AddSaleReturnScreen extends StatefulWidget {
  const AddSaleReturnScreen({super.key});

  @override
  State<AddSaleReturnScreen> createState() => _AddSaleReturnScreenState();
}

class _AddSaleReturnScreenState extends State<AddSaleReturnScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _returnDateController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  String? saleId;
  String? saleReference;

  /// Stores the full selected sale loaded by LoadSaleById.
  SaleModel? _selectedSaleDetails;

  /// Stores the sale dropdown list from LoadSales().
  /// This prevents the list from disappearing when LoadSaleById emits SaleLoading.
  List<SaleModel> _sales = [];

  List<Map<String, dynamic>> returnItems = [];

  bool isLoading = false;
  bool isSaleDetailsLoading = false;

  @override
  void initState() {
    super.initState();
    _returnDateController.text = _formatDate(DateTime.now());
    context.read<SaleBloc>().add(LoadSales());
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SaleBloc, SaleState>(
          listener: (context, state) {
            if (state is SaleLoaded) {
              setState(() {
                _sales = state.sales.where((s) => !s.deleted).toList();
                isSaleDetailsLoading = false;
              });
            }

            if (state is SaleLoading) {
              setState(() {
                isSaleDetailsLoading = true;
              });
            }

            if (state is SaleLoadedSingle) {
              setState(() {
                _selectedSaleDetails = state.sale;
                isSaleDetailsLoading = false;
              });

              debugPrint("FULL SELECTED SALE: ${state.sale}");
              debugPrint("FULL SELECTED SALE ITEMS: ${state.sale.saleItems}");
            }

            if (state is SaleError) {
              setState(() {
                isSaleDetailsLoading = false;
              });

              WarningSnackBar.show(context, message: state.message);
            }
          },
        ),
        BlocListener<SaleReturnBloc, SaleReturnState>(
          listener: (context, state) {
            if (state is SaleReturnCreated) {
              SuccessSnackBar.show(
                context,
                message: AppLocalizations.of(context).saleReturnCreatedSuccessfully,
              );

              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (_) => const ViewSaleReturnScreen(),
                ),
                    (route) => route.isFirst,
              );
            }

            if (state is SaleReturnError) {
              WarningSnackBar.show(context, message: state.message);

              setState(() {
                isLoading = false;
              });
            }
          },
        ),
      ],
      child: GlobalScaffold(
        title: AppLocalizations.of(context).addSaleReturn,
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
          child: FormCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).saleReturnInformation, style: AppText.SubHeadingText()),
              const SizedBox(height: 16),

              TextInputField(
                controller: _referenceController,
                label: '${AppLocalizations.of(context).reference.replaceAll(' *', '')} (${AppLocalizations.of(context).optional})',
                hintText: AppLocalizations.of(context).autoGeneratedIfBlank,
              ),
              const SizedBox(height: 16),

              SaleSearchableSelector(
                selectedSaleId: saleId,
                sales: _sales,
                isLoading: _sales.isEmpty && isSaleDetailsLoading,
                onSaleSelected: (selectedSale) {
                  setState(() {
                    saleId = selectedSale.id;
                    saleReference = selectedSale.reference;
                    returnItems.clear();
                    _selectedSaleDetails = null;
                    isSaleDetailsLoading = true;
                  });

                  debugPrint("SELECTED SALE ID: $saleId");
                  debugPrint("SELECTED SALE REFERENCE: $saleReference");

                  context.read<SaleBloc>().add(
                    LoadSaleById(saleId!),
                  );
                },
              ),

              if (isSaleDetailsLoading && saleId != null) ...[
                const SizedBox(height: 8),
                Text(AppLocalizations.of(context).loadingSaleItems,
                  style: TextStyle(color: color.textMuted),
                ),
              ],

              const SizedBox(height: 16),

              DateInputField(
                controller: _returnDateController,
                label: AppLocalizations.of(context).returnDate,
              ),
              const SizedBox(height: 16),

              TextInputField(
                controller: _reasonController,
                label: AppLocalizations.of(context).reason,
                maxLines: 3,
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppLocalizations.of(context).returnItems, style: AppText.SubHeadingText()),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: _canAddReturnItem() ? _addItem : null,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ),

              if (returnItems.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: color.inputBorder),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(AppLocalizations.of(context).noReturnItemsAddedSelectASaleAndClick,
                      style: TextStyle(color: color.textMuted),
                    ),
                  ),
                ),

              ...returnItems.asMap().entries.map(
                    (e) => _itemCard(e.key, e.value),
              ),

              if (returnItems.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppLocalizations.of(context).totalReturnAmount2,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          "৳ ${_calculateTotalAmount().toStringAsFixed(2)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              PrimaryButton(
                text: isLoading ? AppLocalizations.of(context).savingEllipsis : AppLocalizations.of(context).createSaleReturn,
                onPressed: isLoading ? null : _submit,
              ),
            ],
          )),
        ),
      ),
    );
  }

  bool _canAddReturnItem() {
    if (saleId == null) return false;
    if (isSaleDetailsLoading) return false;
    if (_selectedSaleDetails == null) return false;

    final saleItems = _selectedSaleDetails!.saleItems;
    return saleItems.isNotEmpty;
  }

  Widget _itemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = (item['quantity'] as num?)?.toDouble() ?? 0.0;
    final price = (item['price'] as num?)?.toDouble() ?? 0.0;
    final total = quantity * price;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "$productName ${productCode.toString().isNotEmpty ? '($productCode)' : ''}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                  onPressed: () => _editItem(index),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => _deleteItem(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("${AppLocalizations.of(context).quantity}: $quantity"),
            Text("${AppLocalizations.of(context).price}: ৳ ${price.toStringAsFixed(2)}"),
            Text("${AppLocalizations.of(context).lblTotal}: ৳ ${total.toStringAsFixed(2)}"),
          ],
        ),
      ),
    );
  }

  void _addItem() {
    if (_selectedSaleDetails == null) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseWaitUntilSaleItemsAreLoaded,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _SaleReturnItemDialog(
        sale: _selectedSaleDetails,
        onSave: (item) {
          setState(() {
            returnItems.add(item);
          });
        },
      ),
    );
  }

  void _editItem(int index) {
    if (_selectedSaleDetails == null) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseWaitUntilSaleItemsAreLoaded,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _SaleReturnItemDialog(
        sale: _selectedSaleDetails,
        existingItem: returnItems[index],
        onSave: (item) {
          setState(() {
            returnItems[index] = item;
          });
        },
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() {
      returnItems.removeAt(index);
    });
  }

  double _calculateTotalAmount() {
    return returnItems.fold(0.0, (sum, item) {
      final quantity = (item['quantity'] as num?)?.toDouble() ?? 0.0;
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      return sum + (quantity * price);
    });
  }

  void _submit() {

    if (saleId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectSale);
      return;
    }

    if (returnItems.isEmpty) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseAddAtLeastOneReturnItem,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final now = DateTime.now();
    final ref = _referenceController.text.trim().isNotEmpty
        ? _referenceController.text.trim()
        : 'RTN-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 100000}';

    final data = {
      "reference": ref,
      "saleId": int.parse(saleId!),
      "returnDate": _returnDateController.text.trim().isEmpty
          ? _formatDate(DateTime.now())
          : _returnDateController.text.trim(),
      "reason": _reasonController.text.trim(),
      "items": returnItems.map((item) {
        return {
          "saleItemId": item['saleItemId'],
          "quantity": item['quantity'],
        };
      }).toList(),
    };

    debugPrint("SALE RETURN PAYLOAD: $data");

    context.read<SaleReturnBloc>().add(CreateSaleReturn(data));
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _returnDateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}

class _SaleReturnItemDialog extends StatefulWidget {
  final dynamic sale;
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _SaleReturnItemDialog({
    required this.sale,
    this.existingItem,
    required this.onSave,
  });

  @override
  State<_SaleReturnItemDialog> createState() => _SaleReturnItemDialogState();
}

class _SaleReturnItemDialogState extends State<_SaleReturnItemDialog> {
  int? selectedIndex;
  int? selectedSaleItemId;

  String? productName;
  String? productCode;

  double quantity = 1;
  double price = 0;
  double soldQuantity = 0;

  final TextEditingController _quantityController =
  TextEditingController(text: "1");

  @override
  void initState() {
    super.initState();

    if (widget.existingItem != null) {
      selectedSaleItemId = widget.existingItem!['saleItemId'];
      productName = widget.existingItem!['productName'];
      productCode = widget.existingItem!['productCode'];
      quantity = (widget.existingItem!['quantity'] as num).toDouble();
      price = (widget.existingItem!['price'] as num).toDouble();
      soldQuantity =
          (widget.existingItem!['soldQuantity'] as num?)?.toDouble() ??
              quantity;

      _quantityController.text = quantity.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final saleItems = widget.sale.saleItems;

    debugPrint("DIALOG SALE: ${widget.sale}");
    debugPrint("DIALOG SALE ITEMS: $saleItems");

    if (saleItems == null || saleItems.isEmpty) {
      return AlertDialog(
        title: Text(AppLocalizations.of(context).noSaleItems),
        content: Text(AppLocalizations.of(context).thisSaleHasNoItems),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).ok),
          ),
        ],
      );
    }

    if (selectedIndex == null) {
      if (widget.existingItem != null) {
        final existingSaleItemId = widget.existingItem!['saleItemId'];

        final existingIndex = saleItems.indexWhere((item) {
          final id = _extractSaleItemId(item);
          return id == existingSaleItemId;
        });

        selectedIndex = existingIndex >= 0 ? existingIndex : 0;
      } else {
        selectedIndex = 0;
      }

      _setSelectedItemFromIndex(selectedIndex!, saleItems);
    }

    return AlertDialog(
      title: Text(
        widget.existingItem == null ? AppLocalizations.of(context).addReturnItem : AppLocalizations.of(context).editReturnItem,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: selectedIndex,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).saleItem,
                border: OutlineInputBorder(),
              ),
              items: List.generate(saleItems.length, (index) {
                final item = saleItems[index];

                String name = "Unknown Product";
                String code = "";

                if (item is Map<String, dynamic>) {
                  name = (item['productName'] ??
                      item['product_name'] ??
                      item['name'] ??
                      "Unknown Product")
                      .toString();

                  code = (item['productCode'] ??
                      item['product_code'] ??
                      item['code'] ??
                      "")
                      .toString();
                } else {
                  name = item.productName ?? "Unknown Product";
                  code = item.productCode ?? "";
                }

                return DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    "$name ${code.toString().isNotEmpty ? '($code)' : ''}",
                  ),
                );
              }),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedIndex = value;
                  _setSelectedItemFromIndex(value, saleItems);
                  quantity = 1;
                  _quantityController.text = "1";
                });
              },
            ),

            const SizedBox(height: 16),

            TextInputField(
              controller: _quantityController,
              label: AppLocalizations.of(context).returnQuantity,
              keyboardType: TextInputType.number,
              onChanged: (v) {
                quantity = double.tryParse(v) ?? 0;
              },
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Sold Quantity: $soldQuantity",
                style: TextStyle(color: color.textMuted),
              ),
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${AppLocalizations.of(context).lblSaleItemId}: ${selectedSaleItemId ?? 'Not found'}",
                style: TextStyle(
                  color: selectedSaleItemId == null
                      ? Colors.red
                      : color.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        ElevatedButton(
          onPressed: () {
            quantity = double.tryParse(_quantityController.text.trim()) ?? 0;

            if (selectedSaleItemId == null) {
              final selectedItem = saleItems[selectedIndex ?? 0];

              debugPrint("SALE ITEM ID NOT FOUND FOR ITEM: $selectedItem");

              WarningSnackBar.show(
                context,
                message: AppLocalizations.of(context).saleItemIdNotFoundCheckSaleItemIdInApiModel,
              );
              return;
            }

            if (quantity <= 0) {
              WarningSnackBar.show(
                context,
                message: AppLocalizations.of(context).quantityMustBeGreaterThan0,
              );
              return;
            }

            if (quantity > soldQuantity) {
              WarningSnackBar.show(
                context,
                message: AppLocalizations.of(context).returnQuantityCannotBeGreaterThanSoldQuantity,
              );
              return;
            }

            widget.onSave({
              "saleItemId": selectedSaleItemId,
              "productName": productName ?? "Unknown Product",
              "productCode": productCode ?? "",
              "quantity": quantity,
              "price": price,
              "soldQuantity": soldQuantity,
            });

            Navigator.pop(context);
          },
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }

  void _setSelectedItemFromIndex(int index, dynamic saleItems) {
    final item = saleItems[index];

    selectedSaleItemId = _extractSaleItemId(item);

    if (item is Map<String, dynamic>) {
      productName = (item['productName'] ??
          item['product_name'] ??
          item['name'] ??
          "Unknown Product")
          .toString();

      productCode = (item['productCode'] ??
          item['product_code'] ??
          item['code'] ??
          "")
          .toString();

      price = double.tryParse(
        (item['price'] ??
            item['salePrice'] ??
            item['sale_price'] ??
            0)
            .toString(),
      ) ??
          0.0;

      soldQuantity = double.tryParse(
        (item['quantity'] ?? 0).toString(),
      ) ??
          0.0;
    } else {
      productName = item.productName ?? "Unknown Product";
      productCode = item.productCode ?? "";
      price = item.price ?? 0.0;
      soldQuantity = item.quantity ?? 0.0;
    }

    debugPrint("SELECTED SALE ITEM: $item");
    debugPrint("SELECTED SALE ITEM ID: $selectedSaleItemId");
  }

  int? _extractSaleItemId(dynamic item) {
    dynamic id;

    if (item is Map<String, dynamic>) {
      id = item['id'] ?? item['saleItemId'] ?? item['sale_item_id'];
    } else {
      try {
        id = item.id;
      } catch (_) {
        id = null;
      }
    }

    if (id == null) return null;
    return int.tryParse(id.toString());
  }



  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }
}