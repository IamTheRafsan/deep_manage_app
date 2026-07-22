import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/SaleReturn/SaleReturnBloc.dart';
import '../../Bloc/SaleReturn/SaleReturnEvent.dart';
import '../../Bloc/SaleReturn/SaleReturnState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'SaleReturnDetailScreen.dart';

class ViewSaleReturnScreen extends StatefulWidget {
  const ViewSaleReturnScreen({super.key});

  @override
  State<ViewSaleReturnScreen> createState() => _ViewSaleReturnScreenState();
}

class _ViewSaleReturnScreenState extends State<ViewSaleReturnScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SaleReturnBloc>().add(LoadSaleReturns());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).saleReturns,
      body: BlocBuilder<SaleReturnBloc, SaleReturnState>(
        builder: (context, state) {
          if (state is SaleReturnLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is SaleReturnLoaded) {
            final saleReturns = state.saleReturns;

            if (saleReturns.isEmpty) {
              return _emptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<SaleReturnBloc>().add(LoadSaleReturns());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: saleReturns.length,
                      itemBuilder: (context, index) {
                        final saleReturn = saleReturns[index];

                        return ViewCard(
                          title: saleReturn.reference,
                          subtitle:
                          "Sale: ${saleReturn.saleReference ?? saleReturn.saleId}\nAmount: ৳ ${saleReturn.totalReturnAmount.toStringAsFixed(2)}",
                          icon: Icons.assignment_return_outlined,
                          dateText: saleReturn.returnDate ?? '',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SaleReturnDetailScreen(
                                  saleReturnId: saleReturn.id,
                                ),
                              ),
                            );

                            context.read<SaleReturnBloc>().add(LoadSaleReturns());
                          },
                        );
                      },
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: saleReturns.length,
                      itemBuilder: (context, index) {
                        final saleReturn = saleReturns[index];

                        return ViewCard(
                          title: saleReturn.reference,
                          subtitle:
                          "Sale: ${saleReturn.saleReference ?? saleReturn.saleId}\nAmount: ৳ ${saleReturn.totalReturnAmount.toStringAsFixed(2)}",
                          icon: Icons.assignment_return_outlined,
                          dateText: saleReturn.returnDate ?? '',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SaleReturnDetailScreen(
                                  saleReturnId: saleReturn.id,
                                ),
                              ),
                            );

                            context.read<SaleReturnBloc>().add(LoadSaleReturns());
                          },
                        );
                      },
                    ),
            );
          }

          if (state is SaleReturnError) {
            return Center(child: Text(state.message));
          }

          return Center(child: Text(AppLocalizations.of(context).noSaleReturnsAvailable));
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Text(AppLocalizations.of(context).noSaleReturnsFound),
    );
  }
}