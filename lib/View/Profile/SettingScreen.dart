import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/ShopSettings/ShopSettingsBloc.dart';
import '../../Bloc/ShopSettings/ShopSettingsEvent.dart';
import '../../Bloc/ShopSettings/ShopSettingsState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/ShopSettings/ShopSettingsModel.dart';
import '../Settings/NotificationSettingsScreen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController();

  bool _isSaving = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    context.read<ShopSettingsBloc>().add(LoadShopSettings());
  }

  void _prefill(ShopSettingsModel settings) {
    if (_prefilled) return;
    _shopNameController.text = settings.shopName ?? '';
    _addressController.text = settings.address ?? '';
    _contactController.text = settings.contactNumber ?? '';
    _emailController.text = settings.email ?? '';
    _currencyController.text = settings.currencySymbol ?? '';
    _prefilled = true;
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).shopSettings,
      body: BlocConsumer<ShopSettingsBloc, ShopSettingsState>(
        listener: (context, state) {
          if (state is ShopSettingsLoaded) {
            _prefill(state.settings);
            if (_isSaving) setState(() => _isSaving = false);
          }
          if (state is ShopSettingsSaved) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).settingsSavedSuccessfully);
          }
          if (state is ShopSettingsError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isSaving = false);
          }
        },
        builder: (context, state) {
          if (state is ShopSettingsLoading && !_prefilled) {
            return const Center(child: CustomCircularIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).shopInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _shopNameController,
                  label: AppLocalizations.of(context).shopName,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _addressController,
                  label: AppLocalizations.of(context).address,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _contactController,
                  label: AppLocalizations.of(context).contactNumber,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _emailController,
                  label: AppLocalizations.of(context).email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _currencyController,
                  label: AppLocalizations.of(context).currencySymbol,
                  hintText: 'e.g. \$',
                ),

                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isSaving ? null : _save,
                    text: _isSaving ? AppLocalizations.of(context).savingEllipsis : AppLocalizations.of(context).saveSettings,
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

  Future<void> _save() async {
    if (_shopNameController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).shopNameIsRequired);
      return;
    }

    setState(() => _isSaving = true);

    final data = {
      "shopName": _shopNameController.text.trim(),
      "address": _addressController.text.trim(),
      "contactNumber": _contactController.text.trim(),
      "email": _emailController.text.trim(),
      "currencySymbol": _currencyController.text.trim(),
    };

    context.read<ShopSettingsBloc>().add(SaveShopSettings(data));
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

}
