import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/ProductSearchableSelector.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Repository/ProductRepository.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class UpdateSaleScreen extends StatefulWidget {
  final String saleId;

  const UpdateSaleScreen({super.key, required this.saleId});

  @override
  State<UpdateSaleScreen> createState() => _UpdateSaleScreenState();
}

class _UpdateSaleScreenState extends State<UpdateSaleScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _cartDiscountAmountController = TextEditingController();
  final TextEditingController _saleDateController = TextEditingController();

  final TextEditingController _paidAmountController = TextEditingController();

  String? _selectedOutletId;
  String? _selectedOutletName;
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  String? _selectedPaymentTypeId;
  String? _selectedPaymentTypeName;
  String _selectedPaymentStatus = 'UNPAID';
  List<Map<String, dynamic>> _saleItems = [];

  bool _isLoading = false;
  bool _initialDataLoaded = false;
  String _currentUserId = '';
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
    context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
    context.read<ProductBloc>().add(LoadProduct());
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    context.read<TaxRateBloc>().add(LoadTaxRates());
    context.read<UserBloc>().add(LoadUser());
  }

  Future<void> _getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
      _currentUserName = prefs.getString('userName') ?? '';
    });
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updateSale,
      body: BlocConsumer<SaleBloc, SaleState>(
        listener: (context, state) {
          if (state is SaleLoadedSingle && !_initialDataLoaded) {
            final sale = state.sale;
            _referenceController.text = sale.reference;
            _saleDateController.text = sale.saleDate ?? _formatDate(DateTime.now());
            _selectedOutletId = sale.outletId;
            _selectedOutletName = sale.outletName;
            _selectedCustomerId = sale.customerId;
            _selectedCustomerName = sale.customerName;
            _selectedPaymentTypeId = sale.paymentTypeId;
            _selectedPaymentTypeName = sale.paymentTypeName;
            _selectedPaymentStatus = sale.paymentStatus ?? 'UNPAID';
            _paidAmountController.text = (sale.paidAmount ?? 0.0).toString();
            _saleItems = sale.saleItems.map((item) {
              return {
                'productId': item['productId'],
                'productName': item['productName'],
                'productCode': item['productCode'] ?? '',
                'productUnit': item['productUnit'] ?? '',
                'quantity': item['quantity'] ?? 1.0,
                'salePrice': item['salePrice'] ?? 0.0,
                'itemTotal': item['itemTotal'] ?? 0.0,
              };
            }).toList();
            _initialDataLoaded = true;
          }
          if (state is SaleUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleUpdatedSuccessfully2);
            Navigator.pop(context);
          }
          if (state is SaleError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          if (state is SaleLoading && !_initialDataLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SaleLoadedSingle && state.sale.deleted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block, size: 64, color: color.danger),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).saleIsDeleted,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: color.danger, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).thisSaleHasBeenDeletedAndCannotBeUpdated,
                      textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).goBack)),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).saleInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),

                /// Outlet Selection First
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).outlet2,
                        value: _selectedOutletId,
                        hintText: AppLocalizations.of(context).selectOutletFirst,
                        items: state.outlets
                            .where((o) => !o.deleted)
                            .map((o) => DropdownMenuItem(value: o.id, child: Text(o.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final outlet = state.outlets.firstWhere((o) => o.id == v);
                            setState(() {
                              _selectedOutletId = v;
                              _selectedOutletName = outlet.name;
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 16),

                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).referenceNumber,
                  hintText: AppLocalizations.of(context).enterSaleReference,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _saleDateController,
                  label: AppLocalizations.of(context).saleDate2,
                  hintText: AppLocalizations.of(context).yyyyMmDd,
                ),
                const SizedBox(height: 16),
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        subtitleOf: subtitleLookup(state.users, (u) => u.userId, (u) => u.mobile),
                        label: AppLocalizations.of(context).customer,
                        value: _selectedCustomerId,
                        items: state.users
                            .where((u) => !u.deleted)
                            .map((u) => DropdownMenuItem(
                          value: u.userId,
                          child: Text("${u.firstName} ${u.lastName}"),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final user = state.users.firstWhere((u) => u.userId == v);
                            setState(() {
                              _selectedCustomerId = v;
                              _selectedCustomerName = "${user.firstName} ${user.lastName}";
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 16),
                BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                  builder: (context, state) {
                    if (state is PaymentTypeLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).paymentType,
                        value: _selectedPaymentTypeId,
                        items: state.paymentTypes
                            .where((p) => !p.deleted)
                            .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final pt = state.paymentTypes.firstWhere((p) => p.id == v);
                            setState(() {
                              _selectedPaymentTypeId = v;
                              _selectedPaymentTypeName = pt.name;
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 16),
                DropDownInputField<String>(
                  label: AppLocalizations.of(context).paymentStatus,
                  value: _selectedPaymentStatus,
                  items: [
                    DropdownMenuItem(value: 'UNPAID', child: Text(AppLocalizations.of(context).paymentStatusUnpaid)),
                    DropdownMenuItem(value: 'PARTIAL', child: Text(AppLocalizations.of(context).paymentStatusPartial)),
                    DropdownMenuItem(value: 'PAID', child: Text(AppLocalizations.of(context).paymentStatusPaid)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedPaymentStatus = v);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _paidAmountController,
                  label: AppLocalizations.of(context).paidAmount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).saleItems, style: AppText.SubHeadingText()),
                    IconButton(
                        onPressed: _addSaleItem,
                        icon: Icon(Icons.add_circle_outline, color: Theme.of(context).primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                if (_saleItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(border: Border.all(color: color.inputBorder), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems, style: TextStyle(color: color.textMuted))),
                  ),
                ..._saleItems.asMap().entries.map((e) => _buildSaleItemCard(e.key, e.value)),
                const SizedBox(height: 16),

                Card(
                  color: color.infoTint,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).totalAmount2,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color.info,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '৳${_saleItems.fold<double>(
                              0,
                                  (sum, item) =>
                              sum + ((item['itemTotal'] ?? 0).toDouble()),
                            ).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: color.info,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    text: AppLocalizations.of(context)?.updateSale ?? 'Update Sale',
                    isLoading: _isLoading,
                    onPressed: _updateSale,
                  ),
                ),
              ],
            )),
          );
        },
      ),
    );
  }

  Widget _buildSaleItemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final price = item['salePrice'] ?? 0.0;
    final total = (item['itemTotal'] ?? (quantity * price)).toDouble();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text('$productName ${productCode.isNotEmpty ? '($productCode)' : ''}', style: const TextStyle(fontWeight: FontWeight.bold))),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: color.info, size: 20), onPressed: () => _editSaleItem(index)),
                    IconButton(icon: const Icon(Icons.delete, color: color.danger, size: 20), onPressed: () => _removeSaleItem(index)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('${AppLocalizations.of(context).quantity}: $quantity', style: TextStyle(color: color.textMuted))),
                Expanded(child: Text('${AppLocalizations.of(context).price}: ৳${price.toStringAsFixed(2)}', style: TextStyle(color: color.textMuted))),
                Expanded(child: Text('${AppLocalizations.of(context).lblTotal}: ৳${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addSaleItem() {
    if (_selectedOutletId == null || _selectedOutletId!.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAnOutlet);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        outletId: _selectedOutletId,
        onSave: (item) {
          setState(() => _saleItems.add(item));
        },
      ),
    );
  }

  void _editSaleItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        outletId: _selectedOutletId,
        existingItem: _saleItems[index],
        onSave: (item) {
          setState(() => _saleItems[index] = item);
        },
      ),
    );
  }

  void _removeSaleItem(int index) {
    setState(() => _saleItems.removeAt(index));
  }

  Future<void> _updateSale() async {
    if (_referenceController.text.isEmpty || _selectedOutletId == null || _saleItems.isEmpty || _currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseCompleteAllRequiredFields);
      return;
    }
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final sale = SaleModel(
      id: widget.saleId,
      customerId: _selectedCustomerId,
      customerName: _selectedCustomerName,
      soldById: _currentUserId,
      soldByName: _currentUserName,
      outletId: _selectedOutletId!,
      outletName: _selectedOutletName ?? '',
      reference: _referenceController.text.trim(),
      saleDate: _saleDateController.text.trim(),
      paymentTypeId: _selectedPaymentTypeId,
      paymentTypeName: _selectedPaymentTypeName,
      paymentStatus: _selectedPaymentStatus,
      paidAmount: double.tryParse(_paidAmountController.text) ?? 0.0,
      saleItems: _saleItems,
      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalDiscountAmount: double.tryParse(_cartDiscountAmountController.text),
      updatedDate: _formatDate(now),
      updatedTime: "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      updatedById: _currentUserId,
      totalAmount: _calculateTotalAmount(),
    );
    context.read<SaleBloc>().add(UpdateSale(widget.saleId, sale));
  }

  double _calculateTotalAmount() {
    double itemsTotal = _saleItems.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0);
    });

    double cartDiscountPercent = double.tryParse(_cartDiscountPercentController.text) ?? 0.0;
    double cartDiscountAmount = double.tryParse(_cartDiscountAmountController.text) ?? 0.0;

    double discount = 0.0;
    if (cartDiscountPercent > 0) {
      discount = (itemsTotal * cartDiscountPercent / 100 * 100).roundToDouble() / 100;
    } else if (cartDiscountAmount > 0) {
      discount = cartDiscountAmount;
    }

    if (discount > itemsTotal) {
      discount = itemsTotal;
    }

    return itemsTotal - discount;
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _cartDiscountPercentController.dispose();
    _cartDiscountAmountController.dispose();
    _saleDateController.dispose();
    super.dispose();
  }
}

