# Supabase Setup Guide for Food Manager

## 1. Create Supabase Project

1. Go to [Supabase](https://supabase.com)
2. Sign up or log in
3. Click "New Project"
4. Fill in:
   - **Project Name**: Food Manager
   - **Database Password**: (create a strong password and save it)
   - **Region**: Choose closest to your users
5. Wait for project to be created (~2 minutes)

## 2. Run Database Schema

1. In your Supabase dashboard, click on **SQL Editor** (left sidebar)
2. Click **New Query**
3. Copy the entire contents of `supabase-schema.sql` file
4. Paste it into the SQL editor
5. Click **Run** or press `Ctrl+Enter`
6. You should see "Success. No rows returned" message

## 3. Get Your API Keys

1. Click on **Settings** (gear icon in left sidebar)
2. Click on **API** in the settings menu
3. You'll need:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon/public key**: This is your API key for client-side requests

**Important**: Save these values! You'll need them in your Flutter app.

## 4. Configure Row Level Security (Optional)

If you want to add authentication and user-specific access:

1. Go to **Authentication** → **Policies**
2. For each table, you can create policies like:
   - Allow all users to read (SELECT)
   - Allow authenticated users to insert/update/delete

For now, you can keep RLS disabled for development (all operations are allowed).

To disable RLS (for testing):
```sql
ALTER TABLE food_beverages DISABLE ROW LEVEL SECURITY;
ALTER TABLE shops DISABLE ROW LEVEL SECURITY;
ALTER TABLE shop_food_beverages DISABLE ROW LEVEL SECURITY;
ALTER TABLE orders DISABLE ROW LEVEL SECURITY;
ALTER TABLE order_rounds DISABLE ROW LEVEL SECURITY;
ALTER TABLE order_items DISABLE ROW LEVEL SECURITY;
```

## 5. Verify Setup

### Check Tables
1. Go to **Table Editor** in Supabase dashboard
2. You should see all 6 tables:
   - food_beverages
   - shops
   - shop_food_beverages
   - orders
   - order_rounds
   - order_items

### Check Sample Data
If you ran the complete schema with sample data, you should see:
- 6 food/beverage items
- 3 shops
- Multiple shop menu items

## 6. Using Supabase REST API

Supabase automatically generates REST APIs for all your tables!

### Base URL
```
https://YOUR_PROJECT_ID.supabase.co/rest/v1/
```

### Authentication Header
All requests need this header:
```
apikey: YOUR_ANON_KEY
Authorization: Bearer YOUR_ANON_KEY
```

### Example API Calls

#### Get All Food & Beverages
```
GET /food_beverages
```

#### Create Food/Beverage
```
POST /food_beverages
Content-Type: application/json

{
  "name": "New Item"
}
```

#### Get Shop with Menu Items
```
GET /shops?id=eq.1&select=*,shop_food_beverages(id,price,food_beverages(id,name))
```

#### Create Order with Rounds
You'll need to do this in multiple steps:
1. Create order
2. Create rounds
3. Create items
4. Update totals

Or use Supabase RPC functions for complex operations.

## 7. Flutter Integration

### Add Supabase to Flutter

1. Add dependency to `pubspec.yaml`:
```yaml
dependencies:
  supabase_flutter: ^2.3.4
```

2. Initialize in your Flutter app:
```dart
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_ANON_KEY',
  );

  runApp(MyApp());
}

final supabase = Supabase.instance.client;
```

3. Use in your code:
```dart
// Get all food beverages
final response = await supabase
    .from('food_beverages')
    .select();

// Create new food beverage
await supabase
    .from('food_beverages')
    .insert({'name': 'Pizza'});

// Get shop with menu
final shop = await supabase
    .from('shops')
    .select('*, shop_food_beverages(*, food_beverages(*))')
    .eq('id', shopId)
    .single();

// Delete item
await supabase
    .from('food_beverages')
    .delete()
    .eq('id', itemId);
```

## 8. Example: Creating an Order

Here's how to create an order with rounds in Flutter:

```dart
Future<void> createOrder({
  required int shopId,
  required String orderDate,
  required List<Round> rounds,
}) async {
  // 1. Create order
  final orderResponse = await supabase
      .from('orders')
      .insert({
        'shop_id': shopId,
        'order_date': orderDate,
        'total_amount': 0,
      })
      .select()
      .single();

  final orderId = orderResponse['id'];
  double orderTotal = 0;

  // 2. Create rounds with items
  for (var round in rounds) {
    final roundResponse = await supabase
        .from('order_rounds')
        .insert({
          'order_id': orderId,
          'round_number': round.number,
          'total_amount': 0,
        })
        .select()
        .single();

    final roundId = roundResponse['id'];
    double roundTotal = 0;

    // 3. Create items
    for (var item in round.items) {
      // Get price from shop_food_beverages
      final shopItem = await supabase
          .from('shop_food_beverages')
          .select('price')
          .eq('shop_id', shopId)
          .eq('food_beverage_id', item.foodBeverageId)
          .single();

      final price = shopItem['price'];
      final itemTotal = price * item.quantity;

      await supabase
          .from('order_items')
          .insert({
            'order_round_id': roundId,
            'food_beverage_id': item.foodBeverageId,
            'quantity': item.quantity,
            'price': price,
            'total_amount': itemTotal,
          });

      roundTotal += itemTotal;
    }

    // 4. Update round total
    await supabase
        .from('order_rounds')
        .update({'total_amount': roundTotal})
        .eq('id', roundId);

    orderTotal += roundTotal;
  }

  // 5. Update order total
  await supabase
      .from('orders')
      .update({'total_amount': orderTotal})
      .eq('id', orderId);
}
```

## 9. Useful Supabase Features

### Real-time Subscriptions
Listen to changes in real-time:
```dart
final subscription = supabase
    .from('orders')
    .stream(primaryKey: ['id'])
    .listen((data) {
      // Handle new orders
      print('New order: $data');
    });
```

### Storage (Optional)
If you want to add images:
1. Go to **Storage** in dashboard
2. Create a bucket (e.g., "food-images")
3. Upload and manage images from Flutter

### Edge Functions (Optional)
For complex business logic, you can create serverless functions.

## 10. Production Checklist

Before going live:

- [ ] Enable Row Level Security (RLS)
- [ ] Create proper authentication policies
- [ ] Set up database backups (automatic in paid plans)
- [ ] Configure custom domain (optional)
- [ ] Set up proper indexes (already done in schema)
- [ ] Test all operations thoroughly
- [ ] Monitor usage in Supabase dashboard

## Database Schema Overview

```
food_beverages
├── id (primary key)
├── name
└── timestamps

shops
├── id (primary key)
├── name
└── timestamps

shop_food_beverages
├── id (primary key)
├── shop_id (foreign key → shops)
├── food_beverage_id (foreign key → food_beverages)
├── price
└── timestamps

orders
├── id (primary key)
├── shop_id (foreign key → shops)
├── order_date
├── total_amount
└── timestamps

order_rounds
├── id (primary key)
├── order_id (foreign key → orders)
├── round_number
├── total_amount
└── timestamps

order_items
├── id (primary key)
├── order_round_id (foreign key → order_rounds)
├── food_beverage_id (foreign key → food_beverages)
├── quantity
├── price
├── total_amount
└── timestamps
```

## Support

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
- [Supabase Discord Community](https://discord.supabase.com)

## Cost

Supabase offers:
- **Free tier**: Perfect for development and small projects
  - 500 MB database space
  - 1 GB file storage
  - 2 GB bandwidth
  - 50,000 monthly active users

- **Paid plans**: Start at $25/month for production apps
