import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Coupon/CouponBloc.dart';
import '../../Bloc/Coupon/CouponState.dart';
import '../../Bloc/Coupon/CouponEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/Coupon/CouponModel.dart';
import 'AddCouponScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewCouponScreen extends StatefulWidget {
  const ViewCouponScreen({super.key});

  @override
  State<ViewCouponScreen> createState() => _ViewCouponScreenState();
}

class _ViewCouponScreenState extends State<ViewCouponScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<CouponBloc>().add(LoadCoupons());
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
        label: AppLocalizations.of(context).addCoupon,
        premium: true,
        screen: () => const AddCouponScreen(),
        onReturn: () => context.read<CouponBloc>().add(LoadCoupons()),
      ),
      title: AppLocalizations.of(context).coupons,
      body: BlocBuilder<CouponBloc, CouponState>(
        builder: (context, state) {
          if (state is CouponLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is CouponLoaded) {
            final List<CouponModel> allCoupons = state.coupons;
            final coupons = _searchQuery.isEmpty
                ? allCoupons
                : allCoupons.where((c) => c.code.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: coupons.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async => context.read<CouponBloc>().add(LoadCoupons()),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: coupons.length,
                                  itemBuilder: (context, index) => _buildCard(coupons[index]),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.4, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: coupons.length,
                                  itemBuilder: (context, index) => _buildCard(coupons[index]),
                                ),
                        ),
                ),
              ],
            );
          } else if (state is CouponError) {
            return _buildErrorState(state.message);
          }
          return Center(child: Text(AppLocalizations.of(context).noCouponsAvailable));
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
          hintText: AppLocalizations.of(context).searchByCouponCode,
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

  Widget _buildCard(CouponModel coupon) {
    final String value = coupon.discountType == 'PERCENTAGE'
        ? "${coupon.discountValue.toStringAsFixed(0)}% off"
        : "${coupon.discountValue.toStringAsFixed(2)} off";
    final String usage = coupon.maxUses != null
        ? "Used: ${coupon.currentUses}/${coupon.maxUses}"
        : "Used: ${coupon.currentUses}";
    return ViewCard(
      title: coupon.code,
      subtitle: "$value\n$usage${(coupon.expiryDate ?? '').isNotEmpty ? '\nExpires: ${coupon.expiryDate}' : ''}",
      icon: Icons.local_offer_outlined,
      dateText: coupon.created_date ?? '',
      onTap: () {},
    );
  }

  Widget _buildErrorState(String message) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).errorLoadingCoupons,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
      const SizedBox(height: 24),
      ElevatedButton(onPressed: () => context.read<CouponBloc>().add(LoadCoupons()), child: Text(AppLocalizations.of(context).retry)),
    ]));
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.local_offer_outlined, size: 64, color: Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(AppLocalizations.of(context).noCouponsFound,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context).createYourFirstCouponToGetStarted,
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: () async {
          await Navigator.push(context, AppPageRoute(builder: (_) => const AddCouponScreen()));
          if (mounted) context.read<CouponBloc>().add(LoadCoupons());
        },
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context).addCoupon)),
    ]));
  }
}
