import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_beverage_model.dart';
import '../models/shop_model.dart';
import '../models/shop_food_beverage_model.dart';
import '../models/order_model.dart';
import '../models/order_round_model.dart';
import '../models/order_item_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // ==================== FOOD & BEVERAGES ====================

  Future<List<FoodBeverageModel>> getFoodBeverages() async {
    try {
      final response = await _client
          .from('food_beverages')
          .select()
          .order('name', ascending: true);

      return (response as List)
          .map((item) => FoodBeverageModel.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch food beverages: $e');
    }
  }

  Future<FoodBeverageModel> createFoodBeverage(String name) async {
    try {
      final response = await _client
          .from('food_beverages')
          .insert({'name': name})
          .select()
          .single();

      return FoodBeverageModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create food beverage: $e');
    }
  }

  Future<void> deleteFoodBeverage(int id) async {
    try {
      await _client.from('food_beverages').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete food beverage: $e');
    }
  }

  // ==================== SHOPS ====================

  Future<List<ShopModel>> getShops() async {
    try {
      // First, try to fetch just the shops
      final response = await _client
          .from('shops')
          .select()
          .order('name', ascending: true);

      print('Raw shops response: $response');

      // Now fetch with relations
      final fullResponse = await _client
          .from('shops')
          .select('*, shop_food_beverages(*, food_beverages(*))')
          .order('name', ascending: true);

      print('Full shops response: $fullResponse');
      return (fullResponse as List).map((item) => ShopModel.fromJson(item)).toList();
    } catch (e, stackTrace) {
      print('Error fetching shops: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to fetch shops: $e');
    }
  }

  Future<ShopModel> getShopById(int id) async {
    try {
      final response = await _client
          .from('shops')
          .select('*, shop_food_beverages(*, food_beverages(*))')
          .eq('id', id)
          .single();

      return ShopModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch shop: $e');
    }
  }

  Future<ShopModel> createShop(String name) async {
    try {
      final response =
          await _client.from('shops').insert({'name': name}).select().single();

      return ShopModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create shop: $e');
    }
  }

  Future<ShopModel> updateShop(int id, String name) async {
    try {
      final response = await _client
          .from('shops')
          .update({'name': name})
          .eq('id', id)
          .select('*, shop_food_beverages(*, food_beverages(*))')
          .single();

      return ShopModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update shop: $e');
    }
  }

  Future<void> deleteShop(int id) async {
    try {
      await _client.from('shops').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete shop: $e');
    }
  }

  // ==================== SHOP FOOD BEVERAGES ====================

  Future<List<ShopFoodBeverageModel>> getShopFoodBeverages(int shopId) async {
    try {
      final response = await _client
          .from('shop_food_beverages')
          .select('*, food_beverages(*)')
          .eq('shop_id', shopId)
          .order('food_beverages(name)', ascending: true);

      return (response as List)
          .map((item) => ShopFoodBeverageModel.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch shop food beverages: $e');
    }
  }

  Future<ShopFoodBeverageModel> addFoodBeverageToShop({
    required int shopId,
    required int foodBeverageId,
    required double price,
  }) async {
    try {
      final response = await _client
          .from('shop_food_beverages')
          .insert({
            'shop_id': shopId,
            'food_beverage_id': foodBeverageId,
            'price': price,
          })
          .select('*, food_beverages(*)')
          .single();

      return ShopFoodBeverageModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add food beverage to shop: $e');
    }
  }

  Future<ShopFoodBeverageModel> updateShopFoodBeverage({
    required int id,
    required double price,
  }) async {
    try {
      final response = await _client
          .from('shop_food_beverages')
          .update({'price': price})
          .eq('id', id)
          .select('*, food_beverages(*)')
          .single();

      return ShopFoodBeverageModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update shop food beverage: $e');
    }
  }

  Future<void> deleteShopFoodBeverage(int id) async {
    try {
      await _client.from('shop_food_beverages').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete shop food beverage: $e');
    }
  }

  // ==================== ORDERS ====================

  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await _client
          .from('orders')
          .select('''
            *,
            shops(*),
            order_rounds(
              *,
              order_items(
                *,
                food_beverages(*)
              )
            )
          ''')
          .order('order_date', ascending: false)
          .order('created_at', ascending: false);

      return (response as List).map((item) => OrderModel.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to fetch orders: $e');
    }
  }

  Future<List<OrderModel>> getOrdersByDate(DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await _client
          .from('orders')
          .select('''
            *,
            shops(*),
            order_rounds(
              *,
              order_items(
                *,
                food_beverages(*)
              )
            )
          ''')
          .eq('order_date', dateStr)
          .order('created_at', ascending: false);

      return (response as List).map((item) => OrderModel.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to fetch orders by date: $e');
    }
  }

  Future<List<OrderModel>> getOrdersByShop(int shopId) async {
    try {
      final response = await _client
          .from('orders')
          .select('''
            *,
            shops(*),
            order_rounds(
              *,
              order_items(
                *,
                food_beverages(*)
              )
            )
          ''')
          .eq('shop_id', shopId)
          .order('order_date', ascending: false);

      return (response as List).map((item) => OrderModel.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to fetch orders by shop: $e');
    }
  }

  Future<List<DateTime>> getOrderDates() async {
    try {
      final response = await _client
          .from('orders')
          .select('order_date')
          .order('order_date', ascending: false);

      final dates = (response as List)
          .map((item) => DateTime.parse(item['order_date']))
          .toSet()
          .toList();

      return dates;
    } catch (e) {
      throw Exception('Failed to fetch order dates: $e');
    }
  }

  Future<OrderModel> createOrder({
    required int shopId,
    required DateTime orderDate,
    required List<OrderRoundRequest> rounds,
    String orderType = 'dining',
  }) async {
    try {
      // 1. Create order
      final orderResponse = await _client
          .from('orders')
          .insert({
            'shop_id': shopId,
            'order_date': orderDate.toIso8601String().split('T')[0],
            'total_amount': 0,
            'order_type': orderType,
          })
          .select()
          .single();

      final orderId = orderResponse['id'] as int;
      double orderTotal = 0;

      // 2. Create rounds with items
      for (var round in rounds) {
        final roundResponse = await _client
            .from('order_rounds')
            .insert({
              'order_id': orderId,
              'round_number': round.roundNumber,
              'total_amount': 0,
            })
            .select()
            .single();

        final roundId = roundResponse['id'] as int;
        double roundTotal = 0;

        // 3. Create items
        for (var item in round.items) {
          // Get price from shop_food_beverages
          final shopItem = await _client
              .from('shop_food_beverages')
              .select('price')
              .eq('shop_id', shopId)
              .eq('food_beverage_id', item.foodBeverageId)
              .single();

          final price = (shopItem['price'] as num).toDouble();
          final itemTotal = price * item.quantity;

          await _client.from('order_items').insert({
            'order_round_id': roundId,
            'food_beverage_id': item.foodBeverageId,
            'quantity': item.quantity,
            'sold_qty': item.quantity, // Default sold_qty to quantity on creation
            'price': price,
            'total_amount': itemTotal,
          });

          roundTotal += itemTotal;
        }

        // 4. Update round total
        await _client
            .from('order_rounds')
            .update({'total_amount': roundTotal}).eq('id', roundId);

        orderTotal += roundTotal;
      }

      // 5. Update order total
      await _client
          .from('orders')
          .update({'total_amount': orderTotal}).eq('id', orderId);

      // 6. Fetch complete order with all relations
      final completeOrder = await _client
          .from('orders')
          .select('''
            *,
            shops(*),
            order_rounds(
              *,
              order_items(
                *,
                food_beverages(*)
              )
            )
          ''')
          .eq('id', orderId)
          .single();

      return OrderModel.fromJson(completeOrder);
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<void> deleteOrder(int id) async {
    try {
      await _client.from('orders').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete order: $e');
    }
  }

  Future<void> updateOrderItemSoldQty(int orderItemId, int soldQty) async {
    try {
      await _client
          .from('order_items')
          .update({'sold_qty': soldQty})
          .eq('id', orderItemId);
    } catch (e) {
      throw Exception('Failed to update sold qty: $e');
    }
  }
}

// Helper classes for creating orders
class OrderRoundRequest {
  final int roundNumber;
  final List<OrderItemRequest> items;

  OrderRoundRequest({
    required this.roundNumber,
    required this.items,
  });
}

class OrderItemRequest {
  final int foodBeverageId;
  final int quantity;

  OrderItemRequest({
    required this.foodBeverageId,
    required this.quantity,
  });
}
