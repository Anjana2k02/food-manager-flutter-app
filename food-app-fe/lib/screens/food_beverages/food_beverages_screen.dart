import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../providers/food_beverage_provider.dart';
import 'widgets/add_food_beverage_dialog.dart';

class FoodBeveragesScreen extends StatefulWidget {
  const FoodBeveragesScreen({super.key});

  @override
  State<FoodBeveragesScreen> createState() => _FoodBeveragesScreenState();
}

class _FoodBeveragesScreenState extends State<FoodBeveragesScreen> {
  @override
  void initState() {
    super.initState();
    // Load items from Supabase when screen initializes
    _loadItems();
  }

  void _loadItems() {
    Provider.of<FoodBeverageProvider>(context, listen: false).loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.foodBeverages,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'food_beverages_fab',
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => const AddFoodBeverageDialog(),
          );
        },
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
      body: Consumer<FoodBeverageProvider>(
        builder: (context, fbProvider, _) {
          // Show loading indicator
          if (fbProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.darkBlue,
              ),
            );
          }

          // Show error message
          if (fbProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Error loading items',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => fbProvider.loadItems(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkBlue,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state
          if (fbProvider.items.isEmpty) {
            return const Center(
              child: Text(
                AppStrings.noItems,
                style: TextStyle(fontSize: 16, color: AppColors.grey),
              ),
            );
          }

          // Show list of items
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: fbProvider.items.length,
            itemBuilder: (context, index) {
              final item = fbProvider.items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkBlue,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.error),
                    onPressed: () {
                      ConfirmationDialog.show(
                        context: context,
                        title: AppStrings.confirmDelete,
                        message: AppStrings.deleteFBMessage,
                        onConfirm: () async {
                          final success = await fbProvider.deleteItem(item.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? '${item.name} deleted'
                                      : 'Failed to delete ${item.name}',
                                ),
                                backgroundColor: success
                                    ? AppColors.darkBlue
                                    : AppColors.error,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