class _ProductDialog extends StatefulWidget {
  final String? outletId;
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _ProductDialog({this.outletId, this.existingItem, required this.onSave});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  String? productId;
  String? productName;
  String? productCode;
  String? productUnit;
  double quantity = 1;
  double price = 0;
  double discountPercent = 0;
  double discountAmount = 0;
  double taxPercent = 0;
  double taxAmount = 0;
  String? selectedTaxRateId;
  String? errorMessage;

  Map<String, double> outletStockMap = {};
  bool isLoadingStock = false;

  double _round2(double v) => (v * 100).roundToDouble() / 100;

  double _computeItemTotal() {
    final subtotal = price * quantity;
    double discount = discountPercent > 0
        ? _round2(subtotal * discountPercent / 100)
        : (discountAmount > 0 ? discountAmount : 0);
    if (discount > subtotal) discount = subtotal;
    final afterDiscount = subtotal - discount;
    final tax = taxPercent > 0
        ? _round2(afterDiscount * taxPercent / 100)
        : (taxAmount > 0 ? taxAmount : 0);
    return afterDiscount + tax;
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingItem != null) {
      productId = widget.existingItem!['productId'].toString();
      productName = widget.existingItem!['productName']?.toString();
      productCode = widget.existingItem!['productCode']?.toString();
      productUnit = widget.existingItem!['productUnit']?.toString();
      quantity = (widget.existingItem!['quantity'] as num).toDouble();
      price = (widget.existingItem!['salePrice'] as num).toDouble();
      discountPercent = (widget.existingItem!['discountPercent'] as num?)?.toDouble() ?? 0.0;
      discountAmount = (widget.existingItem!['discountAmount'] as num?)?.toDouble() ?? 0.0;
      taxPercent = (widget.existingItem!['taxPercent'] as num?)?.toDouble() ?? 0.0;
      taxAmount = (widget.existingItem!['taxAmount'] as num?)?.toDouble() ?? 0.0;
    }
    _priceController = TextEditingController(text: price.toString());
    _quantityController = TextEditingController(text: quantity.toString());
    if (productId != null) {
      _fetchOutletStock(productId!);
    }
  }

  Future<void> _fetchOutletStock(String pId) async {
    if (widget.outletId == null) return;
    setState(() => isLoadingStock = true);
    try {
      final breakdown = await context.read<ProductRepository>().getProductStockBreakdown(pId);

      String? linkedWarehouseId;
      final outletState = context.read<OutletBloc>().state;
      if (outletState is OutletLoaded) {
        final foundOutlet = outletState.outlets.where((o) => o.id == widget.outletId).firstOrNull;
        if (foundOutlet != null) {
          linkedWarehouseId = foundOutlet.warehouseId;
        }
      }

      double foundStock = 0.0;
      bool foundOutletStock = false;

      for (var item in breakdown) {
        if (item is Map &&
            item['locationType'] == 'OUTLET' &&
            item['locationId']?.toString() == widget.outletId) {
          foundStock = (item['stock'] as num?)?.toDouble() ?? 0.0;
          foundOutletStock = true;
          break;
        }
      }

      if (!foundOutletStock && linkedWarehouseId != null && linkedWarehouseId.isNotEmpty) {
        for (var item in breakdown) {
          if (item is Map &&
              item['locationType'] == 'WAREHOUSE' &&
              item['locationId']?.toString() == linkedWarehouseId) {
            foundStock = (item['stock'] as num?)?.toDouble() ?? 0.0;
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          outletStockMap[pId] = foundStock;
          isLoadingStock = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          outletStockMap[pId] = 0.0;
          isLoadingStock = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const AlertDialog(content: Center(child: CircularProgressIndicator()));
        }
        if (state is ProductError) {
          return AlertDialog(title: Text(AppLocalizations.of(context).error), content: Text(state.message), actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).ok))
          ]);
        }
        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();
          if (products.isEmpty) {
            return AlertDialog(title: Text(AppLocalizations.of(context).noProducts), content: Text(AppLocalizations.of(context).noProductsAvailable2), actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).ok))
            ]);
          }
          if (productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                productId = products[0].id;
                productName = products[0].name;
                productCode = products[0].code;
                price = products[0].price;
                _priceController.text = price.toString();
              });
              _fetchOutletStock(products[0].id);
            });
          }
          return AlertDialog(
            title: Text(widget.existingItem == null ? AppLocalizations.of(context).addProduct : AppLocalizations.of(context).editProduct),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (errorMessage != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.dangerTint,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.danger),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: color.danger, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: color.dangerText, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ProductSearchableSelector(
                    label: AppLocalizations.of(context).product2,
                    selectedProductId: productId,
                    products: products,
                    stockMap: outletStockMap,
                    stockLabel: 'Outlet Stock',
                    isSale: true,
                    onProductSelected: (p) {
                      setState(() {
                        productId = p.id;
                        productName = p.name;
                        productCode = p.code;
                        price = p.price;
                        _priceController.text = price.toString();
                      });
                      _fetchOutletStock(p.id);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    controller: _quantityController,
                    label: AppLocalizations.of(context).quantity2,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      if (parsed >= 0) {
                        setState(() => quantity = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    controller: _priceController,
                    label: AppLocalizations.of(context).price2,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      if (parsed >= 0) {
                        setState(() => price = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: color.infoTint,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).itemTotal,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                "৳${_computeItemTotal().toStringAsFixed(2)}",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).cancel)),
              ElevatedButton(
                onPressed: () {
                  setState(() => errorMessage = null);

                  if (productId == null || productId!.isEmpty) {
                    setState(() => errorMessage = AppLocalizations.of(context).pleaseSelectAProduct);
                    return;
                  }

                  final selectedProduct = products.firstWhere((p) => p.id == productId);
                  final availableStock = outletStockMap[productId!] ?? selectedProduct.stock;

                  if (availableStock <= 0) {
                    setState(() => errorMessage = "Selected product '${selectedProduct.name}' is out of stock at this outlet (Available: ${availableStock.toStringAsFixed(0)}).");
                    return;
                  }

                  if (quantity > availableStock) {
                    setState(() => errorMessage = "Requested quantity ($quantity) exceeds available stock at this outlet (${availableStock.toStringAsFixed(0)}).");
                    return;
                  }

                  if (quantity <= 0) {
                    setState(() => errorMessage = AppLocalizations.of(context).quantityMustBeGreaterThan0);
                    return;
                  }

                  if (price < 0) {
                    setState(() => errorMessage = AppLocalizations.of(context).priceCannotBeNegative);
                    return;
                  }

                  widget.onSave({
                    'productId': productId!,
                    'productName': productName ?? 'Unknown Product',
                    'productCode': productCode,
                    'productUnit': productUnit,
                    'quantity': quantity,
                    'salePrice': price,
                    'discountPercent': discountPercent,
                    'discountAmount': discountAmount,
                    'taxPercent': taxPercent,
                    'taxAmount': taxAmount,
                    'itemTotal': _computeItemTotal(),
                  });
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context).save),
              ),
            ],
          );
        }
        return const AlertDialog(content: Center(child: CircularProgressIndicator()));
      },
    );
  }
}