import 'package:flutter/material.dart';

class AppColors {
  // Light Minimal Theme - Apple Style
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF1F5F9);
  static const Color accent = Color(0xFF2563EB);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFEF4444); // soft material red
  static const Color errorLight = Color(0xFFFEE2E2);

  // Legacy aliases for compatibility (mapped to new palette)
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = textSecondary;
  static const Color lightGrey = border;
  static const Color darkBlue = accent;
  static const Color pink = error;
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.accent,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.accent,
        surface: AppColors.background,
        error: AppColors.error,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.textPrimary,
        onError: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.white,
        elevation: 2,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: AppColors.border.withOpacity(0.6),
        color: AppColors.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class AppStrings {
  static const String appName = 'Food Manager';
  static const String home = 'Home';
  static const String shops = 'Shops';
  static const String orders = 'Orders';
  static const String foodBeverages = 'Food & Beverages';
  static const String settings = 'Settings';
  static const String createOrder = 'Create Order';
  static const String viewOrders = 'Order History';
  static const String todaySummary = 'Today\'s Summary';
  static const String manageShops = 'Manage Shops';
  static const String aboutApp = 'About App';
  static const String clearAllData = 'Clear All Data';
  static const String version = 'Version';
  static const String addShop = 'Add Shop';
  static const String editShop = 'Edit Shop';
  static const String shopName = 'Shop Name';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String confirmDelete = 'Confirm Delete';
  static const String deleteShopMessage =
      'Are you sure you want to delete this shop?';
  static const String deleteFBMessage =
      'Are you sure you want to delete this item?';
  static const String addFoodBeverage = 'Add Food/Beverage';
  static const String foodBeverageName = 'Food/Beverage Name';
  static const String selectShop = 'Select Shop';
  static const String selectItem = 'Select Item';
  static const String addRound = 'Add Round';
  static const String round = 'Round';
  static const String quantity = 'Quantity';
  static const String price = 'Price';
  static const String total = 'Total';
  static const String roundTotal = 'Round Total';
  static const String orderTotal = 'Order Total';
  static const String grandTotal = 'Grand Total';
  static const String rs = 'Rs.';
  static const String noShops = 'No shops available. Add a shop first.';
  static const String noItems = 'No items available.';
  static const String noOrders = 'No orders found.';
  static const String orderSaved = 'Order saved successfully!';
  static const String itemsAssigned = 'items assigned';
  static const String clearDataMessage =
      'Are you sure you want to clear all data? This action cannot be undone.';
}
