import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Brand/BrandBloc.dart';
import '../../Bloc/Brand/BrandEvent.dart';
import '../../Bloc/Brand/BrandState.dart';
import '../../Bloc/ProductCategory/ProductCategoryBloc.dart';
import '../../Bloc/ProductCategory/ProductCategoryEvent.dart';
import '../../Bloc/ProductCategory/ProductCategoryState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Component/Scanner/BarcodeScannerDialog.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';
import '../../Model/Brand/BrandModel.dart';
import '../../Model/ProductCategory/ProductCategoryModel.dart';
import 'BulkProductUploadScreen.dart';
import 'ViewProductScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<String> _unitOptions = [
    'PIECE', 'KG', 'GRAM', 'LITER', 'ML', 'BOX', 'PACK', 'DOZEN', 'METER'
  ];
  String _selectedUnit = 'PIECE';

  bool _isLoading = false;
  List<BrandModel> _brands = [];
  List<ProductCategoryModel> _categories = [];
  bool _loadingBrands = true;
  bool _loadingCategories = true;

  // Advanced section toggle
  bool _showAdvanced = false;

  final List<String> _statusOptions = ['AVAILABLE', 'OUT_OF_STOCK', 'LOW_STOCK'];
  String _selectedStatus = 'AVAILABLE';
  File? _pickedImage;

  String? _selectedBrandId;
  String? _selectedBrandName;
  String? _selectedCategoryId;
  String? _selectedCategoryName;

  String _getUnitLabel(String unit, BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    switch (unit) {
      case 'PIECE':
        return isBn ? 'পিস (Piece)' : 'Piece';
      case 'KG':
        return isBn ? 'কেজি (Kg)' : 'Kg';
      case 'GRAM':
        return isBn ? 'গ্রাম (Gram)' : 'Gram';
      case 'LITER':
        return isBn ? 'লিটার (Liter)' : 'Liter';
      case 'ML':
        return isBn ? 'মিলি (ml)' : 'ml';
      case 'BOX':
        return isBn ? 'বক্স (Box)' : 'Box';
      case 'PACK':
        return isBn ? 'প্যাক (Pack)' : 'Pack';
      case 'DOZEN':
        return isBn ? 'ডজন (Dozen)' : 'Dozen';
      case 'METER':
        return isBn ? 'মিটার (Meter)' : 'Meter';
      default:
        return unit;
    }
  }

  String _getStatusLabel(String status, BuildContext context) {
    switch (status) {
      case 'AVAILABLE':
        return AppLocalizations.of(context).inStock;
      case 'OUT_OF_STOCK':
        return AppLocalizations.of(context).outOfStock;
      case 'LOW_STOCK':
        return AppLocalizations.of(context).lowStock;
      default:
        return status;
    }
  }

  /// Auto-generate a unique product code from the name
  String _generateCode(String name) {
    final base = name.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '_');
    final ts = DateTime.now().millisecondsSinceEpoch % 100000;
    return '${base}_$ts';
  }

  @override
  void initState() {
    super.initState();
    context.read<BrandBloc>().add(LoadBrand());
    context.read<ProductCategoryBloc>().add(LoadProductCategory());
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  /// Show a quick-create dialog for a brand and return the created BrandModel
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
      if (mounted) context.read<BrandBloc>().add(CreateBrand(data));
    }
  }

  /// Show a quick-create dialog for a category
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
      if (mounted) context.read<ProductCategoryBloc>().add(CreateProductCategory(data));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addNewProduct,
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).productCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (context) => ViewProductScreen(),
                ),
                    (route) => route.isFirst,
              );
            });
          } else if (state is ProductCreatedImageFailed) {
            WarningSnackBar.show(context, message: AppLocalizations.of(context).productCreatedButImageUploadFailedRetryFromProductDetails);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (context) => ViewProductScreen(),
                ),
                    (route) => route.isFirst,
              );
            });
          }

          if (state is ProductError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return MultiBlocListener(
            listeners: [
              BlocListener<BrandBloc, BrandState>(
                listener: (context, brandState) {
                  if (brandState is BrandLoaded) {
                    setState(() {
                      _brands = brandState.brands;
                      _loadingBrands = false;
                    });
                  }
                  if (brandState is BrandCreated) {
                    // Reload brands and auto-select the newest one
                    context.read<BrandBloc>().add(LoadBrand());
                    SuccessSnackBar.show(context, message: AppLocalizations.of(context).brandCreatedSuccessfully);
                  }
                  if (brandState is BrandError) {
                    setState(() {
                      _loadingBrands = false;
                    });
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadBrands);
                  }
                },
              ),
              BlocListener<ProductCategoryBloc, ProductCategoryState>(
                listener: (context, categoryState) {
                  if (categoryState is ProductCategoryLoaded) {
                    setState(() {
                      _categories = categoryState.productCategories;
                      _loadingCategories = false;
                    });
                  }
                  if (categoryState is ProductCategoryCreated) {
                    context.read<ProductCategoryBloc>().add(LoadProductCategory());
                    SuccessSnackBar.show(context, message: AppLocalizations.of(context).categoryCreatedSuccessfully);
                  }
                  if (categoryState is ProductCategoryError) {
                    setState(() {
                      _loadingCategories = false;
                    });
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadCategories);
                  }
                },
              ),
            ],
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
              child: FormCard(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bulk Upload Shortcut Banner
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.primaryColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.table_chart_outlined, color: color.primaryColor, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppLocalizations.of(context).bulkUploadProducts,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 2),
                              const Text('এক্সেল বা CSV ফাইল থেকে একসাথে একাধিক পণ্য আপলোড করুন',
                                  style: TextStyle(fontSize: 11, color: color.textMuted)),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            AppPageRoute(builder: (_) => const BulkProductUploadScreen()),
                          ),
                          child: const Text('আপলোড'),
                        ),
                      ],
                    ),
                  ),
                  Text(AppLocalizations.of(context).productInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  // --- Basic Fields ---
                  TextInputField(
                    controller: _nameController,
                    label: AppLocalizations.of(context).productName,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context).uniqueProductCodeAutoGenerated,
                    style: TextStyle(fontSize: 12, color: color.textMuted, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _priceController,
                    label: AppLocalizations.of(context).price2,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  DropDownInputField<String>(
                    value: _selectedUnit,
                    label: AppLocalizations.of(context).unit,
                    items: _unitOptions
                        .map((u) => DropdownMenuItem(value: u, child: Text(_getUnitLabel(u, context))))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedUnit = value);
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Category (required but with quick-create) ---
                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),

                  // --- Advanced (Optional) Toggle ---
                  InkWell(
                    onTap: () => setState(() => _showAdvanced = !_showAdvanced),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: color.divider,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.inputBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _showAdvanced ? Icons.expand_less : Icons.expand_more,
                            color: color.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _showAdvanced
                                  ? AppLocalizations.of(context).hideAdvancedOptions
                                  : AppLocalizations.of(context).showAdvancedOptions,
                              style: TextStyle(color: color.textMuted, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_showAdvanced) ...[
                    const SizedBox(height: 16),

                    TextInputField(
                      controller: _barcodeController,
                      label: AppLocalizations.of(context).barcode,
                      hintText: AppLocalizations.of(context).optionalProductBarcode,
                      suffixIcon: const Icon(Icons.qr_code_scanner, color: color.info),
                      onSuffixPressed: () async {
                        final scanned = await BarcodeScannerDialog.scan(context);
                        if (scanned != null && scanned.isNotEmpty) {
                          setState(() {
                            _barcodeController.text = scanned;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    DropDownInputField<String>(
                      value: _selectedStatus,
                      label: AppLocalizations.of(context).status2,
                      items: _statusOptions
                          .map((String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(_getStatusLabel(value, context)),
                              ))
                          .toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedStatus = newValue!;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context).pleaseSelectStatus;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildBrandDropdown(),
                    const SizedBox(height: 16),

                    TextInputField(
                      controller: _descriptionController,
                      label: AppLocalizations.of(context).description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    Text(AppLocalizations.of(context).productImage, style: AppText.BodyText()),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: color.divider,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: color.inputBorder),
                          ),
                          child: _pickedImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(_pickedImage!, fit: BoxFit.cover),
                                )
                              : Icon(Icons.image_outlined, size: 40, color: color.textHint),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.photo_library),
                                label: Text(AppLocalizations.of(context).pickImage),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Theme.of(context).primaryColor,
                                ),
                              ),
                              if (_pickedImage != null)
                                TextButton.icon(
                                  onPressed: () => setState(() => _pickedImage = null),
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  label: Text(AppLocalizations.of(context).remove),
                                  style: TextButton.styleFrom(foregroundColor: color.danger),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      onPressed: _isLoading ? null : _createProduct,
                      text: _isLoading
                          ? AppLocalizations.of(context).creatingEllipsis
                          : AppLocalizations.of(context).createProduct,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandDropdown() {
    if (_loadingBrands) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${AppLocalizations.of(context).brand} (${AppLocalizations.of(context).optional})',
                style: AppText.BodyText(),
              ),
            ),
            TextButton.icon(
              onPressed: _quickCreateBrand,
              icon: const Icon(Icons.add, size: 16),
              label: Text(AppLocalizations.of(context).addNewBrandBtn, style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedBrandId,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).selectBrandOptional,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: [
            DropdownMenuItem<String>(
              value: null,
              child: Text(AppLocalizations.of(context).noBrand),
            ),
            ..._brands.map((brand) {
              return DropdownMenuItem<String>(
                value: brand.id,
                child: Text(brand.name),
              );
            }),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedBrandId = newValue;
              if (newValue != null) {
                final selected = _brands.firstWhere((b) => b.id == newValue);
                _selectedBrandName = selected.name;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    if (_loadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLocalizations.of(context).category2,
                style: AppText.BodyText(),
              ),
            ),
            TextButton.icon(
              onPressed: _quickCreateCategory,
              icon: const Icon(Icons.add, size: 16),
              label: Text(AppLocalizations.of(context).addNewCategory, style: const TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategoryId,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).selectCategory,
            hintText: _categories.isEmpty ? AppLocalizations.of(context).noCategoriesAvailable : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: _categories.map((category) {
            return DropdownMenuItem<String>(
              value: category.id,
              child: Text(category.name),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedCategoryId = newValue;
              if (newValue != null) {
                final selected = _categories.firstWhere((c) => c.id == newValue);
                _selectedCategoryName = selected.name;
              }
            });
          },
        ),
      ],
    );
  }

  Future<void> _createProduct() async {
    if (_nameController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).productNameCannotBeEmpty);
      return;
    }

    final price = double.tryParse(_priceController.text);
    if (_priceController.text.trim().isEmpty || price == null || price < 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidPrice);
      return;
    }

    if (_selectedCategoryId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectACategory);
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final productData = {
      "name": _nameController.text.trim(),
      "code": _generateCode(_nameController.text.trim()),
      if (_barcodeController.text.trim().isNotEmpty)
        "barcode": _barcodeController.text.trim(),
      "price": price,
      "costPrice": price, // Defaults to selling price until updated by purchases via AVCO
      "unitOfMeasure": _selectedUnit,
      "stock": 0.0,
      "description": _descriptionController.text.trim(),
      "status": _selectedStatus,
      "brandId": _selectedBrandId,
      "categoryId": _selectedCategoryId,
      "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
    };

    try {
      context.read<ProductBloc>().add(CreateProduct(productData, imageFile: _pickedImage));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}