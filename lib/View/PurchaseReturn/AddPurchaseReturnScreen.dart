import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnBloc.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnEvent.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnState.dart';
import '../../Bloc/Purchase/PurchaseBloc.dart';
import '../../Bloc/Purchase/PurchaseEvent.dart';
import '../../Bloc/Purchase/PurchaseState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Component/Buttons/CustomButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/PurchaseSearchableSelector.dart';
import '../../Component/SnackBar/ErrorSnackBar.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Purchase/PurchaseModel.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class AddPurchaseReturnScreen extends StatefulWidget {
  const AddPurchaseReturnScreen({super.key});

  @override
  State<AddPurchaseReturnScreen> createState() => _AddPurchaseReturnScreenState();
}

class _AddPurchaseReturnScreenState extends State<AddPurchaseReturnScreen> {
  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController();
  final _reasonController = TextEditingController();
  final _dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));

  String? _selectedPurchaseId;
  List<PurchaseModel> _cachedPurchases = [];
  List<Map<String, dynamic>> _selectedPurchaseItems = [];
  final List<Map<String, dynamic>> _returnItems = [];

  @override
  void initState() {
    super.initState();
    context.read<PurchaseBloc>().add(LoadPurchases());
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _reasonController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPurchaseId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAPurchase);
      return;
    }
    if (_returnItems.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseAddAtLeastOneItemToReturn);
      return;
    }

    final data = {
      if (_referenceController.text.isNotEmpty) 'reference': _referenceController.text,
      'purchaseId': int.tryParse(_selectedPurchaseId!) ?? 0,
      'returnDate': _dateController.text,
      'reason': _reasonController.text,
      'items': _returnItems,
    };

    context.read<PurchaseReturnBloc>().add(CreatePurchaseReturn(data));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PurchaseReturnBloc, PurchaseReturnState>(
      listener: (context, state) {
        if (state is PurchaseReturnCreated) {
          SuccessSnackBar.show(context, message: state.message);
          context.read<ProductBloc>().add(LoadProduct());
          Navigator.pop(context);
        } else if (state is PurchaseReturnError) {
          ErrorSnackBar.show(context, message: state.message);
        }
      },
      child: GlobalScaffold(
        title: AppLocalizations.of(context).addPurchaseReturn,
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
          child: FormCard(child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoCard(),
                const SizedBox(height: 16),
                _buildItemsCard(),
                const SizedBox(height: 24),
                BlocBuilder<PurchaseReturnBloc, PurchaseReturnState>(
                  builder: (context, state) {
                    return CustomButton(
                      title: AppLocalizations.of(context).savePurchaseReturn,
                      isLoading: state is PurchaseReturnLoading,
                      onTap: _submitForm,
                    );
                  },
                ),
              ],
            ),
          )),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _referenceController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).referenceOptional,
                hintText: AppLocalizations.of(context).optionalLeaveBlankToSkip,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            BlocConsumer<PurchaseBloc, PurchaseState>(
              listener: (context, state) {
                if (state is PurchaseLoaded) {
                  _cachedPurchases = state.purchases.where((p) => !p.deleted).toList();
                } else if (state is PurchaseLoadedSingle) {
                  setState(() {
                    _selectedPurchaseItems = List<Map<String, dynamic>>.from(state.purchase.purchaseItems);
                  });
                }
              },
              builder: (context, state) {
                if (state is PurchaseLoaded) {
                  _cachedPurchases = state.purchases.where((p) => !p.deleted).toList();
                }

                return PurchaseSearchableSelector(
                  selectedPurchaseId: _selectedPurchaseId,
                  purchases: _cachedPurchases,
                  isLoading: state is PurchaseLoading && _cachedPurchases.isEmpty,
                  onPurchaseSelected: (p) {
                    setState(() {
                      _selectedPurchaseId = p.id;
                      _returnItems.clear(); // Reset items on purchase change
                    });
                    context.read<PurchaseBloc>().add(LoadPurchaseById(p.id));
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dateController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context).returnDate, border: OutlineInputBorder()),
              readOnly: true,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                );
                if (date != null) {
                  setState(() => _dateController.text = DateFormat('yyyy-MM-dd').format(date));
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context).reason, border: OutlineInputBorder()),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).returnItems,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _selectedPurchaseId != null ? _showItemSelectionModal : null,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(AppLocalizations.of(context).addItem),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            if (_returnItems.isEmpty)
              Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text(AppLocalizations.of(context).noItemsAddedYet)))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _returnItems.length,
                separatorBuilder: (c, i) => const Divider(),
                itemBuilder: (context, index) {
                  final item = _returnItems[index];
                  return Row(
                    children: [
                      Expanded(flex: 3, child: Text(item['productName'] ?? 'Unknown')),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          initialValue: item['quantity'].toString(),
                          decoration: InputDecoration(labelText: AppLocalizations.of(context).qty, isDense: true),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (val) {
                            final qty = double.tryParse(val) ?? 0;
                            _returnItems[index]['quantity'] = qty;
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: color.danger),
                        onPressed: () => setState(() => _returnItems.removeAt(index)),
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

  void _showItemSelectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: Column(
            children: [
              AppBar(
                title: Text(AppLocalizations.of(context).selectPurchaseItem),
                automaticallyImplyLeading: false,
                actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context))],
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _selectedPurchaseItems.length,
                  itemBuilder: (context, index) {
                    final pItem = _selectedPurchaseItems[index];
                    final pItemId = int.tryParse(pItem['id']?.toString() ?? '0');
                    return ListTile(
                      title: Text(pItem['productName'] ?? ''),
                      subtitle: Text("${AppLocalizations.of(context).lblPurchasedQty}: ${pItem['quantity']} | ${AppLocalizations.of(context).price}: ৳${pItem['purchasePrice']}"),
                      onTap: () {
                        if (!_returnItems.any((e) => e['purchaseItemId'] == pItemId)) {
                          setState(() {
                            _returnItems.add({
                              'purchaseItemId': pItemId,
                              'productName': pItem['productName'],
                              'quantity': double.tryParse(pItem['quantity']?.toString() ?? '1') ?? 1.0,
                            });
                          });
                        }
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
