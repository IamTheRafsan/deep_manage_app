import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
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
import 'ViewProductScreen.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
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
  List<BrandModel> _brands = [];
  List<ProductCategoryModel> _categories = [];
  bool _loadingBrands = true;
  bool _loadingCategories = true;

  final List<String> _statusOptions = ['AVAILABLE', 'OUT_OF_STOCK', 'LOW_STOCK'];
  String _selectedStatus = 'AVAILABLE';
  File? _pickedImage;

  String? _selectedBrandId;
  String? _selectedBrandName;
  String? _selectedCategoryId;
  String? _selectedCategoryName;

  late final List<DropdownMenuItem<String>> statusMenuItems = _statusOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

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
                MaterialPageRoute(
                  builder: (context) => ViewProductScreen(),
                ),
                    (route) => false,
              );
            });
          } else if (state is ProductCreatedImageFailed) {
            WarningSnackBar.show(context, message: AppLocalizations.of(context).productCreatedButImageUploadFailedRetryFromProductDetails);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => ViewProductScreen(),
                ),
                    (route) => false,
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
                  const SizedBox(height: 16),

                  Text(AppLocalizations.of(context).productImage, style: AppText.BodyText()),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: _pickedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(_pickedImage!, fit: BoxFit.cover),
                              )
                            : Icon(Icons.image_outlined, size: 40, color: Colors.grey[400]),
                      ),
                      const SizedBox(width: 16),
                      Column(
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
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      onPressed: _isLoading ? null : _createProduct,
                      text: _isLoading ? 'Creating...' : 'Create Product',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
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
              child: Text(AppLocalizations.of(context).noBrand),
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
              child: Text(AppLocalizations.of(context).noCategory),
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
              }
            });
          },
        ),
      ],
    );
  }

  Future<void> _createProduct() async {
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
    final productData = {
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
    _codeController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}