import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Coupon/CouponBloc.dart';
import '../../Bloc/Coupon/CouponEvent.dart';
import '../../Bloc/Coupon/CouponState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DateInputField.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'ViewCouponScreen.dart';

class AddCouponScreen extends StatefulWidget {
  const AddCouponScreen({super.key});

  @override
  State<AddCouponScreen> createState() => _AddCouponScreenState();
}

class _AddCouponScreenState extends State<AddCouponScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _maxUsesController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();

  String _discountType = 'PERCENTAGE';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addCoupon,
      body: BlocConsumer<CouponBloc, CouponState>(
        listener: (context, state) {
          if (state is CouponCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).couponCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(builder: (context) => const ViewCouponScreen()),
                (route) => route.isFirst,
              );
            });
          }
          if (state is CouponError) {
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
                Text(AppLocalizations.of(context).couponInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _codeController,
                  label: AppLocalizations.of(context).couponCode,
                  hintText: AppLocalizations.of(context).eGSummer20,
                ),
                const SizedBox(height: 16),
                DropDownInputField<String>(
                  value: _discountType,
                  label: AppLocalizations.of(context).discountType,
                  items:  [
                    DropdownMenuItem(value: 'PERCENTAGE', child: Text(AppLocalizations.of(context).percentage)),
                    DropdownMenuItem(value: 'FIXED', child: Text(AppLocalizations.of(context).fixedAmount)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _discountType = value);
                  },
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _valueController,
                  label: AppLocalizations.of(context).discountValue,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _maxUsesController,
                  label: AppLocalizations.of(context).maxUses,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DateInputField(
                  controller: _expiryController,
                  label: AppLocalizations.of(context).expiryDate,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isLoading ? null : _createCoupon,
                    text: _isLoading ? 'Creating...' : 'Create Coupon',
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

  Future<void> _createCoupon() async {
    if (_codeController.text.trim().isEmpty || _valueController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    final value = double.tryParse(_valueController.text.trim());
    if (value == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidDiscountValue);
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      "code": _codeController.text.trim(),
      "discountType": _discountType,
      "discountValue": value,
      if (_maxUsesController.text.trim().isNotEmpty)
        "maxUses": int.tryParse(_maxUsesController.text.trim()),
      if (_expiryController.text.trim().isNotEmpty)
        "expiryDate": _expiryController.text.trim(),
    };

    try {
      context.read<CouponBloc>().add(CreateCoupon(data));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _maxUsesController.dispose();
    _expiryController.dispose();
    super.dispose();
  }
}
