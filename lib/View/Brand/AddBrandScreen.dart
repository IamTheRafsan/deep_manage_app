import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Brand/BrandBloc.dart';
import '../../Bloc/Brand/BrandEvent.dart';
import '../../Bloc/Brand/BrandState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import 'ViewBrandScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class AddBrandScreen extends StatefulWidget {
  const AddBrandScreen({super.key});

  @override
  State<AddBrandScreen> createState() => _AddBrandScreenState();
}

class _AddBrandScreenState extends State<AddBrandScreen> {
  final TextEditingController _nameController = TextEditingController();

  bool _isLoading = false;

  /// Auto-generates a brand code from the name, e.g. "Nike Sports" → "NIKE_SPORTS"
  String _generateCode(String name) {
    final base = name.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '_');
    final ts = DateTime.now().millisecondsSinceEpoch % 100000;
    return '${base}_$ts';
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addNewBrand,
      body: BlocConsumer<BrandBloc, BrandState>(
        listener: (context, state) {
          if (state is BrandCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).brandCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (context) => ViewBrandScreen(),
                ),
                    (route) => route.isFirst,
              );
            });
          }

          if (state is BrandError) {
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
                Text(AppLocalizations.of(context).brandInformation,
                  style: AppText.SubHeadingText(),
                ),
                const SizedBox(height: 16),

                TextInputField(
                  controller: _nameController,
                  label: AppLocalizations.of(context).brandName,
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).autoCodeHint,
                  style: AppTextStyles.caption,
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    onPressed: _isLoading ? null : _createBrand,
                    text: _isLoading
                        ? AppLocalizations.of(context).creatingEllipsis
                        : AppLocalizations.of(context).createBrand,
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

  Future<void> _createBrand() async {
    if (_nameController.text.trim().isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final brandData = {
      "name": _nameController.text.trim(),
      "code": _generateCode(_nameController.text.trim()),
      "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
    };

    try {
      context.read<BrandBloc>().add(CreateBrand(brandData));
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