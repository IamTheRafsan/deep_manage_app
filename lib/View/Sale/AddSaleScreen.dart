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
import '../../Bloc/Brand/BrandBloc.dart';
import '../../Bloc/Brand/BrandEvent.dart';
import '../../Bloc/Brand/BrandState.dart';
import '../../Bloc/ProductCategory/ProductCategoryBloc.dart';
import '../../Bloc/ProductCategory/ProductCategoryEvent.dart';
import '../../Bloc/ProductCategory/ProductCategoryState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/ProductSearchableSelector.dart';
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
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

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
      allowOffline: true,
      body: BlocConsumer<SaleBloc, SaleState>(
        listener: (context, state) {
          if (state is SaleSavedOffline) {
            final l = AppLocalizations.of(context);
            SuccessSnackBar.showTop(
              context,
              message: l.saleSavedOffline,
              subMessage: l.saleSavedOfflineHint,
              icon: Icons.cloud_queue_rounded,
              duration: const Duration(seconds: 4),
            );
            Navigator.pop(context);
          } else if (state is SaleCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleCreatedSuccessfully);
            Navigator.pop(context);
          }
          if (state is SaleError) {
            WarningSnackBar.show(
              context,
              message: state is SaleOfflineSaveFailed
                  ? AppLocalizations.of(context).saleOfflineSaveFailed
                  : state.message,
            );
            setState(() => isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Outlet (Must be selected first)
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).outlet2,
                        value: outletId,
                        hintText: AppLocalizations.of(context).selectOutletFirst,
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

                /// Reference (Optional)
                TextInputField(
                  controller: _referenceController,
                  label: '${AppLocalizations.of(context).reference2.replaceAll(' *', '')} (${AppLocalizations.of(context).optional})',
                  hintText: AppLocalizations.of(context).autoGeneratedIfBlank,
                ),
                const SizedBox(height: 16),

                /// Customer (optional — defaults to Walk-in)
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        subtitleOf: subtitleLookup(state.users, (u) => u.userId, (u) => u.mobile),
                        label: '${AppLocalizations.of(context).customer} (${AppLocalizations.of(context).optional})',
                        value: customerId,
                        hintText: AppLocalizations.of(context).walkInCustomerDefault,
                        items: [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Text(AppLocalizations.of(context).walkInCustomer),
                          ),
                          ...state.users
                              .where((u) =>
                                  !u.deleted &&
                                  (u.userType?.toUpperCase() == 'CUSTOMER' ||
                                      u.roles.any((r) => r.toLowerCase() == 'customer')))
                              .map((u) => DropdownMenuItem<String>(
                            value: u.userId,
                            child: Text('${u.firstName} ${u.lastName}'),
                          )),
                        ],
                        onChanged: (v) {
                          setState(() {
                            customerId = v;
                            if (v != null) {
                              final selectedUser = state.users.firstWhere((u) => u.userId == v);
                              customerName = '${selectedUser.firstName} ${selectedUser.lastName}';
                            } else {
                              customerName = null;
                            }
                          });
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

                /// Payment Status — quick-tap chips
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).paymentStatus,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _payStatusChip('PAID', AppLocalizations.of(context).paymentStatusPaid, color.success),
                        _payStatusChip('PARTIAL', AppLocalizations.of(context).paymentStatusPartial, color.warning),
                        _payStatusChip('UNPAID', AppLocalizations.of(context).paymentStatusUnpaid, color.danger),
                      ],
                    ),
                  ],
                ),

                if (paymentStatus == 'PARTIAL') ...[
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
                      border: Border.all(color: color.inputBorder),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems,
                        style: const TextStyle(color: color.textMuted),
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
                        label: AppLocalizations.of(context).applyCoupon,
                        hintText: activeCoupons.isEmpty ? 'No active coupons' : 'Select a coupon',
                        items: [
                          DropdownMenuItem<CouponModel>(
                            value: null,
                            child: Text(AppLocalizations.of(context).noCoupon),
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
                    label: AppLocalizations.of(context).cartDiscount,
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
                    color: color.successTint,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalItems2, style: TextStyle(fontWeight: FontWeight.bold, color: color.successText)),
                          Text(saleItems.length.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color.successText)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: color.warningTint,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).subTotal,
                              style: TextStyle(fontWeight: FontWeight.bold, color: color.warningText),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              "৳${(saleItems.fold(0.0, (sum, item) => sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0))).toStringAsFixed(2)}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color.warningText),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
                              style: TextStyle(fontWeight: FontWeight.bold, color: color.info),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              "৳${_calculateTotalAmount().toStringAsFixed(2)}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color.info),
                            ),
                          ),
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
            )),
          );
        },
      ),
    );
  }

  /// Quick-tap chip for payment status selection
  Widget _payStatusChip(String value, String label, Color color) {
    final bool selected = paymentStatus == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          paymentStatus = value;
          if (value == 'PAID') {
            _paidAmountController.text = _calculateTotalAmount().toStringAsFixed(2);
          } else if (value == 'UNPAID') {
            _paidAmountController.text = '0';
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.08),
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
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
                      icon: const Icon(Icons.edit, color: color.info, size: 20),
                      onPressed: () => _editItem(index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: color.danger, size: 20),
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
                  '${AppLocalizations.of(context).quantity}: $quantity $unit',
                  style: TextStyle(color: color.textMuted),
                ),
                Text(
                  '${AppLocalizations.of(context).price}: ৳${price.toStringAsFixed(2)}',
                  style: TextStyle(color: color.textMuted),
                ),
                if (discountPercent > 0)
                  Text(
                    'Disc: $discountPercent%',
                    style: TextStyle(color: color.warningText),
                  ),
                if (taxPercent > 0)
                  Text(
                    'Tax: $taxPercent%',
                    style: TextStyle(color: color.dangerText),
                  ),
                Text(
                  '${AppLocalizations.of(context).lblTotal}: ৳${total.toStringAsFixed(2)}',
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

    // Auto-generate reference if the user left it blank
    final ref = _referenceController.text.trim().isNotEmpty
        ? _referenceController.text.trim()
        : 'SALE-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 100000}';

    final sale = SaleModel(
      id: '',
      customerId: customerId,
      customerName: customerName,
      soldById: currentUserId,
      outletId: outletId!,
      outletName: outletName,
      reference: ref,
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
    // Bulk-load outlet stock for ALL products in one API call (same as POS screen)
    _fetchAllOutletStock();
  }

  Future<void> _fetchAllOutletStock() async {
    if (widget.outletId == null) return;
    setState(() => isLoadingStock = true);
    try {
      final map = await context.read<ProductRepository>().getPosStock(widget.outletId!);
      if (mounted) {
        setState(() {
          outletStockMap = map;
          isLoadingStock = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => isLoadingStock = false);
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  /// Quick-create a brand inline from the product dialog
  Future<void> _quickCreateBrand() async {
    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final nameCtrl = TextEditingController();
        return AlertDialog(
          title: Text(AppLocalizations.of(dialogContext).addNewBrand),
          content: TextField(
            controller: nameCtrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(dialogContext).brandName,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(dialogContext).cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final text = nameCtrl.text.trim();
                if (text.isEmpty) return;
                Navigator.pop(dialogContext, text);
              },
              child: Text(AppLocalizations.of(dialogContext).create),
            ),
          ],
        );
      },
    );

    if (createdName != null && createdName.isNotEmpty) {
      final now = DateTime.now();
      final base = createdName.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '_');
      final code = '${base}_${now.millisecondsSinceEpoch % 100000}';
      final data = {
        "name": createdName,
        "code": code,
        "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
        "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      };
      if (mounted) {
        context.read<BrandBloc>().add(CreateBrand(data));
        SuccessSnackBar.show(context, message: AppLocalizations.of(context).brandCreatedSuccessfully);
      }
    }
  }

  /// Quick-create a category inline from the product dialog
  Future<void> _quickCreateCategory() async {
    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final nameCtrl = TextEditingController();
        return AlertDialog(
          title: Text(AppLocalizations.of(dialogContext).addProductCategory),
          content: TextField(
            controller: nameCtrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(dialogContext).categoryName,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(dialogContext).cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final text = nameCtrl.text.trim();
                if (text.isEmpty) return;
                Navigator.pop(dialogContext, text);
              },
              child: Text(AppLocalizations.of(dialogContext).create),
            ),
          ],
        );
      },
    );

    if (createdName != null && createdName.isNotEmpty) {
      final now = DateTime.now();
      final base = createdName.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '_');
      final code = '${base}_${now.millisecondsSinceEpoch % 100000}';
      final data = {
        "name": createdName,
        "code": code,
        "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
        "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
        "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      };
      if (mounted) {
        context.read<ProductCategoryBloc>().add(CreateProductCategory(data));
        SuccessSnackBar.show(context, message: AppLocalizations.of(context).categoryCreatedSuccessfully);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading || isLoadingStock) {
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
          // Filter to products that have stock > 0 at the selected outlet.
          // If editing an existing item, preserve that product even if stock was consumed.
          final allActive = state.products.where((p) => !p.deleted).toList();
          final products = allActive
              .where((p) =>
                  (outletStockMap[p.id] ?? 0.0) > 0 ||
                  (widget.existingItem != null && p.id == productId))
              .toList();

          if (products.isEmpty) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context).noProducts),
              content: Text(AppLocalizations.of(context).noProductsAvailableAtOutlet),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context).ok),
                ),
              ],
            );
          }

          if ((productId == null || !products.any((p) => p.id == productId)) && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  productId = products[0].id;
                  productName = products[0].name;
                  productCode = products[0].code;
                  productUnit = products[0].unitOfMeasure;
                  price = products[0].price;
                  _priceController.text = price.toString();
                });
              }
            });
          }

          return AlertDialog(
            title: Text(widget.existingItem == null ? AppLocalizations.of(context).addProduct : AppLocalizations.of(context).updateProduct),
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
                    onProductSelected: (selectedProduct) {
                      setState(() {
                        productId = selectedProduct.id;
                        productName = selectedProduct.name;
                        productCode = selectedProduct.code;
                        productUnit = selectedProduct.unitOfMeasure;
                        price = selectedProduct.price;
                        _priceController.text = price.toString();
                      });
                    },
                  ),
                  // const SizedBox(height: 8),
                  // // Quick-create Brand & Category shortcuts
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //     TextButton.icon(
                  //       onPressed: _quickCreateBrand,
                  //       icon: const Icon(Icons.add, size: 14),
                  //       label: Text(AppLocalizations.of(context).addNewBrandBtn, style: const TextStyle(fontSize: 11)),
                  //       style: TextButton.styleFrom(
                  //         padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  //       ),
                  //     ),
                  //     const SizedBox(width: 4),
                  //     TextButton.icon(
                  //       onPressed: _quickCreateCategory,
                  //       icon: const Icon(Icons.add, size: 14),
                  //       label: Text(AppLocalizations.of(context).addNewCategory, style: const TextStyle(fontSize: 11)),
                  //       style: TextButton.styleFrom(
                  //         padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  //       ),
                  //     ),
                  //   ],
                  // ),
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
                    label: AppLocalizations.of(context).discount,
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
                            ))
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
                    label: AppLocalizations.of(context).taxManual,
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
                  final availableStock = outletStockMap[productId!] ?? 0.0;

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