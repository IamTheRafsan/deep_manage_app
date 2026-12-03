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
import '../../Component/Inputs/ProductSearchableSelector.dart';
import 'package:deep_manage_app/Styles/Color.dart';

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
    final productState = context.read<ProductBloc>().state;
    final List<ProductModel> products =
        productState is ProductLoaded ? productState.products : [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProductTransferSelectionSheet(
        products: products,
        onProductSelected: (product) {
          if (!_transferItems.any((e) => e.productId == int.tryParse(product.id))) {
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
        },
      ),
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

// ---------------------------------------------------------------------------
// Searchable product selection sheet for Stock Transfer
// ---------------------------------------------------------------------------
class _ProductTransferSelectionSheet extends StatefulWidget {
  final List<ProductModel> products;
  final ValueChanged<ProductModel> onProductSelected;

  const _ProductTransferSelectionSheet({
    required this.products,
    required this.onProductSelected,
  });

  @override
  State<_ProductTransferSelectionSheet> createState() =>
      _ProductTransferSelectionSheetState();
}

class _ProductTransferSelectionSheetState
    extends State<_ProductTransferSelectionSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = query.isEmpty
        ? widget.products
        : widget.products.where((p) {
            final name = (p.name ?? '').toLowerCase();
            final code = (p.code ?? '').toLowerCase();
            final barcode = (p.barcode ?? '').toLowerCase();
            final brand = (p.brandName ?? '').toLowerCase();
            final category = (p.categoryName ?? '').toLowerCase();
            return name.contains(query) ||
                code.contains(query) ||
                barcode.contains(query) ||
                brand.contains(query) ||
                category.contains(query);
          }).toList();

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final targetHeight =
        keyboardHeight > 0 ? screenHeight * 0.90 : screenHeight * 0.85;

    return Container(
      height: targetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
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
                  const Icon(Icons.inventory_2_rounded, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.selectProduct,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.divider,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${filtered.length}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Search bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: l.searchProductPlaceholder,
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: color.inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: color.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Colors.blue, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  filled: true,
                  fillColor: color.inputFill,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const Divider(height: 16, thickness: 0.8),
            // Product list
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              size: 36, color: color.textHint),
                          const SizedBox(height: 6),
                          Text(
                            query.isEmpty
                                ? 'No products available'
                                : 'No products found matching "$query"',
                            style: TextStyle(
                                color: color.textMuted, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.5,
                        indent: 64,
                        color: color.divider,
                      ),
                      itemBuilder: (ctx, idx) {
                        final p = filtered[idx];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                Colors.blue.withValues(alpha: 0.12),
                            child: const Icon(Icons.inventory_2_outlined,
                                size: 20, color: Colors.blue),
                          ),
                          title: Text(
                            p.name ?? '',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          subtitle: Text(
                            (p.code ?? '').isNotEmpty
                                ? '${AppLocalizations.of(context).lblCode}: ${p.code}'
                                : '',
                            style: TextStyle(
                                fontSize: 12,
                                color: color.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            widget.onProductSelected(p);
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
