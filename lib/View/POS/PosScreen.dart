import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
import 'package:deep_manage_app/Service/OfflineSyncService.dart';
import 'package:deep_manage_app/Service/PosFeedbackService.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';

import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Bloc/Role/RoleState.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/ShopSettings/ShopSettingsBloc.dart';
import '../../Bloc/ShopSettings/ShopSettingsEvent.dart';
import '../../Bloc/ShopSettings/ShopSettingsState.dart';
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
import '../../Component/Scanner/BarcodeScannerDialog.dart';
import '../../Component/Buttons/AppButton.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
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
  String? _selectedCustomerPhone;
  String? _selectedOutletId;
  String? _selectedPaymentTypeId;

  String _currentUserId = '';
  String _cachedShopName = '';
  bool _isSubmittingSale = false;

  // Held across the async bloc response so the receipt sheet can use them
  // once SaleCreated is confirmed by the backend.
  List<POSCartItem>? _pendingCartSnapshot;
  SaleModel? _pendingSaleModel;

  late final Dio _dio;

  // Maps productId -> outlet-specific stock level (only products WITH stock > 0)
  // Products NOT in this map have 0 stock at the selected outlet.
  final Map<String, double> _outletStockMap = {};
  bool _isLoadingStockBreakdown = false;
  bool _stockBreakdownLoaded = false; // true once we've fetched for the current outlet
  // Whether _outletStockMap holds real figures for the outlet (live or the
  // offline copy). Without them every product is shown rather than none.
  bool _hasOutletStock = false;

  StreamSubscription<int>? _syncedSub;

  @override
  void initState() {
    super.initState();
    _dio = AppSetup.createDio();
    _loadInitialData();
    // Offline sales just reached the server: reload so stock is current.
    _syncedSub = OfflineSyncService.onSalesSynced.listen((_) {
      if (!mounted) return;
      context.read<ProductBloc>().add(LoadProduct());
      if (_selectedOutletId != null) _fetchOutletStockBreakdown(_selectedOutletId!);
    });
  }

  @override
  void dispose() {
    _syncedSub?.cancel();
    super.dispose();
  }

  void _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
      _cachedShopName = prefs.getString('shopName') ??
          prefs.getString('tenantName') ??
          prefs.getString('businessName') ??
          '';
    });

    if (mounted) {
      context.read<ProductBloc>().add(LoadProduct());
      context.read<UserBloc>().add(LoadUser());
      context.read<OutletBloc>().add(LoadOutlet());
      context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
      context.read<RoleBloc>().add(LoadRoles());
      context.read<ShopSettingsBloc>().add(LoadShopSettings());
    }
  }

  Future<void> _fetchOutletStockBreakdown(String outletId, [List<ProductModel>? products]) async {
    setState(() {
      _isLoadingStockBreakdown = true;
      _stockBreakdownLoaded = false;
    });

    final stock = <String, double>{};
    var hasStock = false;
    try {
      // Single API call — returns Map<productId, combinedStock> (outlet + linked warehouse)
      final res = await _dio.get('/product/pos-stock', queryParameters: {'outletId': outletId});
      if (res.data is Map) {
        (res.data as Map).forEach((key, value) {
          final qty = double.tryParse(value?.toString() ?? '') ?? 0;
          if (qty > 0) stock[key.toString()] = qty;
        });
        hasStock = true;
        unawaited(OfflineDatabaseService.cacheOutletStock(outletId, stock));
      }
    } catch (_) {
      // Offline or failed: use the last known figures for this outlet. With
      // none, show every product rather than an empty counter.
      final cached = await OfflineDatabaseService.getCachedOutletStock(outletId);
      if (cached != null) {
        stock.addAll(cached);
        hasStock = true;
      }
    }

    // The user may have switched outlet while this was loading.
    if (!mounted || outletId != _selectedOutletId) return;
    setState(() {
      _outletStockMap
        ..clear()
        ..addAll(stock);
      _hasOutletStock = hasStock;
      _isLoadingStockBreakdown = false;
      _stockBreakdownLoaded = true;
    });
  }

  /// Takes a completed sale off the on-screen outlet stock, so the counter
  /// stays right without a reload (and while offline).
  void _deductSoldStock(SaleModel sale) {
    if (!_hasOutletStock) return;
    for (final item in sale.saleItems) {
      final id = item['productId']?.toString();
      final qty = (item['quantity'] as num?)?.toDouble() ?? 0;
      if (id == null || qty <= 0) continue;
      final left = (_outletStockMap[id] ?? 0) - qty;
      if (left > 0) {
        _outletStockMap[id] = left;
      } else {
        _outletStockMap.remove(id);
      }
    }
  }

  Future<void> _openBarcodeScanner() async {
    final scannedCode = await BarcodeScannerDialog.scan(context);
    if (scannedCode != null && scannedCode.isNotEmpty) {
      _handleScannedCode(scannedCode);
    }
  }

  void _handleScannedCode(String scannedCode) {
    final state = context.read<ProductBloc>().state;
    if (state is ProductLoaded) {
      final codeClean = scannedCode.toLowerCase().trim();
      final matchIndex = state.products.indexWhere(
        (p) => p.code.toLowerCase().trim() == codeClean || (p.barcode != null && p.barcode!.toLowerCase().trim() == codeClean),
      );
      if (matchIndex != -1) {
        final product = state.products[matchIndex];
        _addToCart(product);
        if (mounted) {
          SuccessSnackBar.show(context, message: '${product.name} added to cart!');
        }
        return;
      }
    }
    // Fallback: set search controller text
    setState(() {
      _searchController.text = scannedCode;
    });
  }

  void _addToCart(ProductModel product) {
    PosFeedbackService.triggerFeedback();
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
    PosFeedbackService.triggerFeedback();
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

    final l = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.person_add_alt_1_rounded, color: color.primaryColor),
            const SizedBox(width: 8),
            Text(l.quickAddCustomer, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _custFirstNameController,
              decoration: InputDecoration(labelText: l.customerNameRequired),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _custPhoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.phoneNumber),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _custEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.emailAddress),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final name = _custFirstNameController.text.trim();
              if (name.isEmpty) {
                WarningSnackBar.show(context, message: l.customerNameIsRequired);
                return;
              }
              if (name.length < 2) {
                WarningSnackBar.show(context, message: '${l.customerNameIsRequired} (min 2 chars)');
                return;
              }
              final email = _custEmailController.text.trim();
              if (email.isNotEmpty && !email.contains('@')) {
                WarningSnackBar.show(context, message: l.pleaseEnterAValidEmail);
                return;
              }
              Navigator.pop(ctx);
              await _createCustomer();
            },
            child: Text(l.saveCustomer, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _createCustomer() async {
    final l = AppLocalizations.of(context);
    try {
      // Find customer role id: first from preloaded RoleBloc, or fetch /role/view
      String? customerRoleId;
      try {
        final roleState = context.read<RoleBloc>().state;
        if (roleState is RoleLoaded) {
          for (var r in roleState.roles) {
            if (r.name.trim().toLowerCase() == 'customer') {
              customerRoleId = r.role_id;
              break;
            }
          }
        }
      } catch (_) {}

      if (customerRoleId == null) {
        try {
          final roleRes = await _dio.get('/role/view');
          final data = roleRes.data;
          List content = [];
          if (data is Map && data['content'] is List) {
            content = data['content'];
          } else if (data is List) {
            content = data;
          }
          for (var r in content) {
            final name = (r['name']?.toString() ?? '').trim().toLowerCase();
            if (name == 'customer') {
              customerRoleId = (r['role_id'] ?? r['roleId'] ?? r['id'])?.toString();
              break;
            }
          }
        } catch (_) {}
      }

      if (customerRoleId == null || customerRoleId.isEmpty) {
        throw Exception('Customer role was not found in your account. Please ensure the Customer role exists.');
      }

      final fullName = _custFirstNameController.text.trim();
      final nameParts = fullName.split(RegExp(r'\s+'));
      String firstName = nameParts.first;
      String lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'Customer';
      if (firstName.length < 2) {
        firstName = '$firstName Customer';
      }
      if (lastName.length < 2) {
        lastName = 'Customer';
      }

      final phone = _custPhoneController.text.trim();
      final emailInput = _custEmailController.text.trim();
      final email = emailInput.isNotEmpty
          ? emailInput
          : 'cust_${DateTime.now().millisecondsSinceEpoch}@shopaide.com';

      final payload = {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        if (phone.isNotEmpty) 'mobile': phone,
        'gender': 'MALE',
        'password': 'Customer@123',
        'role_id': [customerRoleId],
      };

      final response = await _dio.post('/user/add', data: payload);
      final newCustId = response.data['user_id']?.toString() ?? response.data['id']?.toString();
      final newCustName = fullName;

      if (mounted) {
        context.read<UserBloc>().add(LoadUser());
        setState(() {
          _selectedCustomerId = newCustId;
          _selectedCustomerName = newCustName;
          _selectedCustomerPhone = phone;
        });
        SuccessSnackBar.show(context, message: l.customerCreatedAndSelected);
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        if (e is DioException) {
          final data = e.response?.data;
          if (data is Map && data['message'] != null) {
            errorMsg = data['message'].toString();
          } else if (data is String && data.isNotEmpty) {
            errorMsg = data;
          }
        }
        WarningSnackBar.show(context, message: '${l.failedToAddCustomer}: $errorMsg');
      }
    }
  }

  void _showCustomerSelectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _CustomerSelectionSheet(
          selectedCustomerId: _selectedCustomerId,
          onCustomerSelected: (UserModel? customer) {
            setState(() {
              if (customer != null) {
                _selectedCustomerId = customer.userId;
                _selectedCustomerName = '${customer.firstName} ${customer.lastName}'.trim();
                _selectedCustomerPhone = customer.mobile;
              } else {
                _selectedCustomerId = null;
                _selectedCustomerName = null;
                _selectedCustomerPhone = null;
              }
            });
          },
          onAddNewCustomer: () {
            Navigator.pop(ctx);
            _showAddCustomerDialog();
          },
        );
      },
    );
  }

  void _openCheckoutModal() {
    final l = AppLocalizations.of(context);
    if (_cart.isEmpty) {
      WarningSnackBar.show(context, message: l.cartIsEmptyTapItems);
      return;
    }
    _receivedAmountController.text = _subtotal.toStringAsFixed(2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                        Text(
                          l.fastPosCheckout,
                          style: AppTextStyles.headline,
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
                        gradient: AppGradients.primary,
                        borderRadius: AppRadius.cardAll,
                        boxShadow: AppShadows.button,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: Text(l.totalAmountDue, style: AppTextStyles.title.copyWith(color: Colors.white))),
                          Text(
                            '৳${_subtotal.toStringAsFixed(2)}',
                            style: AppTextStyles.display.copyWith(fontSize: 24, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _receivedAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l.receivedAmount,
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                      onChanged: (val) => setModalState(() {}),
                    ),
                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      children: [50, 100, 500, 1000].map((denom) {
                        return ActionChip(
                          label: Text('৳$denom'),
                          backgroundColor: color.primaryTint,
                          side: BorderSide.none,
                          labelStyle: AppTextStyles.titleSmall.copyWith(color: color.primaryColor),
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
                        Flexible(child: Text(l.changeToGiveBack, style: AppTextStyles.titleSmall)),
                        Text(
                          '৳${changeDue.toStringAsFixed(2)}',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: changeDue > 0 ? color.success : color.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: AppButton(
                        variant: AppButtonVariant.primary,
                        icon: Icons.check_circle_outline,
                        text: l.completeSaleAndGenerateReceipt,
                        onPressed: _isSubmittingSale
                            ? null
                            : () {
                                Navigator.pop(ctx);
                                _submitPosSale();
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

  void _submitPosSale() {
    final l = AppLocalizations.of(context);
    if (_selectedOutletId == null || _selectedOutletId!.isEmpty) {
      WarningSnackBar.show(context, message: l.pleaseSelectOutletBeforeSale);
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
      outletName: _getOutletName(),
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

    // Store pending data so the BlocListener can use it once the backend
    // confirms success (SaleCreated) or failure (SaleError).
    _pendingSaleModel = saleModel;
    _pendingCartSnapshot = List<POSCartItem>.from(_cart);

    // Dispatch to SaleBloc — UI feedback is handled in the BlocListener.
    context.read<SaleBloc>().add(CreateSale(saleModel));
  }

  String _getOutletName() {
    if (_selectedOutletId != null) {
      final outletState = context.read<OutletBloc>().state;
      if (outletState is OutletLoaded) {
        for (var o in outletState.outlets) {
          if (o.id == _selectedOutletId) {
            return o.name;
          }
        }
      }
    }
    return '';
  }

  String _getShopName() {
    final settingsState = context.read<ShopSettingsBloc>().state;
    if (settingsState is ShopSettingsLoaded &&
        settingsState.settings.shopName != null &&
        settingsState.settings.shopName!.trim().isNotEmpty) {
      return settingsState.settings.shopName!.trim();
    }
    if (_cachedShopName.trim().isNotEmpty) {
      return _cachedShopName.trim();
    }
    return '';
  }

  /// Builds a modern receipt PDF and returns the raw bytes.
  Future<Uint8List> _buildReceiptPdf(SaleModel sale, List<POSCartItem> cartItems) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final currencyFormatter = NumberFormat('#,##0.00');

    // Attempt to load ShopAide logo
    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/shopaide_logo.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (_) {
      logoImage = null;
    }

    final outletName = _getOutletName();
    final customerName = _selectedCustomerName;
    final totalAmount = sale.totalAmount ?? 0.0;

    String shopName = _getShopName();
    if (shopName.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      shopName = prefs.getString('shopName') ??
          prefs.getString('tenantName') ??
          prefs.getString('businessName') ??
          '';
    }
    final receiptTitle = shopName.isNotEmpty
        ? '$shopName POS receipt'
        : 'ShopAide POS receipt';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(6),
        build: (pw.Context ctx) {
          return pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColors.black, width: 1.5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // ─── Header ───────────────────────────────────────────────
                pw.Center(
                  child: pw.Column(
                    children: [
                      if (logoImage != null) ...[
                        pw.Container(
                          width: 42,
                          height: 42,
                          child: pw.Image(logoImage),
                        ),
                        pw.SizedBox(height: 3),
                      ],
                      pw.Text(
                        receiptTitle,
                        style: pw.TextStyle(
                          fontSize: 15,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Intelligent Shop Assistant',
                        style: const pw.TextStyle(
                          fontSize: 7.5,
                          color: PdfColors.grey700,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      if (outletName.isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Outlet: $outletName',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey800,
                          ),
                          textAlign: pw.TextAlign.center,
                        ),
                      ],
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Receipt #: ${sale.reference}',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                      pw.SizedBox(height: 1),
                      pw.Text(
                        'Date: $dateStr',
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey800,
                        ),
                      ),
                      if (customerName != null && customerName.isNotEmpty) ...[
                        pw.SizedBox(height: 1),
                        pw.Text(
                          'Customer: $customerName',
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                pw.SizedBox(height: 6),
                pw.Divider(thickness: 1.2, color: PdfColors.black),
                pw.SizedBox(height: 2),

                // ─── Items Table Header ───────────────────────────────────
                pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        'Item',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        'Qty x Price',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(
                        'Total',
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 2),
                pw.Divider(thickness: 0.8, color: PdfColors.black),
                pw.SizedBox(height: 2),

                // ─── Items List ───────────────────────────────────────────
                ...cartItems.map((item) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            item.product.name,
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.black,
                            ),
                          ),
                        ),
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            '${item.quantity} x BDT ${currencyFormatter.format(item.price)}',
                            textAlign: pw.TextAlign.center,
                            style: const pw.TextStyle(
                              fontSize: 8,
                              color: PdfColors.black,
                            ),
                          ),
                        ),
                        pw.Expanded(
                          flex: 3,
                          child: pw.Text(
                            'BDT ${currencyFormatter.format(item.total)}',
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                pw.SizedBox(height: 4),
                pw.Divider(thickness: 1.2, color: PdfColors.black),
                pw.SizedBox(height: 4),

                // ─── Total ────────────────────────────────────────────────
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'TOTAL:',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.black,
                      ),
                    ),
                    pw.Text(
                      'BDT ${currencyFormatter.format(totalAmount)}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.black,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),

                // ─── Barcode ──────────────────────────────────────────────
                pw.Center(
                  child: pw.BarcodeWidget(
                    barcode: pw.Barcode.code128(),
                    data: sale.reference,
                    width: 130,
                    height: 28,
                    drawText: false,
                  ),
                ),

                pw.SizedBox(height: 8),

                // ─── Footer ───────────────────────────────────────────────
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Thank you for shopping with us!',
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfColors.black,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Powered by ShopAide',
                        style: const pw.TextStyle(
                          fontSize: 6.5,
                          color: PdfColors.grey600,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    return Uint8List.fromList(await pdf.save());
  }

  /// Shows a bottom sheet with receipt options: Print, Download, Share, Email.
  void _showReceiptOptionsSheet(SaleModel sale, List<POSCartItem> cartItems) {
    final l = AppLocalizations.of(context);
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
                decoration: BoxDecoration(color: color.inputBorder, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.successTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.check_circle, color: color.success, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${l.saleCompleted}!',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${l.ref} ${sale.reference}',
                            style: TextStyle(fontSize: 12, color: color.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(color: color.divider),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(l.receiptOptions, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color.textMuted)),
              ),
              const SizedBox(height: 12),
              // Option buttons grid
              Row(
                children: [
                  _receiptOptionButton(
                    icon: Icons.print_outlined,
                    label: l.print,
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
                        if (mounted) WarningSnackBar.show(context, message: '${l.printerNotAvailable}: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.download_outlined,
                    label: l.download,
                    color: color.info,
                    onTap: () async {
                      Navigator.pop(ctx);
                      try {
                        final bytes = await _buildReceiptPdf(sale, cartItems);
                        final dir = await getApplicationDocumentsDirectory();
                        final file = File('${dir.path}/Receipt_${sale.reference}.pdf');
                        await file.writeAsBytes(bytes);
                        if (mounted) SuccessSnackBar.show(context, message: '${l.savedTo}: ${file.path}');
                      } catch (e) {
                        if (mounted) WarningSnackBar.show(context, message: '${l.downloadFailed}: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.share_outlined,
                    label: l.share,
                    color: color.warning,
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
                        if (mounted) WarningSnackBar.show(context, message: '${l.shareFailed}: $e');
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  _receiptOptionButton(
                    icon: Icons.email_outlined,
                    label: l.email,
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
                        if (mounted) WarningSnackBar.show(context, message: '${l.emailFailed}: $e');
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
                  child: Text(l.skipDone, style: const TextStyle(fontWeight: FontWeight.w600)),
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
    final l = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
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
                            Text('${l.cart} (${_cart.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        if (_cart.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _clearCart();
                              setSheetState(() {});
                            },
                            child: Text(l.clearCart, style: const TextStyle(color: color.danger)),
                          ),
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: _cart.isEmpty
                          ? Center(child: Text(l.yourCartIsEmpty, style: const TextStyle(color: color.textMuted)))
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
                                              Text('৳${item.price.toStringAsFixed(2)} ${l.each}', style: const TextStyle(fontSize: 12, color: color.textMuted)),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove_circle_outline, color: color.danger),
                                              onPressed: () {
                                                _updateQuantity(i, -1);
                                                setSheetState(() {});
                                              },
                                            ),
                                            Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                            IconButton(
                                              icon: const Icon(Icons.add_circle_outline, color: color.success),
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
                        color: color.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadius.tile),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(l.totalPayable, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          Text('৳${_subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color.primaryColor)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
                        ),
                        icon: const Icon(Icons.payment, color: Colors.white),
                        label: Text(l.proceedToCheckout, style: AppTextStyles.button.copyWith(color: Colors.white)),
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
    final l = AppLocalizations.of(context);

    Widget productGrid() {
      return Column(
        children: [
          // Customer & Outlet Select Header
          Container(
            margin: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppDecorations.card(),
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
                          return DropDownInputField<String>(
                            value: _selectedOutletId,
                            label: null,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                            hintText: '${l.selectOutlet} *',
                            prefixIcon: const Icon(Icons.storefront_outlined, color: color.primaryColor, size: 20),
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
                    // Customer Searchable Selector Tile
                    Expanded(
                      child: InkWell(
                        onTap: _showCustomerSelectionModal,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _selectedCustomerId != null ? color.primaryColor : Colors.transparent,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: _selectedCustomerId != null
                                ? color.primaryTint
                                : color.inputFill,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _selectedCustomerId != null ? Icons.person : Icons.person_outline,
                                color: color.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedCustomerId != null
                                      ? '$_selectedCustomerName${(_selectedCustomerPhone != null && _selectedCustomerPhone!.isNotEmpty) ? ' ($_selectedCustomerPhone)' : ''}'
                                      : '${l.selectCustomer} (${l.optional})',
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: _selectedCustomerId != null ? FontWeight.w600 : FontWeight.normal,
                                    color: _selectedCustomerId != null ? color.textDark : color.textHint,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (_selectedCustomerId != null)
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedCustomerId = null;
                                      _selectedCustomerName = null;
                                      _selectedCustomerPhone = null;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(4.0),
                                    decoration: BoxDecoration(
                                      color: color.surface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 14, color: color.textMuted),
                                  ),
                                )
                              else
                                const Icon(Icons.search, size: 18, color: color.textHint),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: color.primaryColor,
                        fixedSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
                      ),
                      icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
                      tooltip: l.quickRegisterCustomer,
                      onPressed: _showAddCustomerDialog,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search Bar & Barcode Scanner
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l.searchByNameOrCode,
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (val) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: color.primaryColor,
                    fixedSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
                  ),
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                  tooltip: l.lblScanBarcode,
                  onPressed: _openBarcodeScanner,
                ),
              ],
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
                              !_stockBreakdownLoaded || !_hasOutletStock ||
                              (_outletStockMap[p.id] ?? 0) > 0;
                          return hasSearchMatch && hasOutletStock;
                        }).toList();

                        if (filteredProducts.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.inventory_2_outlined, size: 48, color: color.textHint),
                                const SizedBox(height: 8),
                                Text(
                                  _selectedOutletId != null && _outletStockMap.isNotEmpty
                                      ? l.noProductsAvailableAtOutlet
                                      : l.noProductsFound,
                                  style: AppTextStyles.body.copyWith(color: color.textMuted),
                                ),
                              ],
                            ),
                          );
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 100),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isMobile ? 2 : 3,
                            childAspectRatio: isMobile ? 1.05 : 0.85,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (ctx, i) {
                            final prod = filteredProducts[i];
                            final outletStock = _outletStockMap.containsKey(prod.id)
                                ? _outletStockMap[prod.id]!
                                : prod.stock;
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: AppRadius.cardAll,
                                boxShadow: AppShadows.card,
                              ),
                              child: Material(
                                color: color.surface,
                                borderRadius: AppRadius.cardAll,
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () => _addToCart(prod),
                                  child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            alignment: Alignment.center,
                                            decoration: AppDecorations.iconCircle(color.primaryTint),
                                            child: const Icon(Icons.inventory_2_outlined, color: color.primaryColor, size: 19),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: outletStock > 0 ? color.successTint : color.dangerTint,
                                              borderRadius: BorderRadius.circular(AppRadius.pill),
                                            ),
                                            child: Text(
                                              '${outletStock.toInt()}',
                                              style: AppTextStyles.label.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: outletStock > 0 ? color.successText : color.dangerText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        prod.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleSmall.copyWith(height: 1.3),
                                      ),
                                      Text(
                                        '৳${prod.price.toStringAsFixed(2)}',
                                        style: AppTextStyles.title.copyWith(
                                          color: color.primaryColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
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
        color: color.pageBackgroundBottom,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: color.primaryTint,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_cart_outlined, color: color.primaryColor),
                      const SizedBox(width: 6),
                      Text('${l.cart} (${_cart.length})', style: AppTextStyles.title),
                    ],
                  ),
                  if (_cart.isNotEmpty)
                    TextButton(
                      onPressed: _clearCart,
                      child: Text(l.clearAll, style: AppTextStyles.titleSmall.copyWith(color: color.danger)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _cart.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_shopping_cart, size: 44, color: color.textHint),
                          const SizedBox(height: 6),
                          Text(l.tapProductsToAddToCart, style: AppTextStyles.caption),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: _cart.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 4),
                      itemBuilder: (ctx, i) {
                        final item = _cart[i];
                        return Container(
                          decoration: AppDecorations.card(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.titleSmall),
                                      Text('৳${item.price.toStringAsFixed(2)} x ${item.quantity}', style: AppTextStyles.caption),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.remove_circle_outline, color: color.danger, size: 22),
                                      onPressed: () => _updateQuantity(i, -1),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text('${item.quantity}', style: AppTextStyles.title),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: EdgeInsets.zero,
                                      icon: const Icon(Icons.add_circle_outline, color: color.primaryColor, size: 22),
                                      onPressed: () => _updateQuantity(i, 1),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 4),
                                Text('৳${item.total.toStringAsFixed(0)}', style: AppTextStyles.titleSmall),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: color.surface,
                boxShadow: AppShadows.bottomNav,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${l.subtotal}:', style: AppTextStyles.titleSmall),
                      Text('৳${_subtotal.toStringAsFixed(2)}', style: AppTextStyles.headline.copyWith(fontSize: 20, color: color.primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: AppButton(
                      variant: AppButtonVariant.primary,
                      icon: Icons.payment,
                      text: l.payAndCheckout,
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
                            backgroundColor: color.danger,
                            tooltip: l.clearCart,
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
                            '${l.cart} (${_cart.length}) • ৳${_subtotal.toStringAsFixed(0)}',
                            style: AppTextStyles.button.copyWith(color: Colors.white),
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

    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleCreated) {
          if (!mounted) return;
          final cartSnap = _pendingCartSnapshot;
          final saleSnap = _pendingSaleModel;
          _pendingCartSnapshot = null;
          _pendingSaleModel = null;
          setState(() {
            _isSubmittingSale = false;
            if (saleSnap != null) _deductSoldStock(saleSnap);
          });
          _clearCart();
          final savedOffline = state is SaleSavedOffline;
          SuccessSnackBar.showTop(
            context,
            icon: savedOffline ? Icons.cloud_queue_rounded : Icons.check_circle_rounded,
            duration: Duration(seconds: savedOffline ? 4 : 3),
            message: savedOffline ? l.saleSavedOffline : l.saleCompletedSuccessfully,
            subMessage: savedOffline
                ? l.saleSavedOfflineHint
                : (saleSnap != null && saleSnap.reference.isNotEmpty
                    ? '${l.ref} ${saleSnap.reference}'
                    : null),
          );
          if (cartSnap != null && saleSnap != null) {
            _showReceiptOptionsSheet(saleSnap, cartSnap);
          }
        } else if (state is SaleError) {
          if (!mounted) return;
          setState(() => _isSubmittingSale = false);
          _pendingCartSnapshot = null;
          _pendingSaleModel = null;
          WarningSnackBar.show(
            context,
            message: state is SaleOfflineSaveFailed ? l.saleOfflineSaveFailed : state.message,
          );
        }
      },
      child: GlobalScaffold(
        title: l.quickPosCounter,
        showBackButton: false,
        showNavBar: true,
        allowOffline: true,
        body: posContent(),
      ),
    );
  }
}

class _CustomerSelectionSheet extends StatefulWidget {
  final String? selectedCustomerId;
  final ValueChanged<UserModel?> onCustomerSelected;
  final VoidCallback onAddNewCustomer;

  const _CustomerSelectionSheet({
    required this.selectedCustomerId,
    required this.onCustomerSelected,
    required this.onAddNewCustomer,
  });

  @override
  State<_CustomerSelectionSheet> createState() => _CustomerSelectionSheetState();
}

class _CustomerSelectionSheetState extends State<_CustomerSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final userState = context.watch<UserBloc>().state;

    List<UserModel> allCustomers = [];
    if (userState is UserLoaded) {
      allCustomers = userState.users
          .where((u) =>
              !u.deleted &&
              (u.userType?.toUpperCase() == 'CUSTOMER' ||
                  u.roles.any((r) => r.toLowerCase() == 'customer')))
          .toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    final filteredCustomers = query.isEmpty
        ? allCustomers
        : allCustomers.where((c) {
            final fullName = '${c.firstName} ${c.lastName}'.toLowerCase();
            final phone = c.mobile.toLowerCase();
            final email = c.email.toLowerCase();
            return fullName.contains(query) || phone.contains(query) || email.contains(query);
          }).toList();

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final targetHeight = keyboardHeight > 0 ? (screenHeight * 0.90) : (screenHeight * 0.85);

    final showWalkInOption = query.isEmpty || 'walk-in guest'.contains(query);

    return Container(
      height: targetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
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
                color: color.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.people_alt_rounded, color: color.primaryColor, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.selectCustomer,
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
                            '${filteredCustomers.length}',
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
                    icon: const Icon(Icons.person_add_alt_1, color: color.primaryColor, size: 22),
                    tooltip: l.quickAddCustomer,
                    onPressed: widget.onAddNewCustomer,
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
                  hintText: l.searchByNameEmailOrPhone,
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
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                onChanged: (val) => setState(() {}),
              ),
            ),

            if (showWalkInOption) ...[
              const SizedBox(height: 4),

              // Walk-in / Guest Option
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: InkWell(
                  onTap: () {
                    widget.onCustomerSelected(null);
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: widget.selectedCustomerId == null
                          ? color.primaryColor.withValues(alpha: 0.08)
                          : color.inputFill,
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                      border: Border.all(
                        color: widget.selectedCustomerId == null
                            ? color.primaryColor.withValues(alpha: 0.5)
                            : color.divider,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: widget.selectedCustomerId == null
                              ? color.primaryColor.withValues(alpha: 0.15)
                              : color.divider,
                          child: Icon(
                            Icons.person_off_outlined,
                            size: 18,
                            color: widget.selectedCustomerId == null
                                ? color.primaryColor
                                : color.textMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l.selectCustomer} (${l.optional})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: widget.selectedCustomerId == null
                                      ? color.primaryColor
                                      : color.textDark,
                                ),
                              ),
                              Text(
                                'Walk-in / Guest sale without customer account',
                                style: TextStyle(fontSize: 11, color: color.textMuted),
                              ),
                            ],
                          ),
                        ),
                        if (widget.selectedCustomerId == null)
                          const Icon(Icons.check_circle, color: color.primaryColor, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],

            const Divider(height: 16, thickness: 0.8),

            // Customer List
            Expanded(
              child: userState is UserLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredCustomers.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_search_outlined, size: 36, color: color.textHint),
                                const SizedBox(height: 6),
                                Text(
                                  query.isEmpty
                                      ? 'No customers found'
                                      : 'No customers found matching "$query"',
                                  style: TextStyle(color: color.textMuted, fontSize: 13),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: color.primaryColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                  icon: const Icon(Icons.person_add, color: Colors.white, size: 16),
                                  label: Text(l.quickAddCustomer, style: const TextStyle(color: Colors.white, fontSize: 13)),
                                  onPressed: widget.onAddNewCustomer,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: filteredCustomers.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            thickness: 0.5,
                            indent: 64,
                            color: color.divider,
                          ),
                          itemBuilder: (ctx, idx) {
                            final cust = filteredCustomers[idx];
                            final isSelected = cust.userId == widget.selectedCustomerId;
                            final initials = (cust.firstName.isNotEmpty ? cust.firstName[0] : '') +
                                (cust.lastName.isNotEmpty ? cust.lastName[0] : '');

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? color.primaryColor
                                    : color.primaryColor.withValues(alpha: 0.12),
                                child: Text(
                                  initials.toUpperCase(),
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : color.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${cust.firstName} ${cust.lastName}',
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  if (cust.mobile.isNotEmpty) cust.mobile,
                                  if (cust.email.isNotEmpty && !cust.email.contains('@customer.local') && !cust.email.contains('@shopaide.com')) cust.email,
                                ].join(' • '),
                                style: TextStyle(fontSize: 12, color: color.textMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: color.primaryColor, size: 22)
                                  : null,
                              onTap: () {
                                widget.onCustomerSelected(cust);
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


