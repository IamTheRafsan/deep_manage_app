import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Expense/ExpenseBloc.dart';
import '../../Bloc/Expense/ExpenseEvent.dart';
import '../../Bloc/Expense/ExpenseState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Buttons/RedButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Component/Cards/InfoCard.dart';
import '../../Styles/Color.dart';
import '../../Utility/ConfirmDialog.dart';
import 'UpdateExpenseScreen.dart';

class ExpenseDetailScreen extends StatefulWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(LoadExpenseById(widget.expenseId));
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).expenseDetails,
      onBackPressed: () {
        final bloc = context.read<ExpenseBloc>();
        Navigator.of(context).pop();
        bloc.add(LoadExpense());
      },
      body: BlocConsumer<ExpenseBloc, ExpenseState>(
        listener: (context, state) {
          if (state is ExpenseDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).expenseDeletedSuccessfully);
            context.read<ExpenseBloc>().add(LoadExpense());
            Navigator.pop(context);
          }

          if (state is ExpenseUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).expenseUpdatedSuccessfully);
            context.read<ExpenseBloc>().add(LoadExpenseById(widget.expenseId));
          }

          if (state is ExpenseError) {
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is ExpenseLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ExpenseLoadedSingle) {
            final expense = state.expense;

            // Determine status color - Fixed for backend enum
            Color statusColor;
            switch (expense.status) {
              case 'PAID':
                statusColor = Colors.green;
                break;
              case 'UNPAID':
                statusColor = Colors.orange;
                break;
              case 'DUE':
                statusColor = Colors.red;
                break;
              default:
                statusColor = color.textMuted;
            }

            // Get user name from user object
            final userName = expense.user != null
                ? '${expense.user!.firstName} ${expense.user!.lastName}'
                : 'Unknown';

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Expense Header Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: color.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.primaryColor,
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
                                      color: color.primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.money_off_outlined,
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
                                          expense.name,
                                          style: AppText.HeadingText(),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            expense.status,
                                            style: AppText.BodyText().copyWith(
                                              color: statusColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "${AppLocalizations.of(context).amount}: ৳${expense.amount.toStringAsFixed(2)}",
                                style: AppText.SubHeadingText().copyWith(
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Expense Information Section
                        Text(AppLocalizations.of(context).expenseDetails,
                          style: AppText.SubHeadingText(),
                        ),
                        const SizedBox(height: 16),

                        InfoCard(
                          icon: Icons.category_outlined,
                          title: AppLocalizations.of(context).category,
                          value: expense.categoryName ?? 'N/A',
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.description_outlined,
                          title: AppLocalizations.of(context).description,
                          value: expense.description.isNotEmpty ? expense.description : 'No description',
                        ),

                        const SizedBox(height: 28),

                        // Related Information Section
                        Text(AppLocalizations.of(context).relatedInformation,
                          style: AppText.SubHeadingText(),
                        ),
                        const SizedBox(height: 16),

                        InfoCard(
                          icon: Icons.payment_outlined,
                          title: AppLocalizations.of(context).paymentType,
                          value: expense.paymentTypeName ?? 'N/A',
                        ),
                        const SizedBox(height: 12),

                        if (expense.warehouseName != null && expense.warehouseName!.isNotEmpty)
                          InfoCard(
                            icon: Icons.warehouse_outlined,
                            title: AppLocalizations.of(context).warehouse,
                            value: expense.warehouseName!,
                          ),
                        const SizedBox(height: 12),

                        if (expense.outletName != null && expense.outletName!.isNotEmpty)
                          InfoCard(
                            icon: Icons.store_outlined,
                            title: AppLocalizations.of(context).outlet,
                            value: expense.outletName!,
                          ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.person_outlined,
                          title: AppLocalizations.of(context).assignedUser,
                          value: userName,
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
                          value: "${expense.created_date ?? 'N/A'} at ${expense.created_time ?? 'N/A'}",
                        ),
                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.update_outlined,
                          title: AppLocalizations.of(context).lastUpdated,
                          value: "${expense.updated_date ?? 'N/A'} at ${expense.updated_time ?? 'N/A'}",
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                CustomSafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: RedButton(
                          text: AppLocalizations.of(context)?.deleteExpense ?? 'Delete Expense',
                          onPressed: () async {
                            final confirmed = await ConfirmDialog.show(context);
                            if (confirmed && context.mounted) {
                              context.read<ExpenseBloc>().add(DeleteExpense(expense.id));
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          text: AppLocalizations.of(context)?.updateExpense ?? 'Update Expense',
                          onPressed: () {
                            Navigator.push(
                              context,
                              AppPageRoute(
                                builder: (context) => UpdateExpenseScreen(
                                  expenseId: expense.id,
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

          if (state is ExpenseError) {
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
                  Text(AppLocalizations.of(context).errorLoadingExpense,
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
                      context.read<ExpenseBloc>().add(LoadExpenseById(widget.expenseId));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noExpenseInformationAvailable),
          );
        },
      ),
    );
  }
}