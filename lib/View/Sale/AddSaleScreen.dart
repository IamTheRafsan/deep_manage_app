import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Coupon/CouponBloc.dart';
import '../../Bloc/Coupon/CouponEvent.dart';
import '../../Bloc/Coupon/CouponState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Model/Coupon/CouponModel.dart';
import '../../Repository/ProductRepository.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();

  String paymentStatus = 'PAID';
  String? outletId;
  String? outletName;
  String? customerId;
  String? customerName;
  String? paymentTypeId;
  String? paymentTypeName;
  CouponModel? selectedCoupon;

  List<Map<String, dynamic>> saleItems = [];

  bool isLoading = false;
  String currentUserId = '';
  String currentUserName = '';

  @override
  void initState() {
    super.initState();
    _loadUser();

    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
    context.read<ProductBloc>().add(LoadProduct());
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    context.read<TaxRateBloc>().add(LoadTaxRates());
    context.read<UserBloc>().add(LoadUser());
    context.read<CouponBloc>().add(LoadCoupons());
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = prefs.getString('userId') ?? '';
      currentUserName = prefs.getString('userName') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addSale,
      body: BlocConsumer<SaleBloc, SaleState>(
        listener: (context, state) {
          if (state is SaleCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleCreatedSuccessfully);
            Navigator.pop(context);
          }
          if (state is SaleError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Outlet (Must be selected first)
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).outlet2,
                        value: outletId,
                        hintText: "Select Outlet First",
                        items: state.outlets
                            .where((o) => !o.deleted)
                            .map((o) => DropdownMenuItem<String>(
                          value: o.id,
                          child: Text(o.name),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final selectedOutlet = state.outlets
                                .firstWhere((o) => o.id == v);
                            setState(() {
                              outletId = v;
                              outletName = selectedOutlet.name;
                            });
                          }
                        },
                      );
                    }
                    if (state is OutletLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Text(AppLocalizations.of(context).errorLoadingOutlets2);
                  },
                ),
                const SizedBox(height: 16),

                /// Reference
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).reference2,
                  hintText: AppLocalizations.of(context).enterSaleReference,
                ),
                const SizedBox(height: 16),

                /// Customer
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).customer,
                        value: customerId,
                        items: state.users
                            .where((u) =>
                                !u.deleted &&
                                (u.userType?.toUpperCase() == 'CUSTOMER' ||
                                    u.roles.any((r) => r.toLowerCase() == 'customer')))
                            .map((u) => DropdownMenuItem<String>(
                          value: u.userId,
                          child: Text("${u.firstName} ${u.lastName}"),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final selectedUser = state.users
                                .firstWhere((u) => u.userId == v);
                            setState(() {
                              customerId = v;
                              customerName = "${selectedUser.firstName} ${selectedUser.lastName}";
                            });
                          }
                        },
                      );
                    }
                    if (state is UserLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Text(AppLocalizations.of(context).errorLoadingCustomers);
                  },
                ),
                const SizedBox(height: 16),

                /// Payment Type
                BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                  builder: (context, state) {
                    if (state is PaymentTypeLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).paymentType,
                        value: paymentTypeId,
                        items: state.paymentTypes
                            .where((p) => !p.deleted)
                            .map((p) => DropdownMenuItem<String>(
                          value: p.id,
                          child: Text(p.name.toLowerCase() == 'cash'
                              ? AppLocalizations.of(context).cash
                              : p.name),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final selectedPaymentType = state.paymentTypes
                                .firstWhere((p) => p.id == v);
                            setState(() {
                              paymentTypeId = v;
                              paymentTypeName = selectedPaymentType.name;
                            });
                          }
                        },
                      );
                    }
                    if (state is PaymentTypeLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Text(AppLocalizations.of(context).errorLoadingPaymentTypes2);
                  },
                ),

                const SizedBox(height: 16),

                /// Payment Status Dropdown
                DropDownInputField<String>(
                  label: AppLocalizations.of(context).paymentStatus,
                  value: paymentStatus,
                  items: [
                    DropdownMenuItem(value: "PAID", child: Text(AppLocalizations.of(context).paymentStatusPaid)),
                    DropdownMenuItem(value: "PARTIAL", child: Text(AppLocalizations.of(context).paymentStatusPartial)),
                    DropdownMenuItem(value: "UNPAID", child: Text(AppLocalizations.of(context).paymentStatusUnpaid)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        paymentStatus = v;
                        if (v == "UNPAID") {
                          _paidAmountController.text = "0";
                        } else if (v == "PAID") {
                          _paidAmountController.text = _calculateTotalAmount().toStringAsFixed(2);
                        }
                      });
                    }
                  },
                ),

                if (paymentStatus != "UNPAID") ...[
                  const SizedBox(height: 16),
                  TextInputField(
                    controller: _paidAmountController,
                    label: AppLocalizations.of(context).paidAmountWithCurrency,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ],

                const SizedBox(height: 24),

                /// Sale Items Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).saleItems, style: AppText.SubHeadingText()),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _addItem,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),

                if (saleItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),

                ...saleItems.asMap().entries.map(
                      (e) => _itemCard(e.key, e.value),
                ),

                if (saleItems.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  /// Coupon Selection
                  BlocBuilder<CouponBloc, CouponState>(
                    builder: (context, cState) {
                      final activeCoupons = <CouponModel>[];
                      if (cState is CouponLoaded) {
                        activeCoupons.addAll(cState.coupons.where((c) => !c.deleted && c.status == 'ACTIVE'));
                      }
                      return DropDownInputField<CouponModel>(
                        value: selectedCoupon,
                        label: 'Apply Coupon',
                        hintText: activeCoupons.isEmpty ? 'No active coupons' : 'Select a coupon',
                        items: [
                          const DropdownMenuItem<CouponModel>(
                            value: null,
                            child: Text('No Coupon (None)'),
                          ),
                          ...activeCoupons.map((c) => DropdownMenuItem<CouponModel>(
                                value: c,
                                child: Text("${c.code} (${c.discountValue}% OFF)"),
                              )),
                        ],
                        onChanged: (coupon) {
                          setState(() {
                            selectedCoupon = coupon;
                            if (coupon != null) {
                              _cartDiscountPercentController.text = coupon.discountValue.toString();
                            } else {
                              _cartDiscountPercentController.clear();
                            }
                          });
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  /// Cart Discount % Input
                  TextInputField(
                    controller: _cartDiscountPercentController,
                    label: 'Cart Discount %',
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      setState(() {
                        // Clear selected coupon if manual discount is edited
                        selectedCoupon = null;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  /// Summary Cards
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalItems2, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                          Text(saleItems.length.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).subTotal, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                          Text("৳${(saleItems.fold(0.0, (sum, item) => sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0))).toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalAmount2, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                          Text("৳${_calculateTotalAmount().toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade800)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 30),

                PrimaryButton(
                  text: isLoading
                      ? AppLocalizations.of(context).savingEllipsis
                      : AppLocalizations.of(context).createSale,
                  onPressed: isLoading ? null : _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ITEM CARD WITH EDIT + DELETE
  Widget _itemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final price = item['salePrice'] ?? 0.0;
    final discountPercent = item['discountPercent'] ?? 0.0;
    final taxPercent = item['taxPercent'] ?? 0.0;
    final total = (item['itemTotal'] ?? (quantity * price)).toDouble();
    final unit = item['productUnit'] ?? '';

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
                Expanded(
                  child: Text(
                    '$productName ${productCode.isNotEmpty ? '($productCode)' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Quantity: $quantity $unit',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                Text(
                  'Price: ৳${price.toStringAsFixed(2)}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (discountPercent > 0)
                  Text(
                    'Disc: $discountPercent%',
                    style: TextStyle(color: Colors.orange.shade700),
                  ),
                if (taxPercent > 0)
                  Text(
                    'Tax: $taxPercent%',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                Text(
                  'Total: ৳${total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() => saleItems.removeAt(index));
  }

  void _editItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        outletId: outletId,
        existingItem: saleItems[index],
        onSave: (item) {
          setState(() => saleItems[index] = item);
        },
      ),
    );
  }

  void _addItem() {
    if (outletId == null || outletId!.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAnOutlet);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        outletId: outletId,
        onSave: (item) {
          setState(() => saleItems.add(item));
        },
      ),
    );
  }

  double _calculateTotalAmount() {
    double itemsTotal = saleItems.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0);
    });
    
    double cartDiscountPercent = double.tryParse(_cartDiscountPercentController.text) ?? 0.0;
    
    double discount = 0.0;
    if (cartDiscountPercent > 0) {
      discount = (itemsTotal * cartDiscountPercent / 100 * 100).roundToDouble() / 100;
    }
    
    if (discount > itemsTotal) {
      discount = itemsTotal;
    }
    
    return itemsTotal - discount;
  }

  /// SUBMIT
  void _submit() {
    // Validation
    if (_referenceController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterReferenceNumber);
      return;
    }

    if (outletId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAnOutlet);
      return;
    }

    if (saleItems.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseAddAtLeastOneItem);
      return;
    }

    if (currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).userNotAuthenticated);
      return;
    }

    setState(() => isLoading = true);

    final now = DateTime.now();

    // Create SaleModel object
    double paidAmt = double.tryParse(_paidAmountController.text) ?? 0.0;
    if (paymentStatus == "UNPAID") {
      paidAmt = 0.0;
    } else if (paymentStatus == "PAID") {
      paidAmt = _calculateTotalAmount();
    }

    final sale = SaleModel(
      id: '',
      customerId: customerId,
      soldById: currentUserId,
      outletId: outletId!,
      reference: _referenceController.text.trim(),
      saleDate: "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      paymentTypeId: paymentTypeId,
      saleItems: saleItems,
      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalAmount: _calculateTotalAmount(),
      paymentStatus: paymentStatus,
      paidAmount: paidAmt,
      couponId: selectedCoupon?.id,
    );

    context.read<SaleBloc>().add(CreateSale(sale));
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _cartDiscountPercentController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }
}

