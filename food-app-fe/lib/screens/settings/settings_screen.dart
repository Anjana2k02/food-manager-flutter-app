import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../providers/food_beverage_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/order_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _clearAllData(BuildContext context) {
    ConfirmationDialog.show(
      context: context,
      title: AppStrings.clearAllData,
      message: AppStrings.clearDataMessage,
      onConfirm: () {
        Provider.of<FoodBeverageProvider>(context, listen: false).clearAll();
        Provider.of<ShopProvider>(context, listen: false).clearAll();
        Provider.of<OrderProvider>(context, listen: false).clearAll();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data cleared successfully!'),
            backgroundColor: AppColors.darkBlue,
          ),
        );
      },
    );
  }

  Future<void> _refreshData(BuildContext context) async {
    final fbProvider =
        Provider.of<FoodBeverageProvider>(context, listen: false);

    await fbProvider.loadItems();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data refreshed from server!'),
          backgroundColor: AppColors.darkBlue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.settings,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading:
                  const Icon(Icons.info_outline, color: AppColors.darkBlue),
              title: const Text(AppStrings.aboutApp),
              subtitle: const Text('Food Manager App v1.0.0'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text(AppStrings.aboutApp),
                    content: const Text(
                      'Food Manager App\n\n'
                      'A comprehensive app for managing food orders, shops, and menu items.\n\n'
                      'Features:\n'
                      '• Create and manage shops\n'
                      '• Add food & beverage items\n'
                      '• Create orders with multiple rounds\n'
                      '• View order history\n\n'
                      'Version: 1.0.0',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.refresh, color: AppColors.darkBlue),
              title: const Text('Refresh Data'),
              subtitle: const Text('Reload data from server'),
              onTap: () => _refreshData(context),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: AppColors.error),
              title: const Text(
                AppStrings.clearAllData,
                style: TextStyle(color: AppColors.error),
              ),
              subtitle: const Text('Remove all data from the app'),
              onTap: () => _clearAllData(context),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.code, color: AppColors.darkBlue),
              title: const Text(AppStrings.version),
              subtitle: const Text('1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}
