import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../models/order_round.dart';
import '../services/supabase_service.dart';

/// Groups orders by date, then by shop
typedef OrdersByDateAndShop = Map<String, Map<String, List<OrderModel>>>;

class OrderProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<OrderModel> get orders => [..._orders];
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<OrderModel> get ordersGroupedByDate {
    final sorted = [..._orders];
    sorted.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return sorted;
  }

  Map<String, List<OrderModel>> get ordersGroupedByDateMap {
    final Map<String, List<OrderModel>> grouped = {};
    for (var order in _orders) {
      final dateKey =
          '${order.orderDate.year}-${order.orderDate.month.toString().padLeft(2, '0')}-${order.orderDate.day.toString().padLeft(2, '0')}';
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(order);
    }
    return grouped;
  }

  /// Groups orders by date, then by shop name
  OrdersByDateAndShop get ordersGroupedByDateAndShop {
    final OrdersByDateAndShop grouped = {};

    for (var order in _orders) {
      final dateKey =
          '${order.orderDate.year}-${order.orderDate.month.toString().padLeft(2, '0')}-${order.orderDate.day.toString().padLeft(2, '0')}';
      final shopName = order.shopName ?? order.shop?.name ?? 'Unknown Shop';

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = {};
      }
      if (!grouped[dateKey]!.containsKey(shopName)) {
        grouped[dateKey]![shopName] = [];
      }
      grouped[dateKey]![shopName]!.add(order);
    }

    // Sort orders within each shop by createdAt descending
    for (var dateKey in grouped.keys) {
      for (var shopName in grouped[dateKey]!.keys) {
        grouped[dateKey]![shopName]!.sort((a, b) {
          final aTime = a.createdAt ?? DateTime(2000);
          final bTime = b.createdAt ?? DateTime(2000);
          return bTime.compareTo(aTime);
        });
      }
    }

    return grouped;
  }

  double getTodaysTotal() {
    final today = DateTime.now();
    final todayOrders = _orders.where((order) {
      return order.orderDate.year == today.year &&
          order.orderDate.month == today.month &&
          order.orderDate.day == today.day;
    });
    return todayOrders.fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  int getTodaysOrderCount() {
    final today = DateTime.now();
    return _orders.where((order) {
      return order.orderDate.year == today.year &&
          order.orderDate.month == today.month &&
          order.orderDate.day == today.day;
    }).length;
  }

  double getTotalForDate(DateTime date) {
    final dateOrders = _orders.where((order) {
      return order.orderDate.year == date.year &&
          order.orderDate.month == date.month &&
          order.orderDate.day == date.day;
    });
    return dateOrders.fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  OrderModel? findById(int id) {
    try {
      return _orders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _supabaseService.getOrders();
    } catch (e) {
      _error = e.toString();
      print('Error loading orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addOrder(
    int shopId,
    String shopName,
    List<OrderRound> rounds, {
    OrderType orderType = OrderType.dining,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Convert OrderRound to OrderRoundRequest
      final roundRequests = rounds.map((round) {
        return OrderRoundRequest(
          roundNumber: round.roundNumber,
          items: round.items.map((item) {
            return OrderItemRequest(
              foodBeverageId: item.foodBeverageId,
              quantity: item.quantity,
            );
          }).toList(),
        );
      }).toList();

      // Create order in Supabase
      final newOrder = await _supabaseService.createOrder(
        shopId: shopId,
        orderDate: DateTime.now(),
        rounds: roundRequests,
        orderType: orderType.dbValue,
      );
      final orderWithShop =
          newOrder.copyWith(shopName: newOrder.shopName ?? shopName);
      _orders.add(orderWithShop);
    } catch (e) {
      _error = e.toString();
      print('Error adding order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteOrder(int id) async {
    try {
      await _supabaseService.deleteOrder(id);
      _orders.removeWhere((order) => order.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('Error deleting order: $e');
      rethrow;
    }
  }

  Future<void> loadOrdersByDate(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _supabaseService.getOrdersByDate(date);
    } catch (e) {
      _error = e.toString();
      print('Error loading orders by date: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrdersByShop(int shopId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _supabaseService.getOrdersByShop(shopId);
    } catch (e) {
      _error = e.toString();
      print('Error loading orders by shop: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearAll() {
    _orders.clear();
    notifyListeners();
  }
}
