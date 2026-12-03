import 'package:deep_manage_app/Utility/ConfirmDialog.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Buttons/RedButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Service/FileExportService.dart';
import '../../Styles/AppText.dart';
import '../../Component/Cards/InfoCard.dart';
import '../../Styles/Color.dart';
import 'UpdateSaleScreen.dart';

class SaleDetailScreen extends StatefulWidget {
  final String saleId;

  const SaleDetailScreen({super.key, required this.saleId});

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
  }

  bool _downloadingPdf = false;

  void _restoreSale(SaleModel sale) {
    context.read<SaleBloc>().add(RestoreSale(sale.id));
  }

  Future<void> _downloadPdf(SaleModel sale) async {
    if (_downloadingPdf) return;
    setState(() => _downloadingPdf = true);
    try {
      final bytes = await context.read<SaleBloc>().saleRepository.getSalePdf(sale.id);
      await FileExportService.saveAndShare(
        bytes: bytes,
        fileName: 'receipt_${sale.reference}.pdf',
        mimeType: 'application/pdf',
      );
      if (mounted) SuccessSnackBar.show(context, message: AppLocalizations.of(context).receiptReady);
    } catch (e) {
      if (mounted) WarningSnackBar.show(context, message: "Download failed: $e");
    } finally {
      if (mounted) setState(() => _downloadingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).saleDetails,
      onBackPressed: () {
        final saleBloc = context.read<SaleBloc>();
        Navigator.of(context).pop();
        saleBloc.add(LoadSales());
      },
      body: BlocConsumer<SaleBloc, SaleState>(
        listener: (context, state) {
          if (state is SaleDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleDeletedSuccessfully);
            context.read<SaleBloc>().add(LoadSales());
            Navigator.pop(context);
          }

          if (state is SaleRestored) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleRestoredSuccessfully);
            context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
          }

          if (state is SaleUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleUpdatedSuccessfully);
            context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
          }

          if (state is SaleError) {
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is SaleLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is SaleLoadedSingle) {
            final sale = state.sale;

            return Column(
              children: [
                Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sale Header Card with Deleted Status
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: sale.deleted ? Colors.red.shade50 : color.cardBackgroundColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: sale.deleted ? Colors.red : color.primaryColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: sale.deleted ? Colors.red : color.primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            sale.reference,
                                            style: AppText.HeadingText(),
                                          ),
                                          const SizedBox(height: 4),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Summary Card
                          Card(
                            elevation: 2,
                            color: color.cardBackgroundColor,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(AppLocalizations.of(context).totalItems,
                                        style: TextStyle(
                                          color: color.textMuted,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        sale.saleItems.length.toString(),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(AppLocalizations.of(context).totalQuantity,
                                        style: TextStyle(
                                          color: color.textMuted,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        sale.saleItems.fold<double>(
                                          0,
                                              (sum, item) => sum + ((item['quantity'] ?? 0).toDouble()),
                                        ).toString(),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(AppLocalizations.of(context).totalAmount,
                                        style: TextStyle(
                                          color: color.textMuted,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${(sale.totalAmount ?? 0).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Sale Information
                          Text(AppLocalizations.of(context).saleInformation,
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          InfoCard(
                            icon: Icons.store,
                            title: AppLocalizations.of(context).outlet,
                            value: sale.outletName ?? "Outlet Name",
                          ),
                          const SizedBox(height: 12),

                          InfoCard(
                            icon: Icons.account_circle,
                            title: AppLocalizations.of(context).customer,
                            value: sale.customerName ?? "Customer Name",
                          ),
                          const SizedBox(height: 12),

                          InfoCard(
                            icon: Icons.account_circle,
                            title: AppLocalizations.of(context).soldBy,
                            value: sale.soldByName ?? "Sold By Name",
                          ),
                          const SizedBox(height: 12),


                          if (sale.paymentTypeName != null && sale.paymentTypeName!.isNotEmpty)
                            Column(
                              children: [
                                InfoCard(
                                  icon: Icons.payment_outlined,
                                  title: AppLocalizations.of(context).paymentType,
                                  value: sale.paymentTypeName!,
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),

                          InfoCard(
                            icon: Icons.info_outline,
                            title: AppLocalizations.of(context).paymentStatus,
                            value: sale.paymentStatus ?? 'UNPAID',
                          ),
                          const SizedBox(height: 12),

                          InfoCard(
                            icon: Icons.attach_money,
                            title: AppLocalizations.of(context).paidAmount,
                            value: "৳${(sale.paidAmount ?? 0.0).toStringAsFixed(2)}",
                          ),
                          const SizedBox(height: 12),

                          InfoCard(
                            icon: Icons.calendar_today_outlined,
                            title: AppLocalizations.of(context).saleDate,
                            value: sale.saleDate ?? 'N/A',
                          ),

                          const SizedBox(height: 28),

                          // Sale Items
                          Text(AppLocalizations.of(context).saleItems,
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          if (sale.saleItems.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                border: Border.all(color: color.inputBorder),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(AppLocalizations.of(context).noItemsFound,
                                  style: TextStyle(color: color.textMuted),
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: sale.saleItems.length,
                              itemBuilder: (context, index) {
                                final item = sale.saleItems[index];
                                final quantity = item['quantity'] ?? 0.0;
                                final salePrice = item['salePrice'] ?? 0.0;
                                final totalPrice = (item['itemTotal'] ?? (quantity * salePrice)).toDouble();
                                final productName = item['productName']?.toString() ?? 'Unknown Product';

                                return Card(
                                  color: color.cardBackgroundColor,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${AppLocalizations.of(context).quantity}: $quantity',
                                              style: TextStyle(color: color.textMuted),
                                            ),
                                            Text(
                                              '${AppLocalizations.of(context).price}: \$$salePrice',
                                              style: TextStyle(color: color.textMuted),
                                            ),
                                            Text(
                                              '${AppLocalizations.of(context).lblTotal}: \$$totalPrice',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                          const SizedBox(height: 28),

                          // Audit Information
                          Text(AppLocalizations.of(context).auditInformation,
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          InfoCard(
                            icon: Icons.calendar_today_outlined,
                            title: AppLocalizations.of(context).createdDate,
                            value: "${sale.createdDate ?? 'N/A'} ${sale.createdTime != null ? 'at ${sale.createdTime}' : ''}",
                          ),

                          if (sale.updatedDate != null && sale.updatedDate!.isNotEmpty)
                            Column(
                              children: [
                                const SizedBox(height: 12),
                                InfoCard(
                                  icon: Icons.update_outlined,
                                  title: AppLocalizations.of(context).lastUpdated,
                                  value: "${sale.updatedDate} ${sale.updatedTime != null ? 'at ${sale.updatedTime}' : ''}",
                                ),
                              ],
                            ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    )
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _downloadingPdf ? null : () => _downloadPdf(sale),
                      icon: _downloadingPdf
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: Text(_downloadingPdf ? "Preparing..." : "Download Receipt (PDF)"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: color.primaryColor,
                        side: const BorderSide(color: color.primaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                CustomSafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: RedButton(
                            text: AppLocalizations.of(context)?.deleteSale ?? 'Delete Sale',
                            onPressed: () async {
                              final confirmed = await ConfirmDialog.show(context);
                              if (confirmed && context.mounted) {
                                context.read<SaleBloc>().add(DeleteSale(sale.id));
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            text: AppLocalizations.of(context)?.updateSale ?? 'Update Sale',
                            onPressed: () {
                              Navigator.push(
                                context,
                                AppPageRoute(
                                  builder: (context) => UpdateSaleScreen(
                                      saleId: sale.id),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                )
              ],
            );
          }

          if (state is SaleError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).errorLoadingSale,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color.textMuted),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noSaleInformationAvailable),
          );
        },
      ),
    );
  }
}