import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants.dart';
import '../../../models/order_model.dart';
import 'order_detail_full_screen.dart';

class OrderDateSection extends StatefulWidget {
  final DateTime date;
  final double total;
  final int totalOrderCount;
  final Map<String, List<OrderModel>> shopOrders;

  const OrderDateSection({
    required this.date,
    required this.total,
    required this.totalOrderCount,
    required this.shopOrders,
  });

  @override
  State<OrderDateSection> createState() => _OrderDateSectionState();
}

class _OrderDateSectionState extends State<OrderDateSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEEE, dd MMM yyyy');
    final sortedShops = widget.shopOrders.keys.toList()..sort();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Date Header - POS friendly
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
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
                          '${widget.totalOrderCount} orders • ${sortedShops.length} store${sortedShops.length > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
          // Expandable Shop Sections
          if (_isExpanded)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedShops.length,
              itemBuilder: (context, index) {
                final shopName = sortedShops[index];
                final shopOrdersList = widget.shopOrders[shopName]!;
                final shopTotal = shopOrdersList.fold<double>(
                    0.0, (sum, order) => sum + order.totalAmount);

                return OrderShopSection(
                  shopName: shopName,
                  orders: shopOrdersList,
                  shopTotal: shopTotal,
                  isLast: index == sortedShops.length - 1,
                );
              },
            ),
        ],
      ),
    );
  }
}

class OrderShopSection extends StatefulWidget {
  final String shopName;
  final List<OrderModel> orders;
  final double shopTotal;
  final bool isLast;

  const OrderShopSection({
    required this.shopName,
    required this.orders,
    required this.shopTotal,
    required this.isLast,
  });

  @override
  State<OrderShopSection> createState() => _OrderShopSectionState();
}

class _OrderShopSectionState extends State<OrderShopSection> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.orders.isNotEmpty) ...[
          // Divider
          Container(
            height: 1,
            color: AppColors.border,
          ),
          // Shop Header - collapsible
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              color: AppColors.cardBackground,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.store, color: AppColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.shopName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${AppStrings.rs}${widget.shopTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Order List for this Shop
          if (_isExpanded)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.orders.length,
              itemBuilder: (context, index) {
                final order = widget.orders[index];
                final isLastOrder = index == widget.orders.length - 1;

                return OrderSummaryItem(
                  order: order,
                  isLast: isLastOrder && widget.isLast,
                );
              },
            ),
        ]
      ],
    );
  }
}

class OrderSummaryItem extends StatelessWidget {
  final OrderModel order;
  final bool isLast;

  const OrderSummaryItem({
    required this.order,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('hh:mm a');
    final time =
        order.createdAt != null ? timeFormat.format(order.createdAt!) : '--:--';

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OrderDetailFullScreen(order: order),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.border,
              width: isLast ? 0 : 1,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Order ID Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '#${order.id}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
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
                      // Time
                      Icon(Icons.access_time, size: 13, color: AppColors.grey),
                      const SizedBox(width: 3),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.rounds.length} round${order.rounds.length > 1 ? 's' : ''} • ${_getTotalItems()} item${_getTotalItems() > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Total Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${AppStrings.rs}${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _getTotalItems() {
    return order.rounds.fold<int>(0, (sum, round) => sum + round.items.length);
  }
}
