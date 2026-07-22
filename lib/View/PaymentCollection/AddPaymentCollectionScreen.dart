import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionBloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionEvent.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DateInputField.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'ViewPaymentCollectionScreen.dart';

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

  String? _selectedPaymentTypeId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
  }

  @override
  Widget build(BuildContext context) {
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
                MaterialPageRoute(
                    builder: (context) => const ViewPaymentCollectionScreen()),
                (route) => false,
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
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).collectionInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).reference2,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _amountController,
                  label: AppLocalizations.of(context).amount2,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),
                DateInputField(
                  controller: _dateController,
                  label: AppLocalizations.of(context).collectionDate,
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
                      onChanged: (value) =>
                          setState(() => _selectedPaymentTypeId = value),
                    );
                  },
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isLoading ? null : _create,
                    text: _isLoading ? 'Saving...' : 'Record Collection',
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _create() async {
    if (_referenceController.text.trim().isEmpty ||
        _amountController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidAmount);
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      "reference": _referenceController.text.trim(),
      "amount": amount,
      if (_dateController.text.trim().isNotEmpty)
        "collectionDate": _dateController.text.trim(),
      if (_selectedPaymentTypeId != null)
        "paymentType": {"id": int.tryParse(_selectedPaymentTypeId!)},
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
