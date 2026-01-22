import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants.dart';
import '../../../models/order_model.dart';
import '../../../models/order_round_model.dart';
import '../../../models/order_item_model.dart';
import '../../../services/supabase_service.dart';

class OrderDetailDialog extends StatefulWidget {
  final OrderModel order;

  const OrderDetailDialog({super.key, required this.order});

  @override
  State<OrderDetailDialog> createState() => _OrderDetailDialogState();
}

class _OrderDetailDialogState extends State<OrderDetailDialog> {
  final SupabaseService _supabaseService = SupabaseService();
  final Map<int, TextEditingController> _soldQtyControllers = {};
  final Map<int, int> _soldQtyValues = {};
  final Map<int, String?> _errors = {};
  final Map<int, int> _lastSyncedSoldQty = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initSoldQty();
  }

  void _initSoldQty() {
    for (final round in widget.order.rounds) {
      for (final item in round.items) {
        final key = item.id;
        final qty = item.soldQty ?? item.quantity;
        _soldQtyValues[key] = qty;
        _soldQtyControllers[key] = TextEditingController(text: qty.toString());
        _errors[key] = null;
        _lastSyncedSoldQty[key] = qty;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _soldQtyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _hasUnsavedChanges {
    for (final entry in _soldQtyValues.entries) {
      if (_lastSyncedSoldQty[entry.key] != entry.value) {
        return true;
      }
    }
    return false;
  }

  void _onSoldQtyChanged(OrderItemModel item, String value) {
    final key = item.id;
    final parsed = int.tryParse(value);

    String? error;
    if (parsed == null || parsed < 0 || parsed > item.quantity) {
      error = 'Invalid quantity';
    }

    setState(() {
      _errors[key] = error;
      if (error == null) {
        _soldQtyValues[key] = parsed!;
      }
    });
  }

  Future<void> _saveChanges() async {
    if (_isSaving || !_hasUnsavedChanges) return;

    setState(() {
      _isSaving = true;
    });

    try {
      for (final entry in _soldQtyValues.entries) {
        final key = entry.key;
        final value = entry.value;
        if (_lastSyncedSoldQty[key] != value && _errors[key] == null) {
          await _supabaseService.updateOrderItemSoldQty(key, value);
          _lastSyncedSoldQty[key] = value;
        }
      }
    } catch (_) {
      // Handle error silently
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  int _getSoldQty(OrderItemModel item) {
    return _soldQtyValues[item.id] ?? item.quantity;
  }

  double _getItemTotal(OrderItemModel item) {
    return _getSoldQty(item).toDouble() * item.price;
  }

  double _getRoundTotal(OrderRoundModel round) {
    return round.items.fold<double>(
      0,
      (double sum, OrderItemModel item) => sum + _getItemTotal(item),
    );
  }

  double _getGrandTotal() {
    return widget.order.rounds.fold<double>(
      0,
      (double sum, OrderRoundModel round) => sum + _getRoundTotal(round),
    );
  }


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
    final order = widget.order;
    final typeColor = _getOrderTypeColor(order.orderType);
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('hh:mm a');
    final grandTotal = _getGrandTotal();

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.darkBlue, AppColors.accent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order.id}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Order Info Row
                    Row(
                      children: [
                        // Shop Name
                        const Icon(Icons.store, color: Colors.white70, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            order.shopName ?? order.shop?.name ?? 'Unknown Shop',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Order Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: typeColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getOrderTypeIcon(order.orderType),
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                order.orderType.displayName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Date
                        const Icon(Icons.calendar_today, color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          dateFormat.format(order.orderDate),
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                        const SizedBox(width: 12),
                        // Time
                        const Icon(Icons.access_time, color: Colors.white70, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          order.createdAt != null
                              ? timeFormat.format(order.createdAt!)
                              : '--:--',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                        const Spacer(),
                        // Save Button
                        if (_hasUnsavedChanges)
                          SizedBox(
                            height: 28,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _saveChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.darkBlue,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.darkBlue,
                                      ),
                                    )
                                  : const Text(
                                      'Save',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Order Details
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rounds
                      ...order.rounds.map((round) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.darkBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${AppStrings.round} ${round.roundNumber}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBlue,
                                    ),
                                  ),
                                  Text(
                                    '${round.items.length} items',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Items Table Header
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.lightGrey,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      'Item',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'Qty',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'Sold Qty',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Price',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      'Total',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Items
                            ...round.items.map((item) {
                              final soldQty = _getSoldQty(item);
                              final itemTotal = _getItemTotal(item);
                              final errorText = _errors[item.id];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(item.name),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                        item.quantity.toString(),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 44,
                                                child: TextField(
                                                  controller:
                                                      _soldQtyControllers[
                                                          item.id],
                                                  keyboardType:
                                                      TextInputType.number,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                  decoration: InputDecoration(
                                                    isDense: true,
                                                    contentPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 6,
                                                            vertical: 6),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(6),
                                                    ),
                                                  ),
                                                  onChanged: (value) =>
                                                      _onSoldQtyChanged(
                                                          item, value),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (errorText != null)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 4),
                                              child: Text(
                                                errorText,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.error,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${AppStrings.rs}${item.price.toStringAsFixed(2)}',
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${AppStrings.rs}${itemTotal.toStringAsFixed(2)}',
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            // Round Subtotal
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.darkBlue.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${AppStrings.roundTotal}:',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${AppStrings.rs}${_getRoundTotal(round).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      }),

                      // Grand Total
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.darkBlue, AppColors.accent],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '${AppStrings.grandTotal}:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${AppStrings.rs}${grandTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
