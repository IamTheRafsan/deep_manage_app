import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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
import '../../Styles/AppText.dart';
import '../../Model/Brand/BrandModel.dart';
import '../../Model/ProductCategory/ProductCategoryModel.dart';

class UpdateProductScreen extends StatefulWidget {
  final String productId;

  const UpdateProductScreen({super.key, required this.productId});

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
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
  bool _initialDataLoaded = false;
  List<BrandModel> _brands = [];
  List<ProductCategoryModel> _categories = [];
  bool _loadingBrands = true;
  bool _loadingCategories = true;

  final List<String> _statusOptions = ['AVAILABLE', 'OUT_OF_STOCK', 'LOW_STOCK'];
  String _selectedStatus = 'AVAILABLE';

  String? _selectedBrandId;
  String? _selectedBrandName;
  String? _selectedCategoryId;
  String? _selectedCategoryName;

  // Add these to track when data is ready
  bool _brandsLoaded = false;
  bool _categoriesLoaded = false;
  bool _productDataLoaded = false;

  late final List<DropdownMenuItem<String>> statusMenuItems = _statusOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  @override
  void initState() {
    super.initState();
    // Load all data
    context.read<ProductBloc>().add(LoadProductById(widget.productId));
    context.read<BrandBloc>().add(LoadBrand());
    context.read<ProductCategoryBloc>().add(LoadProductCategory());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updateProduct,
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProductBloc, ProductState>(
            listener: (context, state) {
              if (state is ProductLoadedSingle) {
                final product = state.product;

                // Set product data
                _nameController.text = product.name;
                _codeController.text = product.code;
                _barcodeController.text = product.barcode ?? '';
                _priceController.text = product.price.toString();
                _costPriceController.text = product.costPrice?.toString() ?? '';
                _stockController.text = product.stock.toString();
                _descriptionController.text = product.description ?? '';
                _selectedStatus = product.status;
                final unit = product.unitOfMeasure;
                _selectedUnit = (unit != null && _unitOptions.contains(unit)) ? unit : 'PIECE';
                _selectedBrandId = product.brandId;
                _selectedCategoryId = product.categoryId;

                _productDataLoaded = true;
                _initialDataLoaded = true;

                // Once product data is loaded, check if we need to update UI
                if (_brandsLoaded && _categoriesLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {});
                    }
                  });
                }
              }

              if (state is ProductUpdated) {
                SuccessSnackBar.show(context, message: AppLocalizations.of(context).productUpdatedSuccessfully2);
                Navigator.pop(context);
              }

              if (state is ProductError) {
                WarningSnackBar.show(context, message: state.message);
                setState(() => _isLoading = false);
              }
            },
          ),
          BlocListener<BrandBloc, BrandState>(
            listener: (context, brandState) {
              if (brandState is BrandLoaded) {
                setState(() {
                  _brands = brandState.brands;
                  _loadingBrands = false;
                  _brandsLoaded = true;
                });

                // If product data is already loaded, select the brand
                if (_productDataLoaded && _selectedBrandId != null) {
                  // Ensure the brand exists in the loaded list
                  final brandExists = _brands.any((brand) => brand.id == _selectedBrandId);
                  if (!brandExists) {
                    // If brand doesn't exist in list, clear selection
                    _selectedBrandId = null;
                    _selectedBrandName = null;
                  }
                }
              }
              if (brandState is BrandError) {
                setState(() {
                  _loadingBrands = false;
                  _brandsLoaded = true;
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
                  _categoriesLoaded = true;
                });

                // If product data is already loaded, select the category
                if (_productDataLoaded && _selectedCategoryId != null) {
                  // Ensure the category exists in the loaded list
                  final categoryExists = _categories.any((category) => category.id == _selectedCategoryId);
                  if (!categoryExists) {
                    // If category doesn't exist in list, clear selection
                    _selectedCategoryId = null;
                    _selectedCategoryName = null;
                  }
                }
              }
              if (categoryState is ProductCategoryError) {
                setState(() {
                  _loadingCategories = false;
                  _categoriesLoaded = true;
                });
                WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadCategories);
              }
            },
          ),
        ],
        child: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading && !_initialDataLoaded) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(AppLocalizations.of(context).loadingProductData,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context).productInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _nameController,
                    label: AppLocalizations.of(context).productName,
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _codeController,
                    label: AppLocalizations.of(context).productCode,
                  ),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).noteProductCodeMustBeUnique,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextInputField(
                          controller: _priceController,
                          label: AppLocalizations.of(context).price2,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextInputField(
                          controller: _stockController,
                          label: AppLocalizations.of(context).stock,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextInputField(
                          controller: _costPriceController,
                          label: AppLocalizations.of(context).costPrice,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropDownInputField<String>(
                          value: _selectedUnit,
                          label: AppLocalizations.of(context).unit,
                          items: _unitOptions
                              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => _selectedUnit = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _barcodeController,
                    label: AppLocalizations.of(context).barcode,
                    hintText: AppLocalizations.of(context).optionalProductBarcode,
                  ),
                  const SizedBox(height: 16),

                  DropDownInputField<String>(
                    value: _selectedStatus,
                    label: AppLocalizations.of(context).status2,
                    items: statusMenuItems,
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedStatus = newValue!;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select status';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildBrandDropdown(),
                  const SizedBox(height: 16),

                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _descriptionController,
                    label: AppLocalizations.of(context).description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      onPressed: _isLoading ? null : _updateProduct,
                      text: _isLoading ? 'Updating...' : 'Update Product',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandDropdown() {
    if (_loadingBrands) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).brand,
            style: AppText.BodyText(),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 12),
                Text(AppLocalizations.of(context).loadingBrands,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context).brand,
          style: AppText.BodyText(),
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
              child: Text(AppLocalizations.of(context).noBrand, style: const TextStyle(color: Colors.grey)),
            ),
            ..._brands.map((brand) {
              return DropdownMenuItem<String>(
                value: brand.id,
                child: Text(brand.name),
              );
            }).toList(),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedBrandId = newValue;
              if (newValue != null) {
                final selected = _brands.firstWhere((b) => b.id == newValue);
                _selectedBrandName = selected.name;
              } else {
                _selectedBrandName = null;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    if (_loadingCategories) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).category,
            style: AppText.BodyText(),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 12),
                Text(AppLocalizations.of(context).loadingCategories,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context).category,
          style: AppText.BodyText(),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedCategoryId,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).selectCategoryOptional,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          items: [
            DropdownMenuItem<String>(
              value: null,
              child: Text(AppLocalizations.of(context).noCategory, style: const TextStyle(color: Colors.grey)),
            ),
            ..._categories.map((category) {
              return DropdownMenuItem<String>(
                value: category.id,
                child: Text(category.name),
              );
            }).toList(),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedCategoryId = newValue;
              if (newValue != null) {
                final selected = _categories.firstWhere((c) => c.id == newValue);
                _selectedCategoryName = selected.name;
              } else {
                _selectedCategoryName = null;
              }
            });
          },
        ),
      ],
    );
  }

  Future<void> _updateProduct() async {
    if (_nameController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: 'Product name is required.');
      return;
    }

    if (_codeController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).productCodeCannotBeEmpty);
      return;
    }

    final price = double.tryParse(_priceController.text);
    if (_priceController.text.trim().isEmpty || price == null || price < 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidPrice);
      return;
    }

    final stock = double.tryParse(_stockController.text);
    if (_stockController.text.trim().isEmpty || stock == null || stock < 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidStockQuantity);
      return;
    }

    if (_selectedCategoryId == null) {
      WarningSnackBar.show(context, message: 'Category is required. Please select a category.');
      return;
    }

    final costPrice = double.tryParse(_costPriceController.text.trim());
    if (_costPriceController.text.trim().isEmpty || costPrice == null || costPrice < 0) {
      WarningSnackBar.show(context, message: 'Cost price is required. Please enter a valid cost price.');
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final updatedData = {
      "name": _nameController.text.trim(),
      "code": _codeController.text.trim(),
      if (_barcodeController.text.trim().isNotEmpty)
        "barcode": _barcodeController.text.trim(),
      "price": price,
      "costPrice": costPrice,
      "unitOfMeasure": _selectedUnit,
      "stock": stock,
      "description": _descriptionController.text.trim(),
      "status": _selectedStatus,
      "brandId": _selectedBrandId,
      "categoryId": _selectedCategoryId,
      "updated_Date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_Time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
    };

    // Remove null values
    updatedData.removeWhere((key, value) => value == null);

    try {
      context.read<ProductBloc>().add(UpdateProduct(widget.productId, updatedData));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}