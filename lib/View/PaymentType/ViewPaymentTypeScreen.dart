import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../PaymentType/PaymentTypeDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/PaymentType/AddPaymentTypeScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewPaymentTypeScreen extends StatefulWidget {
  const ViewPaymentTypeScreen({super.key});

  @override
  State<ViewPaymentTypeScreen> createState() => _ViewPaymentTypeScreenState();
}

class _ViewPaymentTypeScreenState extends State<ViewPaymentTypeScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addPaymentType,
        permission: 'CREATE_PAYMENT_TYPE',
        screen: () => const AddPaymentTypeScreen(),
        onReturn: () => context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).paymentTypes,
      body: BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
        builder: (context, state) {
          if (state is PaymentTypeLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is PaymentTypeLoaded) {
            final allPaymentTypes = state.paymentTypes;
            final paymentTypes = _searchQuery.isEmpty
                ? allPaymentTypes
                : allPaymentTypes.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.orange.shade50,
                    child: Row(children: [
                      Icon(Icons.info, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(AppLocalizations.of(context).showingDeletedPaymentTypes,
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 12))),
                    ]),
                  ),
                Expanded(
                  child: paymentTypes.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                          onRefresh: () async {
                            context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted));
                          },
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: paymentTypes.length,
                                  itemBuilder: (context, index) {
                                    final paymentType = paymentTypes[index];
                                    return ViewCard(
                                      title: paymentType.name,
                                      subtitle: paymentType.createdDate ?? '',
                                      icon: Icons.payment_outlined,
                                      dateText: paymentType.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => PaymentTypeDetailScreen(paymentTypeId: paymentType.id),
                                        ));
                                        context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted));
                                      },
                                    );
                                  },
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.5, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: paymentTypes.length,
                                  itemBuilder: (context, index) {
                                    final paymentType = paymentTypes[index];
                                    return ViewCard(
                                      title: paymentType.name,
                                      subtitle: paymentType.createdDate ?? '',
                                      icon: Icons.payment_outlined,
                                      dateText: paymentType.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => PaymentTypeDetailScreen(paymentTypeId: paymentType.id),
                                        ));
                                        context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted));
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (state is PaymentTypeError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context).errorLoadingPaymentTypes,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<PaymentTypeBloc>().add(LoadPaymentTypes(showDeleted: _showDeleted)),
                child: Text(AppLocalizations.of(context).retry)),
            ]));
          }
          return Center(child: Text(AppLocalizations.of(context).noPaymentTypesAvailable));
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val.trim()),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).searchByPaymentTypeName,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
              : null,
          filled: true, fillColor: color.divider,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color.inputBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color.inputBorder)),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool showDeleted) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(showDeleted ? Icons.delete_outline : Icons.payment_outlined, size: 64,
          color: showDeleted ? Colors.red : Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(showDeleted ? "No Deleted Payment Types Found" : "No Payment Types Found",
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(showDeleted ? "There are no deleted payment types to show" : "Create your first payment type to get started",
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}