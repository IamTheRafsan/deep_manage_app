import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/RedButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:deep_manage_app/Component/SnackBar/SuccessSnackBar.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/SaleReturn/SaleReturnBloc.dart';
import '../../Bloc/SaleReturn/SaleReturnEvent.dart';
import '../../Bloc/SaleReturn/SaleReturnState.dart';
import 'UpdateSaleReturnScreen.dart';

class SaleReturnDetailScreen extends StatefulWidget {
  final int saleReturnId;

  const SaleReturnDetailScreen({
    super.key,
    required this.saleReturnId,
  });

  @override
  State<SaleReturnDetailScreen> createState() => _SaleReturnDetailScreenState();
}

class _SaleReturnDetailScreenState extends State<SaleReturnDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SaleReturnBloc>().add(LoadSaleReturnById(widget.saleReturnId));
  }

  String _money(double value) => "৳ ${value.toStringAsFixed(2)}";

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).saleReturnDetails,
      onBackPressed: () {
        final bloc = context.read<SaleReturnBloc>();
        Navigator.of(context).pop();
        bloc.add(LoadSaleReturns());
      },
      body: BlocConsumer<SaleReturnBloc, SaleReturnState>(
        listener: (context, state) {
          if (state is SaleReturnDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleReturnDeletedSuccessfully);
            context.read<SaleReturnBloc>().add(LoadSaleReturns());
            Navigator.pop(context);
          }

          if (state is SaleReturnUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleReturnUpdatedSuccessfully);
            context.read<SaleReturnBloc>().add(LoadSaleReturnById(widget.saleReturnId));
          }

          if (state is SaleReturnError) {
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is SaleReturnLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SaleReturnLoadedSingle) {
            final saleReturn = state.saleReturn;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: color.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: color.primaryColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: color.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.assignment_return_outlined,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  saleReturn.reference,
                                  style: AppText.HeadingText(),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        Text(AppLocalizations.of(context).returnSummary, style: AppText.SubHeadingText()),
                        const SizedBox(height: 16),

                        InfoCard(
                          icon: Icons.receipt_long_outlined,
                          title: AppLocalizations.of(context).saleReference,
                          value: saleReturn.saleReference ?? saleReturn.saleId.toString(),
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.calendar_today_outlined,
                          title: AppLocalizations.of(context).returnDate,
                          value: saleReturn.returnDate ?? "N/A",
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.inventory_2_outlined,
                          title: AppLocalizations.of(context).totalReturnQuantity,
                          value: saleReturn.totalReturnQuantity.toStringAsFixed(2),
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.account_balance_wallet_outlined,
                          title: AppLocalizations.of(context).totalReturnAmount,
                          value: _money(saleReturn.totalReturnAmount),
                        ),

                        if (saleReturn.reason != null && saleReturn.reason!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          InfoCard(
                            icon: Icons.notes_outlined,
                            title: AppLocalizations.of(context).reason,
                            value: saleReturn.reason!,
                          ),
                        ],

                        const SizedBox(height: 28),

                        Text(AppLocalizations.of(context).returnedItems, style: AppText.SubHeadingText()),
                        const SizedBox(height: 12),

                        Column(
                          children: saleReturn.items.map((item) {
                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: color.cardBackgroundColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: color.primaryColor.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName ?? "Product ${item.productId}",
                                    style: AppText.SubHeadingText(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text("${AppLocalizations.of(context).lblCode}: ${item.productCode ?? 'N/A'}", style: AppText.BodyText()),
                                  Text("${AppLocalizations.of(context).quantity}: ${item.quantity}", style: AppText.BodyText()),
                                  Text("${AppLocalizations.of(context).price}: ${_money(item.price)}", style: AppText.BodyText()),
                                  Text("${AppLocalizations.of(context).lblTotal}: ${_money(item.total)}", style: AppText.BodyText()),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                CustomSafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: RedButton(
                          text: "Delete",
                          onPressed: () {
                            context.read<SaleReturnBloc>().add(
                              DeleteSaleReturn(saleReturn.id),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          text: AppLocalizations.of(context).update,
                          onPressed: () {
                            Navigator.push(
                              context,
                              AppPageRoute(
                                builder: (_) => UpdateSaleReturnScreen(
                                  saleReturnId: saleReturn.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return Center(child: Text(AppLocalizations.of(context).noSaleReturnInformationAvailable));
        },
      ),
    );
  }
}