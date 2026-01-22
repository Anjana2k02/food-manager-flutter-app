# Food Manager App

A comprehensive Flutter application for managing food orders, shops, and menu items with a beautiful gradient-themed UI.

## Features

### 🏠 Home Screen
- Quick access grid cards for all main features
- Today's summary displaying total orders
- Beautiful gradient design with Dark Blue (#1A237E) and Pink (#FF4081)

### 🍔 Food & Beverages Management
- Add, view, and delete food and beverage items
- Simple and intuitive interface
- Items can be assigned to multiple shops with different prices

### 🏪 Shop Management
- Create and manage shops
- Assign food & beverage items to shops with custom prices
- Edit shop details and item pricing
- View number of items assigned to each shop

### 📝 Create Order (Main Feature)
- Select shop for order
- Multi-round ordering system
- Add/remove rounds dynamically
- Add items with quantity adjustment
- Real-time price calculation
- Round totals and grand total display
- Beautiful gradient UI elements

### 📊 Order History
- View all orders grouped by date
- Expandable date sections
- Detailed order breakdown by rounds
- Professional invoice-style display
- Grand total for each date

### ⚙️ Settings
- About app information
- Load mock data for testing
- Clear all data option
- Version information

## Design Theme

- **Primary Color**: Dark Blue (#1A237E) - 35%
- **Secondary Color**: Pink (#FF4081)
- **Background**: White (#FFFFFF) - 65%
- **Gradient**: Dark Blue to Pink for headers and key elements
- **Style**: Modern, clean, minimalist

## Navigation

Bottom navigation bar with 5 items:
1. Home
2. Shops
3. **Create Order** (Center, elevated FAB)
4. Food & Beverages
5. Settings

## Technical Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **UI Components**: Material Design with custom gradient widgets
- **Data Storage**: In-memory (can be extended with SharedPreferences or SQLite)

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── food_beverage.dart
│   ├── shop.dart
│   ├── shop_item.dart
│   ├── order.dart
│   ├── order_round.dart
│   └── order_item.dart
├── providers/                # State management
│   ├── food_beverage_provider.dart
│   ├── shop_provider.dart
│   └── order_provider.dart
├── screens/                  # UI screens
│   ├── home/
│   ├── shops/
│   ├── food_beverages/
│   ├── orders/
│   └── settings/
├── widgets/                  # Reusable widgets
│   ├── gradient_app_bar.dart
│   ├── gradient_button.dart
│   ├── gradient_card.dart
│   ├── custom_text_field.dart
│   ├── custom_dropdown.dart
│   ├── confirmation_dialog.dart
│   └── custom_bottom_nav_bar.dart
└── utils/                    # Constants and helpers
    └── constants.dart
```

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)

### Installation

1. Install Flutter dependencies:
```bash
cd food-app-fe
flutter pub get
```

2. Run the app:
```bash
flutter run
```

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## Features in Detail

### Order Creation Flow

1. **Select Shop**: Choose from available shops
2. **Manage Rounds**: Add multiple rounds for the same order
3. **Add Items**: Select items from shop's menu and set quantities
4. **Auto-calculation**: Prices and totals calculated automatically
5. **Review Summary**: See round totals and grand total
6. **Save Order**: Store order with date and time

### Data Models

- **FoodBeverage**: Basic food/beverage items
- **Shop**: Shops with assigned items and prices
- **ShopItem**: Items with shop-specific pricing
- **Order**: Complete order with shop and date info
- **OrderRound**: Individual rounds within an order
- **OrderItem**: Items within a round with quantity and pricing

## Testing

Load mock data from Settings screen to test the app:
- 5 sample food & beverage items
- 2 sample shops with items and prices

## Future Enhancements

- [ ] Persistent data storage (SharedPreferences/SQLite)
- [ ] Export orders to PDF/Excel
- [ ] Charts and analytics
- [ ] Multi-currency support
- [ ] User authentication
- [ ] Cloud sync
- [ ] Print receipts
- [ ] Search and filter functionality

## Contributing

This is a demonstration project. Feel free to fork and customize for your needs.

## License

MIT License - Free to use and modify

## Version

1.0.0

## Contact

For questions or support, please open an issue in the repository.
