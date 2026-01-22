import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../utils/constants.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../providers/shop_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/shop_model.dart';
import '../../models/shop_food_beverage_model.dart';
import '../../models/order_item.dart';
import '../../models/order_round.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  ShopModel? _selectedShop;
  int _currentRoundIndex = 0;
  final List<_RoundData> _rounds = [_RoundData(roundNumber: 1)];

  @override
  void initState() {
    super.initState();
    // Fetch shops from Supabase when screen loads
    Future.microtask(() {
      Provider.of<ShopProvider>(context, listen: false).fetchShops();
    });
  }

  void _addRound() {
    setState(() {
      _rounds.add(_RoundData(roundNumber: _rounds.length + 1));
      _currentRoundIndex = _rounds.length - 1;
    });
  }

  void _deleteRound(int index) {
    if (_rounds.length > 1) {
      setState(() {
        _rounds.removeAt(index);
        for (int i = 0; i < _rounds.length; i++) {
          _rounds[i].roundNumber = i + 1;
        }
        if (_currentRoundIndex >= _rounds.length) {
          _currentRoundIndex = _rounds.length - 1;
        }
      });
    }
  }

  double _calculateRoundTotal(int roundIndex) {
    return _rounds[roundIndex].items.fold(0.0, (sum, item) => sum + item.total);
  }

  double _calculateGrandTotal() {
    return _rounds.fold(0.0, (sum, round) {
      return sum + round.items.fold(0.0, (s, item) => s + item.total);
    });
  }

  void _showToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? AppColors.error : AppColors.darkBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _saveOrder() async {
    if (_selectedShop == null) {
      _showToast('Please select a shop', isError: true);
      return;
    }

    final hasItems = _rounds.any((round) => round.items.isNotEmpty);
    if (!hasItems) {
      _showToast('Please add at least one item', isError: true);
      return;
    }

    final orderRounds = _rounds.map((round) {
      return OrderRound(
        roundNumber: round.roundNumber,
        items: round.items,
        roundTotal: round.items.fold(0.0, (sum, item) => sum + item.total),
      );
    }).toList();

    try {
      await Provider.of<OrderProvider>(context, listen: false).addOrder(
        _selectedShop!.id,
        _selectedShop!.name,
        orderRounds,
      );

      _showToast('Order saved successfully!');

      setState(() {
        _selectedShop = null;
        _currentRoundIndex = 0;
        _rounds.clear();
        _rounds.add(_RoundData(roundNumber: 1));
      });
    } catch (e) {
      _showToast('Failed to save order: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: AppStrings.createOrder,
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

          if (shopProvider.shops.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.store_outlined,
                      size: 64,
                      color: AppColors.grey.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      AppStrings.noShops,
                      style: TextStyle(fontSize: 16, color: AppColors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shop Selection Card
                      _buildShopSelectionCard(shopProvider),
                      const SizedBox(height: 20),

                      // Round Tabs
                      _buildRoundTabs(),
                      const SizedBox(height: 20),

                      // Order Items Section
                      _RoundItemsWidget(
                        round: _rounds[_currentRoundIndex],
                        shop: _selectedShop,
                        onItemsChanged: () => setState(() {}),
                        showToast: _showToast,
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Summary & Save Section
              _buildBottomSection(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShopSelectionCard(ShopProvider shopProvider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.store,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Select Shop',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _selectedShop != null
                      ? AppColors.accent.withValues(alpha: 0.3)
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ShopModel>(
                  value: _selectedShop,
                  hint: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Tap to select a shop',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  isExpanded: true,
                  icon: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.darkBlue,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  items: shopProvider.shops.map((shop) {
                    return DropdownMenuItem(
                      value: shop,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.storefront,
                              size: 18,
                              color: AppColors.darkBlue,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              shop.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (shop) {
                    setState(() {
                      _selectedShop = shop;
                      // Clear items when shop changes
                      for (var round in _rounds) {
                        round.items.clear();
                      }
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoundTabs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.darkBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.layers_outlined,
                color: AppColors.darkBlue,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Order Rounds',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _rounds.length + 1,
            itemBuilder: (context, index) {
              if (index == _rounds.length) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _addRound,
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 18),
                            SizedBox(width: 4),
                            Text(
                              'Add',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              final isActive = index == _currentRoundIndex;
              final roundTotal = _calculateRoundTotal(index);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _currentRoundIndex = index;
                          });
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.accent
                                : AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(22),
                            border: isActive
                                ? Border.all(
                                    color: AppColors.accent.withOpacity(0.15),
                                  )
                                : Border.all(color: AppColors.border),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: AppColors.accent.withOpacity(0.18),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'R${_rounds[index].roundNumber}',
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white
                                      : AppColors.darkBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              if (roundTotal > 0)
                                Text(
                                  '${AppStrings.rs}${roundTotal.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: isActive
                                        ? Colors.white70
                                        : AppColors.grey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_rounds.length > 1)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: GestureDetector(
                          onTap: () => _deleteRound(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Round Total
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Round ${_currentRoundIndex + 1} Total',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey,
                      ),
                    ),
                    Text(
                      '${AppStrings.rs} ${_calculateRoundTotal(_currentRoundIndex).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Grand Total
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          color: Colors.white70,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Grand Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${AppStrings.rs} ${_calculateGrandTotal().toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: AppColors.accent.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_alt, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'Save Order',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundData {
  int roundNumber;
  final List<OrderItem> items = [];

  _RoundData({required this.roundNumber});
}

class _RoundItemsWidget extends StatefulWidget {
  final _RoundData round;
  final ShopModel? shop;
  final VoidCallback onItemsChanged;
  final void Function(String message, {bool isError}) showToast;

  const _RoundItemsWidget({
    required this.round,
    required this.shop,
    required this.onItemsChanged,
    required this.showToast,
  });

  @override
  State<_RoundItemsWidget> createState() => _RoundItemsWidgetState();
}

class _RoundItemsWidgetState extends State<_RoundItemsWidget> {
  ShopFoodBeverageModel? _selectedItem;
  final TextEditingController _qtyController = TextEditingController();
  final FocusNode _qtyFocusNode = FocusNode();

  @override
  void dispose() {
    _qtyController.dispose();
    _qtyFocusNode.dispose();
    super.dispose();
  }

  void _addItem() {
    // Validation
    if (_selectedItem == null) {
      widget.showToast('Please select an item', isError: true);
      return;
    }

    final qtyText = _qtyController.text.trim();
    if (qtyText.isEmpty) {
      widget.showToast('Please enter quantity', isError: true);
      _qtyFocusNode.requestFocus();
      return;
    }

    final quantity = int.tryParse(qtyText) ?? 0;
    if (quantity <= 0) {
      widget.showToast('Quantity must be greater than zero', isError: true);
      _qtyController.clear();
      _qtyFocusNode.requestFocus();
      return;
    }

    final itemName = _selectedItem!.foodBeverage?.name ?? 'Unknown';

    // Add item
    final newItem = OrderItem(
      foodBeverageId: _selectedItem!.foodBeverageId,
      name: itemName,
      quantity: quantity,
      price: _selectedItem!.price,
      total: _selectedItem!.price * quantity,
    );

    setState(() {
      widget.round.items.add(newItem);
      _selectedItem = null;
      _qtyController.clear();
    });

    widget.onItemsChanged();
    widget.showToast('$itemName x$quantity added');
  }

  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) return;
    final item = widget.round.items[index];
    setState(() {
      widget.round.items[index] = item.copyWith(
        quantity: quantity,
        total: item.price * quantity,
      );
    });
    widget.onItemsChanged();
  }

  void _deleteItem(int index) {
    final itemName = widget.round.items[index].name;
    setState(() {
      widget.round.items.removeAt(index);
    });
    widget.onItemsChanged();
    widget.showToast('$itemName removed');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Add Items',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Item Selection Row
            if (widget.shop != null && widget.shop!.foodBeverages.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Item Dropdown
                  Expanded(
                    flex: 5,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedItem != null
                              ? AppColors.darkBlue.withValues(alpha: 0.3)
                              : AppColors.lightGrey,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ShopFoodBeverageModel>(
                          value: _selectedItem,
                          hint: const Padding(
                            padding: EdgeInsets.only(left: 12),
                            child: Text(
                              'Select Item',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.grey),
                            ),
                          ),
                          isExpanded: true,
                          icon: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.darkBlue,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          items: widget.shop!.foodBeverages.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Text(
                                  '${item.foodBeverage?.name ?? 'Unknown'} - ${AppStrings.rs}${item.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.darkBlue,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (item) {
                            setState(() {
                              _selectedItem = item;
                            });
                            if (_qtyController.text.isEmpty) {
                              _qtyController.text = '1';
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Quantity Input
                  SizedBox(
                    width: 70,
                    height: 52,
                    child: TextField(
                      controller: _qtyController,
                      focusNode: _qtyFocusNode,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Qty',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                          fontWeight: FontWeight.normal,
                        ),
                        filled: true,
                        fillColor: AppColors.lightGrey.withValues(alpha: 0.3),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.lightGrey),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.lightGrey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.darkBlue.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _addItem(),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Add Button
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _addItem,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: AppColors.accent.withOpacity(0.25),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.add, size: 26),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ] else if (widget.shop == null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    'Select a shop to add items',
                    style: TextStyle(
                      color: AppColors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Divider
            if (widget.round.items.isNotEmpty)
              const Divider(color: AppColors.lightGrey, height: 1),

            // Items List Header
            if (widget.round.items.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        'Item',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 50,
                      child: Text(
                        'Qty',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Total',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                    SizedBox(width: 40),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Items List
            if (widget.round.items.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 40,
                        color: AppColors.grey.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'No items added yet',
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.round.items.length,
                separatorBuilder: (_, __) => const Divider(
                  color: AppColors.lightGrey,
                  height: 1,
                ),
                itemBuilder: (context, index) {
                  final item = widget.round.items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        // Item Name
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppColors.darkBlue,
                                ),
                              ),
                              Text(
                                '${AppStrings.rs}${item.price.toStringAsFixed(2)} each',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Quantity Controls
                        Container(
                          width: 50,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.lightGrey.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextField(
                            controller:
                                TextEditingController(text: '${item.quantity}'),
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.darkBlue,
                            ),
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            onSubmitted: (value) {
                              final qty = int.tryParse(value) ?? 1;
                              _updateQuantity(index, qty > 0 ? qty : 1);
                            },
                          ),
                        ),

                        // Total
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${AppStrings.rs}${item.total.toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.darkBlue,
                            ),
                          ),
                        ),

                        // Delete Button
                        SizedBox(
                          width: 40,
                          child: IconButton(
                            onPressed: () => _deleteItem(index),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                              size: 22,
                            ),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