/// ================= PRODUCT DIALOG =================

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
  double taxPercent = 0;
  String? selectedTaxRateId;
  String? errorMessage;

  Map<String, double> outletStockMap = {};
  bool isLoadingStock = false;

  double _round2(double v) => (v * 100).roundToDouble() / 100;

  double _computeItemTotal() {
    final subtotal = price * quantity;
    double discount = discountPercent > 0 ? _round2(subtotal * discountPercent / 100) : 0;
    if (discount > subtotal) discount = subtotal;
    final afterDiscount = subtotal - discount;
    final tax = taxPercent > 0 ? _round2(afterDiscount * taxPercent / 100) : 0;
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
      taxPercent = (widget.existingItem!['taxPercent'] as num?)?.toDouble() ?? 0.0;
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

      // Find selected outlet's linked warehouseId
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

      // If no explicit outlet stock record exists, fallback to linked warehouse stock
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
          return const AlertDialog(
            content: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is ProductError) {
          return AlertDialog(
            title: Text(AppLocalizations.of(context).error),
            content: Text(state.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).ok),
              ),
            ],
          );
        }

        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();

          if (products.isEmpty) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context).noProducts),
              content: Text(AppLocalizations.of(context).noProductsAvailablePleaseAddProductsFirst),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context).ok),
                ),
              ],
            );
          }

          if (productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                productId = products[0].id;
                productName = products[0].name;
                productCode = products[0].code;
                productUnit = products[0].unitOfMeasure;
                price = products[0].price;
                _priceController.text = price.toString();
              });
            });
          }

          return AlertDialog(
            title: Text(widget.existingItem == null ? "Add Product" : "Edit Product"),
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
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorMessage!,
                              style: TextStyle(color: Colors.red.shade900, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  DropDownInputField<String>(
                    label: AppLocalizations.of(context).product2,
                    value: productId,
                    items: products
                        .map((p) {
                      final currentOutletStock = outletStockMap[p.id] ?? p.stock;
                      final isOut = currentOutletStock <= 0;
                      return DropdownMenuItem<String>(
                        value: p.id,
                        child: Text(
                          "${p.name} (${p.code ?? 'No Code'}) - Outlet Stock: ${currentOutletStock.toStringAsFixed(currentOutletStock.truncateToDouble() == currentOutletStock ? 0 : 2)}${isOut ? ' [OUT OF STOCK]' : ''}",
                          style: TextStyle(
                            color: isOut ? Colors.red : Colors.black,
                            fontWeight: isOut ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    })
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        final selectedProduct = products.firstWhere((p) => p.id == v);
                        setState(() {
                          productId = v;
                          productName = selectedProduct.name;
                          productCode = selectedProduct.code;
                          productUnit = selectedProduct.unitOfMeasure;
                          price = selectedProduct.price;
                          _priceController.text = price.toString();
                        });
                        _fetchOutletStock(v);
                      }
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
                  TextInputField(
                    label: "Discount %",
                    keyboardType: TextInputType.number,
                    hintText: discountPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => discountPercent = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<TaxRateBloc, TaxRateState>(
                    builder: (context, state) {
                      if (state is TaxRateLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).taxRate,
                          value: selectedTaxRateId,
                          items: [
                            DropdownMenuItem<String>(value: "", child: Text(AppLocalizations.of(context).noneManual)),
                            ...state.taxRates.where((t) => !t.deleted).map((t) => DropdownMenuItem<String>(
                              value: t.id,
                              child: Text("${t.name} (${t.rate}%)"),
                            )).toList()
                          ],
                          onChanged: (v) {
                            setState(() {
                              selectedTaxRateId = v == "" ? null : v;
                              if (selectedTaxRateId != null) {
                                final selected = state.taxRates.firstWhere((t) => t.id == v);
                                taxPercent = selected.rate;
                              } else {
                                taxPercent = 0.0;
                              }
                            });
                          },
                        );
                      } else if (state is TaxRateLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: "Tax % (manual)",
                    keyboardType: TextInputType.number,
                    hintText: taxPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() {
                        taxPercent = parsed >= 0 ? parsed : 0.0;
                        selectedTaxRateId = null;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).itemTotal, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("৳${_computeItemTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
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
                    'taxPercent': taxPercent,
                    'itemTotal': _computeItemTotal(),
                  });

                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context).save),
              ),
            ],
          );
        }

        return const AlertDialog(
          content: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}