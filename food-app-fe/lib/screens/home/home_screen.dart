import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/gradient_card.dart';
import '../../providers/order_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load orders when home screen initializes
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.home,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            GradientCard(
              title: AppStrings.createOrder,
              icon: Icons.add_shopping_cart,
              onTap: () {
                Navigator.pushNamed(context, '/create-order');
              },
            ),
            GradientCard(
              title: AppStrings.manageShops,
              icon: Icons.store,
              onTap: () {
                Navigator.pushNamed(context, '/shops');
              },
            ),
            GradientCard(
              title: AppStrings.foodBeverages,
              icon: Icons.restaurant_menu,
              onTap: () {
                Navigator.pushNamed(context, '/food-beverages');
              },
            ),
            GradientCard(
              title: AppStrings.viewOrders,
              icon: Icons.history,
              onTap: () {
                Navigator.pushNamed(context, '/view-orders');
              },
            ),
            GradientCard(
              title: 'Order History',
              icon: Icons.receipt_long,
              onTap: () {
                Navigator.pushNamed(context, '/order-history');
              },
            ),
            Consumer<OrderProvider>(
              builder: (context, orderProvider, _) {
                final todaysTotal = orderProvider.getTodaysTotal();
                final todaysOrderCount = orderProvider.getTodaysOrderCount();
                final hasOrders = todaysOrderCount > 0;

                return GradientCard(
                  title: AppStrings.todaySummary,
                  icon: Icons.today,
                  subtitle: hasOrders
                      ? '${AppStrings.rs} ${todaysTotal.toStringAsFixed(2)}\n$todaysOrderCount order${todaysOrderCount > 1 ? 's' : ''}'
                      : 'No orders for today',
                  onTap: () {
                    Navigator.pushNamed(context, '/view-orders');
                  },
                );
              },
            ),
            GradientCard(
              title: AppStrings.settings,
              icon: Icons.settings,
              onTap: () {
                Navigator.pushNamed(context, '/settings');
              },
            ),
          ],
        ),
      ),
    );
  }
}
