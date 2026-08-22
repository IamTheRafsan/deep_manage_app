import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Outlet/OutletModel.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Model/User/UserModel.dart';
import '../../Service/AppSetup.dart';
import '../../Styles/Color.dart';

class POSCartItem {
  final ProductModel product;
  int quantity;
  double price;

  POSCartItem({
    required this.product,
    this.quantity = 1,
    required this.price,
  });

  double get total => price * quantity;
}

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final List<POSCartItem> _cart = [];
  final TextEditingController _searchController = TextEditingController();
  
  // Quick Customer Registration Controllers
  final TextEditingController _custFirstNameController = TextEditingController();
  final TextEditingController _custPhoneController = TextEditingController();
  final TextEditingController _custEmailController = TextEditingController();

  // Payment Calculation Controllers
  final TextEditingController _receivedAmountController = TextEditingController();

  String? _selectedCustomerId;
  String? _selectedCustomerName;
  String? _selectedOutletId;
  String? _selectedPaymentTypeId;

  String _currentUserId = '';
  bool _isSubmittingSale = false;

  late final Dio _dio;

  // Maps productId -> outlet-specific stock level (only products WITH stock > 0)
  // Products NOT in this map have 0 stock at the selected outlet.
  final Map<String, double> _outletStockMap = {};
  bool _isLoadingStockBreakdown = false;
  bool _stockBreakdownLoaded = false; // true once we've fetched for the current outlet

  @override
  void initState() {
    super.initState();
    _dio = AppSetup.createDio();
    _loadInitialData();
  }

  void _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
    });

    if (mounted) {
      context.read<ProductBloc>().add(LoadProduct());
      context.read<UserBloc>().add(LoadUser());
      context.read<OutletBloc>().add(LoadOutlet());
      context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    }
  }

  Future<void> _fetchOutletStockBreakdown(String outletId, [List<ProductModel>? products]) async {
    setState(() {
      _isLoadingStockBreakdown = true;
      _stockBreakdownLoaded = false;
      _outletStockMap.clear();
    });

    try {
      // Single API call — returns Map<productId, combinedStock> (outlet + linked warehouse)
      final res = await _dio.get('/product/pos-stock', queryParameters: {'outletId': outletId});
      if (res.data is Map) {
        (res.data as Map).forEach((key, value) {
          final stock = (value ?? 0.0).toDouble();
          if (stock > 0) {
            _outletStockMap[key.toString()] = stock;
          }
        });
      }
    } catch (_) {
      // If the endpoint fails, fall back to showing all products (no filter)
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingStockBreakdown = false;
          _stockBreakdownLoaded = true;
        });
      }
    }
  }

  void _addToCart(ProductModel product) {
    setState(() {
      final existingIndex = _cart.indexWhere((item) => item.product.id == product.id);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += 1;
      } else {
        _cart.add(POSCartItem(
          product: product,
          quantity: 1,
          price: product.price,
        ));
      }
    });
  }

  void _updateQuantity(int index, int delta) {
    setState(() {
      _cart[index].quantity += delta;
      if (_cart[index].quantity <= 0) {
        _cart.removeAt(index);
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _receivedAmountController.clear();
    });
  }

  double get _subtotal => _cart.fold(0.0, (sum, item) => sum + item.total);

  // Quick Customer Creation Modal
  void _showAddCustomerDialog() {
    _custFirstNameController.clear();
    _custPhoneController.clear();
    _custEmailController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.person_add_alt_1_rounded, color: color.primaryColor),
            SizedBox(width: 8),
            Text('Quick Add Customer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _custFirstNameController,
              decoration: const InputDecoration(labelText: 'Customer Name *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _custPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _custEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              if (_custFirstNameController.text.trim().isEmpty) {
                WarningSnackBar.show(context, message: 'Customer name is required');
                return;
              }
              Navigator.pop(ctx);
              await _createCustomer();
            },
            child: const Text('Save Customer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _createCustomer() async {
    try {
      final payload = {
        'firstName': _custFirstNameController.text.trim(),
        'mobileNumber': _custPhoneController.text.trim(),
        'email': _custEmailController.text.trim(),
        'role': {'role_name': 'Customer'},
      };

      final response = await _dio.post('/users', data: payload);
      final newCustId = response.data['user_id']?.toString() ?? response.data['id']?.toString();
      final newCustName = _custFirstNameController.text.trim();

      if (mounted) {
        context.read<UserBloc>().add(LoadUser());
        setState(() {
          _selectedCustomerId = newCustId;
          _selectedCustomerName = newCustName;
        });
        SuccessSnackBar.show(context, message: 'Customer created & selected!');
      }
    } catch (e) {
      if (mounted) {
        WarningSnackBar.show(context, message: 'Failed to add customer: $e');
      }
    }
  }

  void _openCheckoutModal() {
    if (_cart.isEmpty) {
      WarningSnackBar.show(context, message: 'Cart is empty. Tap items to add to cart.');
      return;
    }
    _receivedAmountController.text = _subtotal.toStringAsFixed(2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            double received = double.tryParse(_receivedAmountController.text) ?? 0.0;
            double changeDue = received > _subtotal ? (received - _subtotal) : 0.0;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Fast POS Checkout',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color.primaryColor),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        )
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount Due:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          Text(
                            '৳${_subtotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color.primaryColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _receivedAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Received Amount (৳)',
                        prefixIcon: Icon(Icons.payments_outlined),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      children: [50, 100, 500, 1000].map((denom) {
                        return ActionChip(
                          label: Text('৳$denom'),
                          backgroundColor: Colors.grey.shade200,
                          onPressed: () {
                            _receivedAmountController.text = denom.toString();
                            setModalState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Change to Give Back:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        Text(
                          '৳${changeDue.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: changeDue > 0 ? Colors.green.shade700 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.check_circle_outline, color: Colors.white, size: 22),
                        label: const Text(
                          'Complete Sale & Generate Receipt',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        onPressed: _isSubmittingSale
                            ? null
                            : () async {
                                Navigator.pop(ctx);
                                await _submitPosSale();
                              },
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitPosSale() async {
    if (_selectedOutletId == null || _selectedOutletId!.isEmpty) {
      WarningSnackBar.show(context, message: 'Please select an Outlet before completing the sale.');
      return;
    }

    setState(() => _isSubmittingSale = true);
    final reference = 'POS-${DateTime.now().millisecondsSinceEpoch}';

    final saleModel = SaleModel(
      id: '',
      reference: reference,
      saleDate: DateTime.now().toIso8601String().split('T')[0],
      customerId: _selectedCustomerId,
      customerName: _selectedCustomerName,
      soldById: _currentUserId.isNotEmpty ? _currentUserId : null,
      outletId: _selectedOutletId!,
      paymentTypeId: _selectedPaymentTypeId,
      totalAmount: _subtotal,
      paidAmount: _subtotal,
      paymentStatus: 'PAID',
      saleItems: _cart
          .map((item) => {
                'productId': item.product.id,
                'productName': item.product.name,
                'productCode': item.product.code,
                'quantity': item.quantity.toDouble(),
                'salePrice': item.price,
                'price': item.price,
                'itemTotal': item.total,
              })
          .toList(),
    );

    try {
      context.read<SaleBloc>().add(CreateSale(saleModel));

      if (mounted) {
        SuccessSnackBar.show(context, message: 'Sale Completed Successfully!');
        // DO NOT Navigator.pop here — the button already closed the checkout sheet
        // Snapshot the cart BEFORE clearing it
        final cartSnapshot = List<POSCartItem>.from(_cart);
        _clearCart();
        // Show receipt options sheet
        _showReceiptOptionsSheet(saleModel, cartSnapshot);
      }
    } catch (e) {
      if (mounted) {
        WarningSnackBar.show(context, message: 'Checkout Failed: $e');
      }
    } finally {
      if (mounted) setState(() => _isSubmittingSale = false);
    }
  }

  /// Builds a receipt PDF and returns the raw bytes.
  Future<Uint8List> _buildReceiptPdf(SaleModel sale, List<POSCartItem> cartItems) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('SMART RETAIL POS',
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text('Receipt #: ${sale.reference}', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Date: $dateStr', style: const pw.TextStyle(fontSize: 9)),
              pw.Divider(thickness: 1),
              if (_selectedCustomerName != null)
                pw.Align(
                  alignment: pw.Alignment.centerLeft,
                  child: pw.Text('Customer: $_selectedCustomerName',
                      style: const pw.TextStyle(fontSize: 10)),
                ),
              pw.SizedBox(height: 6),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Item', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Qty x Price', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.Divider(thickness: 0.5),
              ...cartItems.map((item) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                            child: pw.Text(item.product.name, style: const pw.TextStyle(fontSize: 9))),
                        pw.Text('${item.quantity} x BDT ${item.price.toStringAsFixed(2)}',
                            style: const pw.TextStyle(fontSize: 9)),
                        pw.SizedBox(width: 8),
                        pw.Text('BDT ${item.total.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  )),
              pw.Divider(thickness: 1),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('BDT ${(sale.totalAmount ?? 0.0).toStringAsFixed(2)}',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Text('Thank you for shopping with us!', style: const pw.TextStyle(fontSize: 9)),
            ],
          );
        },
      ),
    );
    return Uint8List.fromList(await pdf.save());
  }

  /// Shows a bottom sheet with receipt options: Print, Download, Share, Email.
  void _showReceiptOptionsSheet(SaleModel sale, List<POSCartItem> cartItems) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.check_circle, color: Colors.green.shade600, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sale Completed!',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('Ref: ${sale.reference}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: Colors.grey.shade200),
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Receipt Options', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey)),
              ),
              const SizedBox(height: 12),
              // Option buttons grid
              Row(
                children: [
                  _receiptOptionButton(
                    icon: Icons.print_outlined,
                    label: 'Print',
                    color: color.primaryColor,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        final bytes = await _buildReceiptPdf(sale, cartItems);
                        await Printing.layoutPdf(
                          onLayout: (_) async => bytes,
                          name: 'Receipt_${sale.reference}',
                        );
                      } catch (e) {
                        if (mounted) WarningSnackBar.show(context, message: 'Printer not available: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.download_outlined,
                    label: 'Download',
                    color: Colors.blue.shade600,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        final bytes = await _buildReceiptPdf(sale, cartItems);
                        final dir = await getApplicationDocumentsDirectory();
                        final file = File('${dir.path}/Receipt_${sale.reference}.pdf');
                        await file.writeAsBytes(bytes);
                        if (mounted) SuccessSnackBar.show(context, message: 'Saved to: ${file.path}');
                      } catch (e) {
                        if (mounted) WarningSnackBar.show(context, message: 'Download failed: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    color: Colors.orange.shade600,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        final bytes = await _buildReceiptPdf(sale, cartItems);
                        final dir = await getTemporaryDirectory();
                        final file = File('${dir.path}/Receipt_${sale.reference}.pdf');
                        await file.writeAsBytes(bytes);
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(file.path)],
                            text: 'Receipt for ${sale.reference}',
                          ),
                        );
                      } catch (e) {
                        if (mounted) WarningSnackBar.show(context, message: 'Share failed: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    color: Colors.purple.shade600,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        final bytes = await _buildReceiptPdf(sale, cartItems);
                        final dir = await getTemporaryDirectory();
                        final file = File('${dir.path}/Receipt_${sale.reference}.pdf');
                        await file.writeAsBytes(bytes);
                        await SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(file.path)],
                            text: 'Please find your receipt attached.',
                            subject: 'Receipt - ${sale.reference}',
                          ),
                        );
                      } catch (e) {
                        if (mounted) WarningSnackBar.show(context, message: 'Email failed: $e');
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('Skip — Done', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _receiptOptionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  void _showCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.70,
                padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_cart, color: color.primaryColor),
                            const SizedBox(width: 8),
                            Text('Cart (${_cart.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        if (_cart.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _clearCart();
                              setSheetState(() {});
                            },
                            child: const Text('Clear Cart', style: TextStyle(color: Colors.red)),
                          ),
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: _cart.isEmpty
                          ? const Center(child: Text('Your cart is empty', style: TextStyle(color: Colors.grey)))
                          : ListView.separated(
                              itemCount: _cart.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (ctx, i) {
                                final item = _cart[i];
                                return Card(
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                              Text('৳${item.price.toStringAsFixed(2)} each', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                              onPressed: () {
                                                _updateQuantity(i, -1);
                                                setSheetState(() {});
                                              },
                                            ),
                                            Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                            IconButton(
                                              icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                              onPressed: () {
                                                _updateQuantity(i, 1);
                                                setSheetState(() {});
                                              },
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 8),
                                        Text('৳${item.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Payable:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          Text('৳${_subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color.primaryColor)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.payment, color: Colors.white),
                        label: const Text('PROCEED TO CHECKOUT', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openCheckoutModal();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = ResponsiveLayout.isMobile(context);

    Widget productGrid() {
      return Column(
        children: [
          // Customer & Outlet Select Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    // Outlet Dropdown Select
                    Expanded(
                      child: BlocBuilder<OutletBloc, OutletState>(
                        builder: (ctx, state) {
                          List<OutletModel> outlets = [];
                          if (state is OutletLoaded) {
                            outlets = state.outlets;
                            if (_selectedOutletId == null && outlets.isNotEmpty) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  final productState = context.read<ProductBloc>().state;
                                  final products = productState is ProductLoaded ? productState.products : <ProductModel>[];
                                  setState(() {
                                    _selectedOutletId = outlets.first.id;
                                  });
                                  _fetchOutletStockBreakdown(outlets.first.id, products);
                                }
                              });
                            }
                          }
                          return DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: _selectedOutletId,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              hintText: 'Select Outlet *',
                              prefixIcon: const Icon(Icons.storefront_outlined, color: color.primaryColor, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            items: outlets.map((o) {
                              return DropdownMenuItem<String>(
                                value: o.id,
                                child: Text(o.name, overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                final productState = context.read<ProductBloc>().state;
                                final products = productState is ProductLoaded ? productState.products : <ProductModel>[];
                                setState(() {
                                  _selectedOutletId = val;
                                  _stockBreakdownLoaded = false;
                                });
                                _fetchOutletStockBreakdown(val, products);
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Customer Select Dropdown
                    Expanded(
                      child: BlocBuilder<UserBloc, UserState>(
                        builder: (ctx, state) {
                          List<UserModel> customers = [];
                          if (state is UserLoaded) {
                            customers = state.users;
                          }
                          return DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: _selectedCustomerId,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              hintText: 'Select Customer (Optional)',
                              prefixIcon: const Icon(Icons.person_outline, color: color.primaryColor, size: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            items: customers.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.userId,
                                child: Text(
                                  '${c.firstName} ${c.lastName} (${c.mobile.isNotEmpty ? c.mobile : "No Mobile"})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              final cust = customers.firstWhere((c) => c.userId == val);
                              setState(() {
                                _selectedCustomerId = val;
                                _selectedCustomerName = cust.firstName;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(backgroundColor: color.primaryColor),
                      icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
                      tooltip: 'Quick Register Customer',
                      onPressed: _showAddCustomerDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search product by name or code...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (val) => setState(() {}),
            ),
          ),

          // Grid View
          Expanded(
            child: _isLoadingStockBreakdown
                ? const Center(child: CustomCircularIndicator())
                : BlocBuilder<ProductBloc, ProductState>(
                    builder: (context, state) {
                      if (state is ProductLoading) {
                        return const Center(child: CustomCircularIndicator());
                      }
                      if (state is ProductLoaded) {
                        // Race condition fix: if outlet is chosen but breakdown hasn't run yet
                        // (products arrived after outlet was set), trigger it now.
                        if (_selectedOutletId != null && !_stockBreakdownLoaded && !_isLoadingStockBreakdown) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              _fetchOutletStockBreakdown(_selectedOutletId!, state.products);
                            }
                          });
                        }

                        final query = _searchController.text.toLowerCase().trim();
                        final filteredProducts = state.products.where((p) {
                          final nameMatch = p.name.toLowerCase().contains(query);
                          final codeMatch = p.code.toLowerCase().contains(query);
                          final hasSearchMatch = query.isEmpty || nameMatch || codeMatch;
                          // Only apply outlet filter once we have real breakdown data
                          final hasOutletStock = _selectedOutletId == null ||
                              !_stockBreakdownLoaded ||
                              (_outletStockMap[p.id] ?? 0) > 0;
                          return hasSearchMatch && hasOutletStock;
                        }).toList();

                        if (filteredProducts.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 8),
                                Text(
                                  _selectedOutletId != null && _outletStockMap.isNotEmpty
                                      ? 'No products available at this outlet'
                                      : 'No products found',
                                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 100),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isMobile ? 2 : 3,
                            childAspectRatio: isMobile ? 1.05 : 0.85,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (ctx, i) {
                            final prod = filteredProducts[i];
                            final outletStock = _outletStockMap.containsKey(prod.id)
                                ? _outletStockMap[prod.id]!
                                : prod.stock;
                            return InkWell(
                              onTap: () => _addToCart(prod),
                              borderRadius: BorderRadius.circular(12),
                              child: Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.teal.shade50,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Icon(Icons.inventory_2_outlined, color: color.primaryColor, size: 20),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: outletStock > 0 ? Colors.green.shade100 : Colors.red.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '${outletStock.toInt()}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: outletStock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        prod.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                      Text(
                                        '৳${prod.price.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          color: color.primaryColor,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
          ),
        ],
      );
    }

    Widget cartPanel() {
      return Container(
        color: Colors.grey.shade100,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade200,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_cart_outlined, color: color.primaryColor),
                      const SizedBox(width: 6),
                      Text('Cart (${_cart.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  if (_cart.isNotEmpty)
                    TextButton(
                      onPressed: _clearCart,
                      child: const Text('Clear All', style: TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _cart.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_shopping_cart, size: 44, color: Colors.grey),
                          SizedBox(height: 6),
                          Text('Tap products to add to cart', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: _cart.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (ctx, i) {
                        final item = _cart[i];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      Text('৳${item.price.toStringAsFixed(2)} x ${item.quantity}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                                      onPressed: () => _updateQuantity(i, -1),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.add_circle_outline, color: Colors.green, size: 20),
                                      onPressed: () => _updateQuantity(i, 1),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 4),
                                Text('৳${item.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('৳${_subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color.primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.payment, color: Colors.white, size: 18),
                      label: const Text('PAY & CHECKOUT', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                      onPressed: _openCheckoutModal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget posContent() {
      return isMobile
          ? Stack(
              children: [
                productGrid(),
                if (isMobile)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (_cart.isNotEmpty) ...[
                          FloatingActionButton.small(
                            heroTag: 'clear_pos_cart',
                            backgroundColor: Colors.red.shade600,
                            tooltip: 'Clear Cart',
                            onPressed: _clearCart,
                            child: const Icon(Icons.delete_sweep_outlined, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                        ],
                        FloatingActionButton.extended(
                          heroTag: 'open_pos_cart',
                          backgroundColor: color.primaryColor,
                          icon: const Icon(Icons.shopping_cart, color: Colors.white),
                          label: Text(
                            'Cart (${_cart.length}) • ৳${_subtotal.toStringAsFixed(0)}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          onPressed: _showCartSheet,
                        ),
                      ],
                    ),
                  ),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 3, child: productGrid()),
                Expanded(flex: 2, child: cartPanel()),
              ],
            );
    }

    return GlobalScaffold(
      title: 'Quick POS Counter',
      showBackButton: true,
      showNavBar: true,
      body: posContent(),
    );
  }
}

