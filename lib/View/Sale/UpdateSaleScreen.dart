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
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/Sale/SaleModel.dart';

class UpdateSaleScreen extends StatefulWidget {
  final String saleId;

  const UpdateSaleScreen({super.key, required this.saleId});

  @override
  State<UpdateSaleScreen> createState() => _UpdateSaleScreenState();
}

class _UpdateSaleScreenState extends State<UpdateSaleScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _saleDateController = TextEditingController();

  String? _selectedOutletId;
  String? _selectedOutletName;
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  String? _selectedPaymentTypeId;
  String? _selectedPaymentTypeName;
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
      title: "Update Sale",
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
            SuccessSnackBar.show(context, message: "Sale Updated Successfully!");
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
                  const Icon(Icons.block, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text("Sale is Deleted",
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: Colors.red, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text("This sale has been deleted and cannot be updated.",
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Go Back")),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Sale Information", style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _referenceController,
                  label: 'Reference Number *',
                  hintText: 'Enter sale reference',
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _saleDateController,
                  label: 'Sale Date *',
                  hintText: 'YYYY-MM-DD',
                ),
                const SizedBox(height: 16),
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: 'Outlet *',
                        value: _selectedOutletId,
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
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        label: 'Customer',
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
                        label: 'Payment Type',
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
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Sale Items", style: AppText.SubHeadingText()),
                    IconButton(
                        onPressed: _addSaleItem,
                        icon: Icon(Icons.add_circle_outline, color: Theme.of(context).primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                if (_saleItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text("No items added. Click the + button to add items.", style: TextStyle(color: Colors.grey.shade600))),
                  ),
                ..._saleItems.asMap().entries.map((e) => _buildSaleItemCard(e.key, e.value)),
                const SizedBox(height: 16),

                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Amount:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          '\$${_saleItems.fold<double>(
                            0,
                                (sum, item) =>
                            sum + ((item['itemTotal'] ?? 0).toDouble()),
                          ).toStringAsFixed(2)}',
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
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    text: _isLoading ? 'Updating...' : 'Update Sale',
                    onPressed: _isLoading ? null : _updateSale,
                  ),
                ),
              ],
            ),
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
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () => _editSaleItem(index)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => _removeSaleItem(index)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('Quantity: $quantity', style: TextStyle(color: Colors.grey.shade600))),
                Expanded(child: Text('Price: \$${price.toStringAsFixed(2)}', style: TextStyle(color: Colors.grey.shade600))),
                Expanded(child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addSaleItem() {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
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
      WarningSnackBar.show(context, message: "Please complete all required fields");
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
      saleItems: _saleItems,
      updatedDate: _formatDate(now),
      updatedTime: "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      updatedById: _currentUserId,
    );
    context.read<SaleBloc>().add(UpdateSale(widget.saleId, sale));
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _saleDateController.dispose();
    super.dispose();
  }
}

class _ProductDialog extends StatefulWidget {
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _ProductDialog({this.existingItem, required this.onSave});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  String? productId;
  String? productName;
  String? productCode;
  String? productUnit;
  double quantity = 1;
  double price = 0;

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
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const AlertDialog(content: Center(child: CircularProgressIndicator()));
        }
        if (state is ProductError) {
          return AlertDialog(title: const Text("Error"), content: Text(state.message), actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
          ]);
        }
        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();
          if (products.isEmpty) {
            return AlertDialog(title: const Text("No Products"), content: const Text("No products available."), actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
            ]);
          }
          if (productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                productId = products[0].id;
                productName = products[0].name;
                productCode = products[0].code;
              });
            });
          }
          return AlertDialog(
            title: Text(widget.existingItem == null ? "Add Product" : "Edit Product"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropDownInputField<String>(
                    label: "Product *",
                    value: productId,
                    items: products.map((p) => DropdownMenuItem(value: p.id, child: Text("${p.name} (${p.code ?? 'No Code'})"))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        final p = products.firstWhere((p) => p.id == v);
                        setState(() {
                          productId = v;
                          productName = p.name;
                          productCode = p.code;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(label: "Quantity *", keyboardType: TextInputType.number, hintText: quantity.toString(), onChanged: (v) {
                    final parsed = double.tryParse(v) ?? 1.0;
                    if (parsed > 0) setState(() => quantity = parsed);
                  }),
                  const SizedBox(height: 16),
                  TextInputField(label: "Price *", keyboardType: TextInputType.number, hintText: price.toString(), onChanged: (v) {
                    final parsed = double.tryParse(v) ?? 0.0;
                    if (parsed >= 0) setState(() => price = parsed);
                  }),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                onPressed: () {
                  if (productId == null || quantity <= 0 || price < 0) return;
                  widget.onSave({
                    'productId': productId!,
                    'productName': productName ?? 'Unknown Product',
                    'productCode': productCode ?? '',
                    'productUnit': productUnit ?? '',
                    'quantity': quantity,
                    'salePrice': price,
                    'itemTotal': quantity * price,
                  });
                  Navigator.pop(context);
                },
                child: const Text("Save"),
              ),
            ],
          );
        }
        return const AlertDialog(content: Center(child: CircularProgressIndicator()));
      },
    );
  }
}