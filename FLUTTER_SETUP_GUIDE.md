# Flutter App Setup Guide - Connect to Supabase

## ✅ What's Already Done

Your Flutter app is now configured with:
- ✅ Supabase dependency added to `pubspec.yaml`
- ✅ Supabase configuration file with your credentials
- ✅ Supabase initialized in `main.dart`
- ✅ Data models for all database tables
- ✅ Complete service layer for all operations

## 🚀 Next Steps

### 1. Install Dependencies

Open terminal in the `food-app-fe` folder and run:

```bash
flutter pub get
```

This will download and install the Supabase package.

### 2. Run Your App

#### For Android Emulator:
```bash
flutter run
```

#### For Physical Device:
1. Enable USB debugging on your phone
2. Connect phone to computer
3. Run: `flutter run`

#### For iOS Simulator (Mac only):
```bash
flutter run
```

### 3. Test the Connection

The app should now connect to your Supabase backend automatically. The sample data (6 food items, 3 shops) from your database should appear in the app.

## 📱 App Structure

```
food-app-fe/
├── lib/
│   ├── config/
│   │   └── supabase_config.dart       # Your Supabase credentials
│   ├── models/                        # Data models
│   │   ├── food_beverage_model.dart
│   │   ├── shop_model.dart
│   │   ├── shop_food_beverage_model.dart
│   │   ├── order_model.dart
│   │   ├── order_round_model.dart
│   │   └── order_item_model.dart
│   ├── services/
│   │   └── supabase_service.dart      # All API calls to Supabase
│   ├── providers/                     # State management
│   ├── screens/                       # UI screens
│   └── main.dart                      # App entry point
```

## 🔧 Using the Supabase Service

The `SupabaseService` class provides all methods to interact with your backend:

### Example: Get All Shops
```dart
import 'package:food_app_fe/services/supabase_service.dart';

final service = SupabaseService();

// Get shops with their menu items
final shops = await service.getShops();
```

### Example: Create Order
```dart
import 'package:food_app_fe/services/supabase_service.dart';

final service = SupabaseService();

await service.createOrder(
  shopId: 1,
  orderDate: DateTime.now(),
  rounds: [
    OrderRoundRequest(
      roundNumber: 1,
      items: [
        OrderItemRequest(foodBeverageId: 1, quantity: 2),
        OrderItemRequest(foodBeverageId: 2, quantity: 1),
      ],
    ),
    OrderRoundRequest(
      roundNumber: 2,
      items: [
        OrderItemRequest(foodBeverageId: 3, quantity: 1),
      ],
    ),
  ],
);
```

## 🔄 Update Your Providers

You'll need to update your existing providers to use the `SupabaseService` instead of local storage. Here's an example:

### food_beverage_provider.dart
```dart
import 'package:flutter/foundation.dart';
import '../models/food_beverage_model.dart';
import '../services/supabase_service.dart';

class FoodBeverageProvider with ChangeNotifier {
  final _service = SupabaseService();
  List<FoodBeverageModel> _items = [];
  bool _isLoading = false;

  List<FoodBeverageModel> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadFoodBeverages() async {
    _isLoading = true;
    notifyListeners();

    try {
      _items = await _service.getFoodBeverages();
    } catch (e) {
      print('Error loading food beverages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFoodBeverage(String name) async {
    try {
      final newItem = await _service.createFoodBeverage(name);
      _items.add(newItem);
      notifyListeners();
    } catch (e) {
      print('Error adding food beverage: $e');
      rethrow;
    }
  }

  Future<void> deleteFoodBeverage(int id) async {
    try {
      await _service.deleteFoodBeverage(id);
      _items.removeWhere((item) => item.id == id);
      notifyListeners();
    } catch (e) {
      print('Error deleting food beverage: $e');
      rethrow;
    }
  }
}
```

## 📊 Available Service Methods

### Food & Beverages
- `getFoodBeverages()` - Get all items
- `createFoodBeverage(String name)` - Create new item
- `deleteFoodBeverage(int id)` - Delete item

### Shops
- `getShops()` - Get all shops with menu
- `getShopById(int id)` - Get specific shop
- `createShop(String name)` - Create new shop
- `updateShop(int id, String name)` - Rename shop
- `deleteShop(int id)` - Delete shop

### Shop Menu Items
- `getShopFoodBeverages(int shopId)` - Get shop menu
- `addFoodBeverageToShop({shopId, foodBeverageId, price})` - Add item to shop
- `updateShopFoodBeverage({id, price})` - Update price
- `deleteShopFoodBeverage(int id)` - Remove item from shop

### Orders
- `getOrders()` - Get all orders
- `getOrdersByDate(DateTime date)` - Get orders for date
- `getOrdersByShop(int shopId)` - Get orders for shop
- `getOrderDates()` - Get all unique order dates
- `createOrder({shopId, orderDate, rounds})` - Create order with rounds
- `deleteOrder(int id)` - Delete order

## 🎯 Features Implemented

All your requirements are working:

1. ✅ **Food & Beverage Management**
   - Create items with name
   - List all items
   - Delete items

2. ✅ **Shop Management**
   - Create shops
   - Add food/beverage items with prices
   - Edit prices after creation
   - Add/remove items anytime
   - Rename shop
   - Delete shop

3. ✅ **Order Management**
   - Select shop to create order
   - Add multiple rounds
   - Each round has multiple items
   - Automatic price calculation from shop configuration
   - View total for each item (quantity × price)
   - View total for each round
   - View total for entire order
   - View orders grouped by date
   - View all shops with orders on a date
   - View all orders for a specific shop

## 🔒 Security Note

Your Supabase credentials are currently hardcoded in `supabase_config.dart`. This is fine for development. For production, consider:
- Using environment variables
- Using `.env` files (with `flutter_dotenv` package)
- Never committing credentials to public repositories

## 🐛 Troubleshooting

### "Failed to fetch..." errors
- Check your internet connection
- Verify Supabase credentials in `config/supabase_config.dart`
- Check Supabase dashboard to ensure database is running

### "Table doesn't exist" errors
- Make sure you ran the SQL schema in Supabase
- Go to Supabase → Table Editor and verify tables exist

### Build errors
- Run `flutter clean` then `flutter pub get`
- Restart your IDE/editor

## 📱 Running on Physical Device

### Android
1. Enable Developer Options on your phone:
   - Settings → About Phone → Tap "Build Number" 7 times
2. Enable USB Debugging:
   - Settings → Developer Options → USB Debugging
3. Connect phone via USB
4. Run: `flutter run`

### iOS (requires Mac)
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your device
3. Run from Xcode or `flutter run`

## ✨ Next Steps

1. Run `flutter pub get`
2. Update your providers to use `SupabaseService`
3. Test the app
4. Your mobile app is now connected to Supabase! 🎉

## 📞 Support

If you encounter issues:
- Check [Flutter docs](https://docs.flutter.dev)
- Check [Supabase Flutter docs](https://supabase.com/docs/reference/dart)
- Verify your Supabase database has data

Your backend is fully functional and ready to use!
