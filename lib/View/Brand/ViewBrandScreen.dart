import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Brand/BrandBloc.dart';
import '../../Bloc/Brand/BrandState.dart';
import '../../Bloc/Brand/BrandEvent.dart';
import '../../Model/Brand/BrandModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'BrandDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Brand/AddBrandScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewBrandScreen extends StatefulWidget {
  const ViewBrandScreen({super.key});

  @override
  State<ViewBrandScreen> createState() => _ViewBrandScreenState();
}

class _ViewBrandScreenState extends State<ViewBrandScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<BrandBloc>().add(LoadBrand());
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
        label: AppLocalizations.of(context).addBrand,
        permission: 'CREATE_BRAND',
        screen: () => const AddBrandScreen(),
        onReturn: () => context.read<BrandBloc>().add(LoadBrand()),
      ),
      title: AppLocalizations.of(context).brands,
      body: BlocBuilder<BrandBloc, BrandState>(
        builder: (context, state) {
          if (state is BrandLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is BrandLoaded) {
            final List<BrandModel> allBrands = state.brands;
            final brands = _searchQuery.isEmpty
                ? allBrands
                : allBrands.where((b) =>
                    b.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    b.code.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: brands.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async {
                            context.read<BrandBloc>().add(LoadBrand());
                          },
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: brands.length,
                                  itemBuilder: (context, index) {
                                    final brand = brands[index];
                                    return _buildBrandCard(brand);
                                  },
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.5,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemCount: brands.length,
                                  itemBuilder: (context, index) {
                                    final brand = brands[index];
                                    return _buildBrandCard(brand);
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (state is BrandError) {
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
                  Text(AppLocalizations.of(context).errorLoadingBrands,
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
                      context.read<BrandBloc>().add(LoadBrand());
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noBrandsAvailable),
          );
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
          hintText: AppLocalizations.of(context).searchByBrandNameOrCode,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: color.divider,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color.inputBorder),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandCard(BrandModel brand) {
    return ViewCard(
      title: brand.name,
      subtitle: "${AppLocalizations.of(context).lblCode}: ${brand.code}",
      icon: Icons.branding_watermark_outlined,
      dateText: "${brand.created_date}",
      onTap: () async {
        await Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => BrandDetailScreen(brandId: brand.id),
          ),
        );
        context.read<BrandBloc>().add(LoadBrand());
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.branding_watermark_outlined,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noBrandsFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).createYourFirstBrandToGetStarted,
            style: TextStyle(
              color: color.textMuted,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}