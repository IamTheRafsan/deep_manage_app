import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:io';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Service/AppSetup.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Buttons/RedButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Utility/ConfirmDialog.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Component/Cards/InfoCard.dart';
import '../../Model/Product/LocationStockModel.dart';
import '../../Repository/ProductRepository.dart';
import '../../Styles/Color.dart';
import 'UpdateProductScreen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(LoadProductById(widget.productId));
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final XFile? picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    setState(() => _uploadingImage = true);
    context
        .read<ProductBloc>()
        .add(UploadProductImage(widget.productId, File(picked.path)));
  }

  Widget _buildImageSection(ProductModel product) {
    final String? imageUrl = product.imageUrl;
    final bool hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final String fullUrl = hasImage
        ? (imageUrl.startsWith('http')
            ? imageUrl
            : '${AppSetup.baseUrl}$imageUrl')
        : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.borderColor),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: hasImage
                ? Image.network(
                    fullUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imagePlaceholder(),
                  )
                : _imagePlaceholder(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _uploadingImage ? null : _pickAndUploadImage,
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: Text(_uploadingImage
                  ? "Uploading..."
                  : (hasImage ? "Change Image" : "Upload Image")),
              style: OutlinedButton.styleFrom(
                foregroundColor: color.primaryColor,
                side: BorderSide(color: color.primaryColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: color.inputBackgroundColor,
      child: Icon(Icons.image_outlined, size: 56, color: color.textHint),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).productDetails,
      onBackPressed: () {
        final bloc = context.read<ProductBloc>();
        Navigator.of(context).pop();
        bloc.add(LoadProduct());
      },
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).productDeletedSuccessfully);
            context.read<ProductBloc>().add(LoadProduct());
            Navigator.pop(context);
          }

          if (state is ProductUpdated) {
            if (_uploadingImage) {
              setState(() => _uploadingImage = false);
              SuccessSnackBar.show(context, message: AppLocalizations.of(context).imageUploadedSuccessfully);
            } else {
              SuccessSnackBar.show(context, message: AppLocalizations.of(context).productUpdatedSuccessfully);
            }
            context.read<ProductBloc>().add(LoadProductById(widget.productId));
          }

          if (state is ProductError) {
            if (_uploadingImage) setState(() => _uploadingImage = false);
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProductLoadedSingle) {
            final product = state.product;
            final l10n = AppLocalizations.of(context);

            // Determine status color
            Color statusColor;
            switch (product.status) {
              case 'AVAILABLE':
                statusColor = Colors.green;
                break;
              case 'OUT_OF_STOCK':
                statusColor = Colors.orange;
                break;
              case 'LOW_STOCK':
                statusColor = Colors.red;
                break;
              default:
                statusColor = color.textMuted;
            }

            return Column(
              children: [
                Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildImageSection(product),
                          const SizedBox(height: 16),
                          // Product Header Card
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
                                            product.name,
                                            style: AppText.HeadingText(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            crossAxisAlignment: WrapCrossAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: statusColor.withValues(alpha: 0.1),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  product.status,
                                                  style: AppText.BodyText().copyWith(
                                                    color: statusColor,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 10, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade100,
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  "${AppLocalizations.of(context).lblCode}: ${product.code}",
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: AppText.BodyText().copyWith(
                                                    color: Colors.blue.shade800,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${AppLocalizations.of(context).price}: ৳${product.price}",
                                            style: AppText.SubHeadingText().copyWith(
                                              color: Colors.green,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "${AppLocalizations.of(context).lblStock}: ${product.stock} units",
                                            style: AppText.BodyText(),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (product.deleted)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          l10n.deleted,
                                          style: AppText.BodyText().copyWith(
                                            color: Colors.red,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Location Stock Breakdown Section
                          Text(
                            "Stock Breakdown by Location",
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          FutureBuilder<List<dynamic>>(
                            future: context.read<ProductRepository>().getProductStockBreakdown(product.id),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator()));
                              }
                              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                                return InfoCard(
                                  icon: Icons.inventory_2_outlined,
                                  title: AppLocalizations.of(context).warehouseStock,
                                  value: "${product.stock} units (Default/Global)",
                                );
                              }
                              final list = snapshot.data!
                                  .map((item) => LocationStockModel.fromJson(Map<String, dynamic>.from(item)))
                                  .toList();
                              
                              if (list.isEmpty) {
                                return InfoCard(
                                  icon: Icons.inventory_2_outlined,
                                  title: AppLocalizations.of(context).warehouseStock,
                                  value: "${product.stock} units (Default/Global)",
                                );
                              }

                              return Column(
                                children: list.map((loc) {
                                  final isWarehouse = loc.locationType == 'WAREHOUSE';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: InfoCard(
                                      icon: isWarehouse ? Icons.warehouse_outlined : Icons.store_outlined,
                                      title: "${loc.locationName} (${isWarehouse ? 'Warehouse' : 'Outlet'})",
                                      value: "${loc.stock.toStringAsFixed(loc.stock.truncateToDouble() == loc.stock ? 0 : 2)} units",
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),

                          const SizedBox(height: 28),

                          // Product Information Section
                          Text(
                            l10n.productDetails,
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          if (product.description != null && product.description!.isNotEmpty)
                            InfoCard(
                              icon: Icons.description_outlined,
                              title: l10n.description,
                              value: product.description!,
                            ),
                          const SizedBox(height: 12),

                          if (product.brandName != null && product.brandName!.isNotEmpty)
                            InfoCard(
                              icon: Icons.branding_watermark_outlined,
                              title: l10n.brand,
                              value: product.brandName!,
                            ),
                          const SizedBox(height: 12),

                          if (product.categoryName != null && product.categoryName!.isNotEmpty)
                            InfoCard(
                              icon: Icons.category_outlined,
                              title: l10n.category,
                              value: product.categoryName!,
                            ),

                          const SizedBox(height: 28),

                          // Audit Information
                          Text(
                            l10n.auditInformation,
                            style: AppText.SubHeadingText(),
                          ),
                          const SizedBox(height: 16),

                          InfoCard(
                            icon: Icons.calendar_today_outlined,
                            title: l10n.createdDate,
                            value: "${product.created_date} at ${product.created_time}",
                          ),
                          const SizedBox(height: 12),

                          InfoCard(
                            icon: Icons.update_outlined,
                            title: l10n.lastUpdated,
                            value: "${product.updated_date} at ${product.updated_time}",
                          ),

                          if (product.created_by_id != null && product.created_by_id!.isNotEmpty)
                            Column(
                              children: [
                                const SizedBox(height: 12),
                                InfoCard(
                                  icon: Icons.person_outlined,
                                  title: l10n.createdBy,
                                  value: product.created_by_id!,
                                ),
                              ],
                            ),

                          if (product.updated_by_id != null && product.updated_by_id!.isNotEmpty)
                            Column(
                              children: [
                                const SizedBox(height: 12),
                                InfoCard(
                                  icon: Icons.update_outlined,
                                  title: l10n.lastUpdatedBy,
                                  value: product.updated_by_id!,
                                ),
                              ],
                            ),

                          const SizedBox(height: 40),



                        ],
                      ),
                    )
                ),
                CustomSafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: RedButton(
                            text: AppLocalizations.of(context)?.deleteProduct ?? 'Delete Product',
                            onPressed: () async {
                              final confirmed = await ConfirmDialog.show(context);
                              if (confirmed && context.mounted) {
                                context.read<ProductBloc>().add(DeleteProduct(product.id));
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            text: AppLocalizations.of(context)?.updateProduct ?? 'Update Product',
                            onPressed: () {
                              Navigator.push(
                                context,
                                AppPageRoute(
                                  builder: (context) => UpdateProductScreen(
                                    productId: product.id,
                                  ),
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

          if (state is ProductError) {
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
                  Text(AppLocalizations.of(context).errorLoadingProduct,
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
                      context.read<ProductBloc>().add(LoadProductById(widget.productId));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noProductInformationAvailable),
          );
        },
      ),
    );
  }
}