import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockTransfer/StockTransferBloc.dart';
import '../../Bloc/StockTransfer/StockTransferEvent.dart';
import '../../Bloc/StockTransfer/StockTransferState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Component/Buttons/CustomButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/StockTransfer/StockTransferModel.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Model/Warehouse/WarehouseModel.dart';
import '../../Model/Outlet/OutletModel.dart';
import 'package:intl/intl.dart';

class AddStockTransferScreen extends StatefulWidget {
  const AddStockTransferScreen({super.key});

  @override
  State<AddStockTransferScreen> createState() => _AddStockTransferScreenState();
}

class _AddStockTransferScreenState extends State<AddStockTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  final _referenceController = TextEditingController();

  WarehouseModel? _selectedWarehouse;
  WarehouseModel? _selectedDestinationWarehouse;

  List<StockTransferItemModel> _transferItems = [];

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(LoadProduct());
    context.read<WarehouseBloc>().add(LoadWarehouse());
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _dateController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWarehouse == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).pleaseSelectASourceWarehouse)));
      return;
    }
    if (_selectedDestinationWarehouse == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).pleaseSelectADestinationWarehouse)));
      return;
    }
    if (_selectedWarehouse!.id == _selectedDestinationWarehouse!.id) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).sourceAndDestinationCannotBeSame)));
      return;
    }
    if (_transferItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).pleaseAddAtLeastOneProduct)));
      return;
    }

    final model = StockTransferModel(
      reference: _referenceController.text.isNotEmpty ? _referenceController.text : null,
      fromWarehouseId: int.tryParse(_selectedWarehouse!.id),
      toWarehouseId: int.tryParse(_selectedDestinationWarehouse!.id),
      transferDate: _dateController.text,
      reason: _reasonController.text,
      items: _transferItems,
    );

    context.read<StockTransferBloc>().add(CreateStockTransfer(model));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StockTransferBloc, StockTransferState>(
      listener: (context, state) {
        if (state is StockTransferSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.pop(context);
        } else if (state is StockTransferError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: GlobalScaffold(
        title: AppLocalizations.of(context).addStockTransfer,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ResponsiveLayout.isMobile(context)
              ? _buildMobileLayout()
              : _buildDesktopLayout(),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBasicInfoCard(),
          const SizedBox(height: 16),
          _buildItemsCard(),
          const SizedBox(height: 24),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: _buildBasicInfoCard(),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildItemsCard(),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context).transferDetails, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _referenceController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).referenceOptional,
                hintText: AppLocalizations.of(context).optionalLeaveBlankToSkip,
                prefixIcon: const Icon(Icons.numbers),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dateController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).date,
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            _buildSourceWarehouseDropdown(),
            const SizedBox(height: 16),
            _buildDestinationWarehouseDropdown(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).reason,
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceWarehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CircularProgressIndicator();
        } else if (state is WarehouseLoaded) {
          final activeWarehouses = state.warehouses.where((w) => !w.deleted).toList();
          return DropdownButtonFormField<WarehouseModel>(
            decoration: InputDecoration(
              labelText: "${AppLocalizations.of(context).fromWarehouse} *",
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.warehouse),
            ),
            value: _selectedWarehouse,
            items: activeWarehouses.map((w) {
              return DropdownMenuItem(value: w, child: Text(w.name ?? ''));
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedWarehouse = val;
              });
            },
            validator: (value) => value == null ? AppLocalizations.of(context).pleaseSelectASourceWarehouse : null,
          );
        }
        return Text(AppLocalizations.of(context).errorLoadingWarehouses2);
      },
    );
  }

  Widget _buildDestinationWarehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CircularProgressIndicator();
        } else if (state is WarehouseLoaded) {
          final activeWarehouses = state.warehouses.where((w) => !w.deleted).toList();
          return DropdownButtonFormField<WarehouseModel>(
            decoration: InputDecoration(
              labelText: "${AppLocalizations.of(context).toWarehouse} *",
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.warehouse),
            ),
            value: _selectedDestinationWarehouse,
            items: activeWarehouses.map((w) {
              return DropdownMenuItem(value: w, child: Text(w.name ?? ''));
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedDestinationWarehouse = val;
              });
            },
            validator: (value) => value == null ? AppLocalizations.of(context).pleaseSelectADestinationWarehouse : null,
          );
        }
        return Text(AppLocalizations.of(context).errorLoadingWarehouses2);
      },
    );
  }

  Widget _buildItemsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).transferItems,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _showProductSelectionModal,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(AppLocalizations.of(context).addProduct),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            if (_transferItems.isEmpty)
              Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(child: Text(AppLocalizations.of(context).noItemsAddedYet)),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _transferItems.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final item = _transferItems[index];
                  return Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(item.productName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          initialValue: item.quantity.toString(),
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context).qty,
                            isDense: true,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (val) {
                            final qty = double.tryParse(val) ?? 0;
                            _transferItems[index] = StockTransferItemModel(
                              productId: item.productId,
                              productName: item.productName,
                              productCode: item.productCode,
                              quantity: qty,
                            );
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _transferItems.removeAt(index);
                          });
                        },
                      )
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showProductSelectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Column(
            children: [
              AppBar(
                title: Text(AppLocalizations.of(context).selectProduct),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))
                ],
              ),
              Expanded(
                child: BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state is ProductLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is ProductLoaded) {
                      final products = state.products;
                      return ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ListTile(
                            leading: const Icon(Icons.inventory_2),
                            title: Text(product.name ?? ''),
                            subtitle: Text("${AppLocalizations.of(context).productCode}: ${product.code ?? ''}"),
                            onTap: () {
                              if (!_transferItems.any((e) => e.productId == product.id)) {
                                setState(() {
                                  _transferItems.add(
                                    StockTransferItemModel(
                                      productId: int.tryParse(product.id),
                                      productName: product.name,
                                      productCode: product.code,
                                      quantity: 1.0,
                                    ),
                                  );
                                });
                              }
                              Navigator.pop(context);
                            },
                          );
                        },
                      );
                    }
                    return Center(child: Text(AppLocalizations.of(context).errorLoadingProducts2));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<StockTransferBloc, StockTransferState>(
      builder: (context, state) {
        return CustomButton(
          title: AppLocalizations.of(context).saveStockTransfer,
          isLoading: state is StockTransferLoading,
          onTap: _submitForm,
        );
      },
    );
  }
}
