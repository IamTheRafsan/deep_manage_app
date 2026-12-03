import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionBloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionEvent.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Repository/SaleRepository.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DateInputField.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'ViewPaymentCollectionScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class AddPaymentCollectionScreen extends StatefulWidget {
  const AddPaymentCollectionScreen({super.key});

  @override
  State<AddPaymentCollectionScreen> createState() =>
      _AddPaymentCollectionScreenState();
}

class _AddPaymentCollectionScreenState
    extends State<AddPaymentCollectionScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  List<SaleModel> _dueSales = [];
  SaleModel? _selectedSale;
  bool _isLoadingSales = true;

  String? _selectedPaymentTypeId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    _fetchDueSales();
  }

  Future<void> _fetchDueSales() async {
    try {
      final saleRepo = context.read<SaleRepository>();
      List<SaleModel> sales = await saleRepo.getAllSales();

      final nonDeletedSales = sales.where((s) => !s.deleted).toList();

      setState(() {
        _dueSales = nonDeletedSales;
        _isLoadingSales = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint("_fetchDueSales uncaught error: $e");
      setState(() => _isLoadingSales = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double totalAmt = _selectedSale?.totalAmount ?? 0.0;
    final double paidAmt = _selectedSale?.paidAmount ?? 0.0;
    final double remainingDue = totalAmt - paidAmt;

    return GlobalScaffold(
      title: AppLocalizations.of(context).addPaymentCollection,
      body: BlocConsumer<PaymentCollectionBloc, PaymentCollectionState>(
        listener: (context, state) {
          if (state is PaymentCollectionCreated) {
            SuccessSnackBar.show(context,
                message: AppLocalizations.of(context).paymentCollectionRecordedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                    builder: (context) => const ViewPaymentCollectionScreen()),
                (route) => route.isFirst,
              );
            });
          }
          if (state is PaymentCollectionError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).collectionInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),

                // Due Sales Dropdown
                _isLoadingSales
                    ? const Center(child: CircularProgressIndicator())
                    : DropDownInputField<String>(
                        value: _selectedSale?.id.toString(),
                        label: AppLocalizations.of(context).selectSaleUnpaidPartial,
                        hintText: _dueSales.isEmpty ? 'No due sales found' : 'Select a sale order',
                        // Reference on the first line; customer, status and due
                        // underneath (also searchable).
                        subtitleOf: subtitleLookup(_dueSales, (s) => s.id.toString(), (sale) {
                          final due = (sale.totalAmount ?? 0.0) - (sale.paidAmount ?? 0.0);
                          final statusText = sale.paymentStatus ?? 'UNPAID';
                          final customer = sale.customerName;
                          return "${customer != null && customer.isNotEmpty ? '$customer · ' : ''}$statusText - Due: ৳${due.toStringAsFixed(2)}";
                        }),
                        items: _dueSales.map((sale) {
                          return DropdownMenuItem<String>(
                            value: sale.id.toString(),
                            child: Text(sale.reference),
                          );
                        }).toList(),
                        onChanged: (saleIdStr) {
                          if (saleIdStr == null) return;
                          final selected = _dueSales.firstWhere(
                            (s) => s.id.toString() == saleIdStr,
                            orElse: () => _dueSales.first,
                          );
                          setState(() {
                            _selectedSale = selected;
                            final due = (selected.totalAmount ?? 0.0) - (selected.paidAmount ?? 0.0);
                            _amountController.text = due > 0 ? due.toStringAsFixed(2) : '';
                          });
                        },
                      ),

                if (_selectedSale != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.info.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.info.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${AppLocalizations.of(context).lblTotal}: ৳${totalAmt.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text("${AppLocalizations.of(context).lblPaid}: ৳${paidAmt.toStringAsFixed(2)}", style: const TextStyle(color: color.success, fontWeight: FontWeight.w600)),
                        Text("${AppLocalizations.of(context).lblDue}: ৳${remainingDue.toStringAsFixed(2)}", style: const TextStyle(color: color.danger, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                TextInputField(
                  controller: _amountController,
                  label: AppLocalizations.of(context).amount2,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),

                const SizedBox(height: 16),
                BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                  builder: (context, ptState) {
                    final items = <DropdownMenuItem<String>>[];
                    if (ptState is PaymentTypeLoaded) {
                      for (final pt in ptState.paymentTypes) {
                        items.add(DropdownMenuItem(
                          value: pt.id,
                          child: Text(pt.name),
                        ));
                      }
                    }
                    return DropDownInputField<String>(
                      value: _selectedPaymentTypeId,
                      label: AppLocalizations.of(context).paymentType,
                      hintText: AppLocalizations.of(context).selectPaymentType,
                      items: items,
                      onChanged: (value) => setState(() => _selectedPaymentTypeId = value),
                    );
                  },
                ),

                const SizedBox(height: 16),
                DateInputField(
                  controller: _dateController,
                  label: AppLocalizations.of(context).collectionDate,
                ),

                const SizedBox(height: 16),
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).referenceOptional,
                  hintText: AppLocalizations.of(context).optionalLeaveBlankToSkip,
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isLoading ? null : _create,
                    text: _isLoading ? AppLocalizations.of(context).savingEllipsis : AppLocalizations.of(context).recordCollection,
                  ),
                ),
                const SizedBox(height: 20),
              ],
            )),
          );
        },
      ),
    );
  }

  Future<void> _create() async {
    if (_selectedSale == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectSaleToRecordPayment);
      return;
    }

    if (_amountController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidAmount);
      return;
    }

    final totalAmt = _selectedSale?.totalAmount ?? 0.0;
    final paidAmt = _selectedSale?.paidAmount ?? 0.0;
    final remainingDue = totalAmt - paidAmt;

    if (amount > remainingDue) {
      WarningSnackBar.show(context, message: "Payment amount (\$${amount.toStringAsFixed(2)}) exceeds remaining due (\$${remainingDue.toStringAsFixed(2)}).");
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      "saleId": int.tryParse(_selectedSale!.id),
      "amount": amount,
      if (_selectedPaymentTypeId != null)
        "paymentTypeId": int.tryParse(_selectedPaymentTypeId!),
      if (_dateController.text.trim().isNotEmpty)
        "collectionDate": _dateController.text.trim(),
      if (_referenceController.text.trim().isNotEmpty)
        "reference": _referenceController.text.trim(),
    };

    try {
      context.read<PaymentCollectionBloc>().add(CreatePaymentCollection(data));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }
}
