import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'ViewTaxRateScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class AddTaxRateScreen extends StatefulWidget {
  const AddTaxRateScreen({super.key});

  @override
  State<AddTaxRateScreen> createState() => _AddTaxRateScreenState();
}

class _AddTaxRateScreenState extends State<AddTaxRateScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addTaxRate,
      body: BlocConsumer<TaxRateBloc, TaxRateState>(
        listener: (context, state) {
          if (state is TaxRateCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).taxRateCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(builder: (context) => const ViewTaxRateScreen()),
                (route) => route.isFirst,
              );
            });
          }
          if (state is TaxRateError) {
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
                Text(AppLocalizations.of(context).taxRateInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _nameController,
                  label: AppLocalizations.of(context).name,
                  hintText: AppLocalizations.of(context).eGVatGst,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _rateController,
                  label: AppLocalizations.of(context).rate,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isLoading ? null : _createTaxRate,
                    text: _isLoading ? AppLocalizations.of(context).creatingEllipsis : AppLocalizations.of(context).createTaxRate,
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

  Future<void> _createTaxRate() async {
    if (_nameController.text.trim().isEmpty || _rateController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    final rate = double.tryParse(_rateController.text.trim());
    if (rate == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidRate);
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      "name": _nameController.text.trim(),
      "rate": rate,
    };

    try {
      context.read<TaxRateBloc>().add(CreateTaxRate(data));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rateController.dispose();
    super.dispose();
  }
}
