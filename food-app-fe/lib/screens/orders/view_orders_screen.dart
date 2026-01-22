import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import 'widgets/order_detail_dialog.dart';

class ViewOrdersScreen extends StatefulWidget {
  const ViewOrdersScreen({super.key});

  @override
  State<ViewOrdersScreen> createState() => _ViewOrdersScreenState();
}

class _ViewOrdersScreenState extends State<ViewOrdersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.viewOrders,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          if (orderProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (orderProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    orderProvider.error!,
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => orderProvider.loadOrders(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (orderProvider.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: AppColors.grey.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    AppStrings.noOrders,
                    style: TextStyle(fontSize: 16, color: AppColors.grey),
                  ),
                ],
              ),
            );
          }

          final ordersGrouped = orderProvider.ordersGroupedByDateAndShop;
          final sortedDates = ordersGrouped.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return RefreshIndicator(
            onRefresh: () => orderProvider.loadOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedDates.length,
              itemBuilder: (context, index) {
                final dateKey = sortedDates[index];
                final shopOrders = ordersGrouped[dateKey]!;
                final date = DateTime.parse(dateKey);

                // Calculate date total
                double dateTotal = 0;
                for (var orders in shopOrders.values) {
                  dateTotal += orders.fold(0.0, (sum, o) => sum + o.totalAmount);
                }

                return _DateSection(
                  date: date,
                  total: dateTotal,
                  shopOrders: shopOrders,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _DateSection extends StatefulWidget {
  final DateTime date;
  final double total;
  final Map<String, List<OrderModel>> shopOrders;

  const _DateSection({
    required this.date,
    required this.total,
    required this.shopOrders,
  });

  @override
  State<_DateSection> createState() => _DateSectionState();
}

class _DateSectionState extends State<_DateSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, dd MMM yyyy');
    final sortedShops = widget.shopOrders.keys.toList()..sort();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Date Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.darkBlue, AppColors.accent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateFormat.format(widget.date),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.shopOrders.values.fold<int>(0, (sum, list) => sum + list.length)} orders',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${AppStrings.rs}${widget.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Shop Sections
          if (_isExpanded)
            ...sortedShops.map((shopName) {
              final orders = widget.shopOrders[shopName]!;
              final shopTotal = orders.fold(0.0, (sum, o) => sum + o.totalAmount);
              return _ShopSection(
                shopName: shopName,
                orders: orders,
                shopTotal: shopTotal,
              );
            }),
        ],
      ),
    );
  }
}

class _ShopSection extends StatefulWidget {
  final String shopName;
  final List<OrderModel> orders;
  final double shopTotal;

  const _ShopSection({
    required this.shopName,
    required this.orders,
    required this.shopTotal,
  });

  @override
  State<_ShopSection> createState() => _ShopSectionState();
}

class _ShopSectionState extends State<_ShopSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Shop Header
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            color: AppColors.accent.withValues(alpha: 0.1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                  color: AppColors.darkBlue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Icon(Icons.store, color: AppColors.darkBlue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.shopName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
                Text(
                  '${widget.orders.length} orders',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${AppStrings.rs}${widget.shopTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Orders List
        if (_isExpanded)
          ...widget.orders.map((order) => _OrderTile(order: order)),

        const Divider(height: 1),
      ],
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;

  const _OrderTile({required this.order});

  Color _getOrderTypeColor(OrderType type) {
    switch (type) {
      case OrderType.dining:
        return Colors.green;
      case OrderType.takeAway:
        return Colors.orange;
      case OrderType.delivery:
        return Colors.blue;
    }
  }

  IconData _getOrderTypeIcon(OrderType type) {
    switch (type) {
      case OrderType.dining:
        return Icons.restaurant;
      case OrderType.takeAway:
        return Icons.shopping_bag_outlined;
      case OrderType.delivery:
        return Icons.delivery_dining;
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getOrderTypeColor(order.orderType);

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => OrderDetailDialog(order: order),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: typeColor, width: 3),
          ),
        ),
        child: Row(
          children: [
            // Order ID
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.lightGrey.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '#${order.id}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Order Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Order Type Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: typeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getOrderTypeIcon(order.orderType),
                              size: 12,
                              color: typeColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              order.orderType.displayName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: typeColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Time
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: AppColors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.orderTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.rounds.length} round(s) • ${order.rounds.fold<int>(0, (sum, r) => sum + r.items.length)} items',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Total Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${AppStrings.rs}${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
