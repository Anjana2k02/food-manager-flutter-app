import 'package:flutter/foundation.dart';
import '../models/shop_model.dart';
import '../models/shop_item.dart';
import '../services/supabase_service.dart';

class ShopProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  List<ShopModel> _shops = [];
  bool _isLoading = false;
  String? _error;

  List<ShopModel> get shops => [..._shops];
  bool get isLoading => _isLoading;
  String? get error => _error;

  ShopModel? findById(int id) {
    try {
      return _shops.firstWhere((shop) => shop.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Fetch all shops from Supabase
  Future<void> fetchShops() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _shops = await _supabaseService.getShops();
      _error = null;
    } catch (e) {
      _error = 'Failed to fetch shops: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new shop to Supabase
  Future<void> addShop(String name, List<ShopItem> items) async {
    try {
      // Create shop first
      final newShop = await _supabaseService.createShop(name);

      // Add food beverages to shop with prices
      for (final item in items) {
        await _supabaseService.addFoodBeverageToShop(
          shopId: newShop.id,
          foodBeverageId: item.foodBeverageId,
          price: item.price,
        );
      }

      // Refresh shops list to get updated data
      await fetchShops();
    } catch (e) {
      _error = 'Failed to add shop: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Update an existing shop in Supabase
  Future<void> updateShop(int id, String name, List<ShopItem> items) async {
    try {
      // Update shop name
      await _supabaseService.updateShop(id, name);

      // Get current shop food beverages
      final currentItems = await _supabaseService.getShopFoodBeverages(id);

      // Delete items that are no longer in the list
      for (final currentItem in currentItems) {
        final stillExists = items.any(
          (item) => item.foodBeverageId == currentItem.foodBeverageId,
        );
        if (!stillExists) {
          await _supabaseService.deleteShopFoodBeverage(currentItem.id);
        }
      }

      // Add or update items
      for (final item in items) {
        final existingItem = currentItems.where(
          (ci) => ci.foodBeverageId == item.foodBeverageId,
        ).firstOrNull;

        if (existingItem != null) {
          // Update price if changed
          if (existingItem.price != item.price) {
            await _supabaseService.updateShopFoodBeverage(
              id: existingItem.id,
              price: item.price,
            );
          }
        } else {
          // Add new item
          await _supabaseService.addFoodBeverageToShop(
            shopId: id,
            foodBeverageId: item.foodBeverageId,
            price: item.price,
          );
        }
      }

      // Refresh shops list
      await fetchShops();
    } catch (e) {
      _error = 'Failed to update shop: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a shop from Supabase
  Future<void> deleteShop(int id) async {
    try {
      await _supabaseService.deleteShop(id);
      _shops.removeWhere((shop) => shop.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete shop: $e';
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all local shop data (cache only, does not delete from Supabase)
  void clearAll() {
    _shops.clear();
    _error = null;
    notifyListeners();
  }
}
