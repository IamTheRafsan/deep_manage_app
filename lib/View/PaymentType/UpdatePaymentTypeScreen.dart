import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class UpdatePaymentTypeScreen extends StatefulWidget {
  final String paymentTypeId;

  const UpdatePaymentTypeScreen({super.key, required this.paymentTypeId});

  @override
  State<UpdatePaymentTypeScreen> createState() => _UpdatePaymentTypeScreenState();
}

class _UpdatePaymentTypeScreenState extends State<UpdatePaymentTypeScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  bool _initialDataLoaded = false;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    context.read<PaymentTypeBloc>().add(LoadPaymentTypeById(widget.paymentTypeId));
    _getCurrentUser();
  }

  Future<void> _getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updatePaymentType,
      body: BlocConsumer<PaymentTypeBloc, PaymentTypeState>(
        listener: (context, state) {
          if (state is PaymentTypeLoadedSingle && !_initialDataLoaded) {
            final paymentType = state.paymentType;
            _nameController.text = paymentType.name;
            _initialDataLoaded = true;
          }

          if (state is PaymentTypeUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).paymentTypeUpdatedSuccessfully2);
            Navigator.pop(context);
          }

          if (state is PaymentTypeError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          if (state is PaymentTypeLoading && !_initialDataLoaded) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(AppLocalizations.of(context).loadingPaymentTypeData,
                    style: TextStyle(
                      fontSize: 16,
                      color: color.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is PaymentTypeLoadedSingle && state.paymentType.deleted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.block,
                    size: 64,
                    color: color.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).paymentTypeIsDeleted,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).thisPaymentTypeHasBeenDeletedAndCannotBeUpdated,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color.textMuted),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(AppLocalizations.of(context).goBack),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).paymentTypeInformation,
                  style: AppText.SubHeadingText(),
                ),
                const SizedBox(height: 24),

                TextInputField(
                  controller: _nameController,
                  label: AppLocalizations.of(context).paymentTypeName,
                  hintText: AppLocalizations.of(context).eGCashCreditCardBankTransfer,
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _updatePaymentType,
                    isLoading: _isLoading,
                    text: AppLocalizations.of(context)?.updatePaymentType ?? 'Update Payment Type',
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

  Future<void> _updatePaymentType() async {
    if (_nameController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterPaymentTypeName);
      return;
    }

    if (_currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).userNotAuthenticated);
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final updatedData = {
      "name": _nameController.text.trim(),
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "updated_by_id": _currentUserId,
    };

    try {
      context.read<PaymentTypeBloc>().add(UpdatePaymentType(widget.paymentTypeId, updatedData));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}