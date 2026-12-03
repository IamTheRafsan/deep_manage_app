import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';

class UpdateSaleReturnScreen extends StatefulWidget {
  final int saleReturnId;

  const UpdateSaleReturnScreen({
    super.key,
    required this.saleReturnId,
  });

  @override
  State<UpdateSaleReturnScreen> createState() => _UpdateSaleReturnScreenState();
}

class _UpdateSaleReturnScreenState extends State<UpdateSaleReturnScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _returnDateController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  String? saleId;
  String? saleReference;

  dynamic selectedSaleDetails;

  List<Map<String, Object?>> returnItems = <Map<String, Object?>>[];

  bool isLoading = false;
  bool initialDataLoaded = false;
  bool saleDetailsLoaded = false;

  @override
  void initState() {
    super.initState();
    context.read<SaleReturnBloc>().add(
      LoadSaleReturnById(widget.saleReturnId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SaleReturnBloc, SaleReturnState>(
          listener: (context, state) {
            if (state is SaleReturnLoadedSingle && !initialDataLoaded) {
              final saleReturn = state.saleReturn;

              _referenceController.text = saleReturn.reference;
              _returnDateController.text = saleReturn.returnDate ?? '';
              _reasonController.text = saleReturn.reason ?? '';

              saleId = saleReturn.saleId.toString();
              saleReference = saleReturn.saleReference;

              returnItems = saleReturn.items.map<Map<String, Object?>>((item) {
                return <String, Object?>{
                  "saleItemId": item.saleItemId,
                  "productName": item.productName ?? "Unknown Product",
                  "productCode": item.productCode ?? "",
                  "quantity": item.quantity,
                  "price": item.price,
                  "soldQuantity": item.quantity,
                };
              }).toList();

              initialDataLoaded = true;

              context.read<SaleBloc>().add(
                LoadSaleById(saleId!),
              );
            }

            if (state is SaleReturnUpdated) {
              SuccessSnackBar.show(
                context,
                message: AppLocalizations.of(context).saleReturnUpdatedSuccessfully,
              );

              Navigator.pop(context);
            }

            if (state is SaleReturnError) {
              WarningSnackBar.show(context, message: state.message);

              setState(() {
                isLoading = false;
              });
            }
          },
        ),

        BlocListener<SaleBloc, SaleState>(
          listener: (context, state) {
            if (state is SaleLoadedSingle) {
              setState(() {
                selectedSaleDetails = state.sale;
                saleDetailsLoaded = true;
              });

              debugPrint("UPDATE SALE RETURN SALE: ${state.sale}");
              debugPrint(
                "UPDATE SALE RETURN SALE ITEMS: ${state.sale.saleItems}",
              );
            }

            if (state is SaleError) {
              WarningSnackBar.show(context, message: state.message);

              setState(() {
                saleDetailsLoaded = false;
              });
            }
          },
        ),
      ],
      child: GlobalScaffold(
        title: AppLocalizations.of(context).updateSaleReturn,
        body: BlocBuilder<SaleReturnBloc, SaleReturnState>(
          builder: (context, state) {
            if (state is SaleReturnLoading && !initialDataLoaded) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
              child: FormCard(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context).saleReturnInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _referenceController,
                    label: AppLocalizations.of(context).reference2,
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: TextEditingController(
                      text: saleReference ?? saleId ?? '',
                    ),
                    label: AppLocalizations.of(context).sale,
                    enabled: false,
                  ),

                  if (!saleDetailsLoaded && saleId != null) ...[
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
                      Text(AppLocalizations.of(context).returnItems,
                        style: AppText.SubHeadingText(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: _canOpenItemDialog() ? _addItem : null,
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
                        child: Text(AppLocalizations.of(context).noReturnItemsAdded,
                          style: TextStyle(color: color.textMuted),
                        ),
                      ),
                    ),

                  ...returnItems.asMap().entries.map(
                        (entry) => _itemCard(entry.key, entry.value),
                  ),

                  const SizedBox(height: 30),

                  PrimaryButton(
                    text: AppLocalizations.of(context)?.updateSaleReturn ?? 'Update Sale Return',
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                ],
              )),
            );
          },
        ),
      ),
    );
  }

  bool _canOpenItemDialog() {
    if (selectedSaleDetails == null) return false;

    final saleItems = selectedSaleDetails.saleItems;

    return saleItems != null && saleItems.isNotEmpty;
  }

  Widget _itemCard(int index, Map<String, Object?> item) {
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
                  icon: const Icon(
                    Icons.edit,
                    color: color.info,
                    size: 20,
                  ),
                  onPressed: () => _editItem(index),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: color.danger,
                    size: 20,
                  ),
                  onPressed: () => _deleteItem(index),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("${AppLocalizations.of(context).lblSaleItemId}: ${item['saleItemId']}"),
            Text("${AppLocalizations.of(context).quantity}: $quantity"),
            Text("${AppLocalizations.of(context).price}: ৳ ${price.toStringAsFixed(2)}"),
            Text("${AppLocalizations.of(context).lblTotal}: ৳ ${total.toStringAsFixed(2)}"),
          ],
        ),
      ),
    );
  }

  void _addItem() {
    if (!_canOpenItemDialog()) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseWaitUntilSaleItemsAreLoaded,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => _SaleReturnItemDialog(
        sale: selectedSaleDetails,
        onSave: (item) {
          Navigator.of(dialogContext).pop();

          Future.microtask(() {
            if (mounted) {
              setState(() {
                returnItems.add(item);
              });
            }
          });
        },
      ),
    );
  }

  void _editItem(int index) {
    if (!_canOpenItemDialog()) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseWaitUntilSaleItemsAreLoaded,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => _SaleReturnItemDialog(
        sale: selectedSaleDetails,
        existingItem: returnItems[index],
        onSave: (item) {
          Navigator.of(dialogContext).pop();

          Future.microtask(() {
            if (mounted) {
              setState(() {
                returnItems[index] = item;
              });
            }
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

  void _submit() {
    if (_referenceController.text.trim().isEmpty) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).referenceIsRequired,
      );
      return;
    }

    if (returnItems.isEmpty) {
      WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).pleaseAddAtLeastOneReturnItem,
      );
      return;
    }

    final itemsPayload = returnItems.map((item) {
      return {
        "saleItemId": int.parse(item["saleItemId"].toString()),
        "quantity": double.parse(item["quantity"].toString()),
      };
    }).toList();

    final data = {
      "reference": _referenceController.text.trim(),
      "returnDate": _returnDateController.text.trim(),
      "reason": _reasonController.text.trim(),
      "items": itemsPayload,
    };

    debugPrint("UPDATE SALE RETURN PAYLOAD: $data");

    setState(() {
      isLoading = true;
    });

    context.read<SaleReturnBloc>().add(
      UpdateSaleReturn(widget.saleReturnId, data),
    );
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
  final Map<String, Object?>? existingItem;
  final Function(Map<String, Object?>) onSave;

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
      selectedSaleItemId = int.tryParse(
        (widget.existingItem!['saleItemId'] ?? '').toString(),
      );

      productName = widget.existingItem!['productName']?.toString();
      productCode = widget.existingItem!['productCode']?.toString();

      quantity = double.tryParse(
        (widget.existingItem!['quantity'] ?? 1).toString(),
      ) ??
          1;

      price = double.tryParse(
        (widget.existingItem!['price'] ?? 0).toString(),
      ) ??
          0;

      soldQuantity = double.tryParse(
        (widget.existingItem!['soldQuantity'] ?? quantity).toString(),
      ) ??
          quantity;

      _quantityController.text = quantity.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final saleItems = widget.sale.saleItems;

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
      if (selectedSaleItemId != null) {
        final foundIndex = saleItems.indexWhere((item) {
          final id = _extractSaleItemId(item);
          return id == selectedSaleItemId;
        });

        selectedIndex = foundIndex >= 0 ? foundIndex : 0;
      } else {
        selectedIndex = 0;
      }

      _setSelectedItemFromIndex(selectedIndex!, saleItems);
    }

    return AlertDialog(
      title: Text(
        widget.existingItem == null ? "Add Return Item" : "Edit Return Item",
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              value: selectedIndex,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).saleItem,
                border: OutlineInputBorder(),
              ),
              items: List.generate(saleItems.length, (index) {
                final item = saleItems[index];

                final name = _readString(
                  item,
                  ['productName', 'product_name', 'name'],
                  fallback: "Unknown Product",
                );

                final code = _readString(
                  item,
                  ['productCode', 'product_code', 'code'],
                  fallback: "",
                );

                return DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    "$name ${code.isNotEmpty ? '($code)' : ''}",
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
                      ? color.danger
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
              WarningSnackBar.show(
                context,
                message: AppLocalizations.of(context).saleItemIdNotFound,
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

            final Map<String, Object?> item = {
              "saleItemId": selectedSaleItemId,
              "productName": productName ?? "Unknown Product",
              "productCode": productCode ?? "",
              "quantity": quantity,
              "price": price,
              "soldQuantity": soldQuantity,
            };

            widget.onSave(item);
          },
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }

  void _setSelectedItemFromIndex(int index, dynamic saleItems) {
    final item = saleItems[index];

    selectedSaleItemId = _extractSaleItemId(item);

    productName = _readString(
      item,
      ['productName', 'product_name', 'name'],
      fallback: "Unknown Product",
    );

    productCode = _readString(
      item,
      ['productCode', 'product_code', 'code'],
      fallback: "",
    );

    price = _readDouble(
      item,
      ['price', 'salePrice', 'sale_price'],
    );

    soldQuantity = _readDouble(
      item,
      ['quantity'],
    );
  }

  int? _extractSaleItemId(dynamic item) {
    final value = _readDynamic(
      item,
      ['saleItemId', 'id', 'sale_item_id'],
    );

    if (value == null) return null;

    return int.tryParse(value.toString());
  }

  String _readString(
      dynamic item,
      List<String> keys, {
        required String fallback,
      }) {
    final value = _readDynamic(item, keys);

    if (value == null) return fallback;

    return value.toString();
  }

  double _readDouble(
      dynamic item,
      List<String> keys,
      ) {
    final value = _readDynamic(item, keys);

    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0;
  }

  dynamic _readDynamic(dynamic item, List<String> keys) {
    for (final key in keys) {
      if (item is Map) {
        if (item.containsKey(key)) {
          return item[key];
        }
      } else {
        try {
          switch (key) {
            case 'id':
              return item.id;
            case 'saleItemId':
              return item.saleItemId;
            case 'sale_item_id':
              return item.saleItemId;
            case 'productName':
            case 'product_name':
            case 'name':
              return item.productName;
            case 'productCode':
            case 'product_code':
            case 'code':
              return item.productCode;
            case 'price':
              return item.price;
            case 'salePrice':
              return item.salePrice;
            case 'sale_price':
              return item.price;
            case 'quantity':
              return item.quantity;
          }
        } catch (_) {}
      }
    }

    return null;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }
}