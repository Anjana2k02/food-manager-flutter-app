import 'package:flutter/foundation.dart';
import '../models/food_beverage_model.dart';
import '../services/supabase_service.dart';

class FoodBeverageProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  List<FoodBeverageModel> _items = [];
  bool _isLoading = false;
  String? _error;

  List<FoodBeverageModel> get items => [..._items];
  bool get isLoading => _isLoading;
  String? get error => _error;

  FoodBeverageModel? findById(int id) {
    try {
      return _items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _supabaseService.getFoodBeverages();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem(String name) async {
    try {
      final newItem = await _supabaseService.createFoodBeverage(name);
      _items.add(newItem);
      _items.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    try {
      await _supabaseService.deleteFoodBeverage(id);
      _items.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearAll() {
    _items = [];
    _error = null;
    notifyListeners();
  }
}
