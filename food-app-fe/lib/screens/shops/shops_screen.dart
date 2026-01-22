import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../providers/shop_provider.dart';
import 'widgets/add_edit_shop_dialog.dart';

class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});

  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch shops from Supabase when screen loads
    Future.microtask(() {
      Provider.of<ShopProvider>(context, listen: false).fetchShops();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.shops,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'shops_fab',
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => const AddEditShopDialog(),
          );
        },
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
      body: Consumer<ShopProvider>(
        builder: (context, shopProvider, _) {
          // Show loading indicator
          if (shopProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Show error message
          if (shopProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    shopProvider.error!,
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => shopProvider.fetchShops(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state
          if (shopProvider.shops.isEmpty) {
            return const Center(
              child: Text(
                AppStrings.noShops,
                style: TextStyle(fontSize: 16, color: AppColors.grey),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => shopProvider.fetchShops(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: shopProvider.shops.length,
              itemBuilder: (context, index) {
                final shop = shopProvider.shops[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                shop.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppColors.darkBlue,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: AppColors.darkBlue),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AddEditShopDialog(
                                        shop: shop,
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: AppColors.error),
                                  onPressed: () {
                                    ConfirmationDialog.show(
                                      context: context,
                                      title: AppStrings.confirmDelete,
                                      message: AppStrings.deleteShopMessage,
                                      onConfirm: () async {
                                        try {
                                          await shopProvider.deleteShop(shop.id);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content:
                                                    Text('${shop.name} deleted'),
                                                backgroundColor:
                                                    AppColors.darkBlue,
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                    'Failed to delete: $e'),
                                                backgroundColor: AppColors.error,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${shop.foodBeverages.length} ${AppStrings.itemsAssigned}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.grey,
                          ),
                        ),
                        if (shop.foodBeverages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: shop.foodBeverages.map((item) {
                              return Chip(
                                label: Text(
                                  '${item.foodBeverage?.name ?? 'Unknown'} - ${AppStrings.rs}${item.price.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                backgroundColor:
                                    AppColors.darkBlue.withOpacity(0.1),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
