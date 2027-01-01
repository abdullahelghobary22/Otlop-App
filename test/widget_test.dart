import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:otlop_app/main.dart';
import 'package:otlop_app/models/address_model.dart';
import 'package:otlop_app/models/basket_model.dart';
import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/models/order_model.dart';
import 'package:otlop_app/models/home_category_model.dart';
import 'package:otlop_app/models/product_model.dart';
import 'package:otlop_app/models/user_model.dart';
import 'package:otlop_app/screens/cart_screen.dart';
import 'package:otlop_app/screens/checkout_screen.dart';
import 'package:otlop_app/screens/home_screen.dart';
import 'package:otlop_app/screens/orders_screen.dart';
import 'package:otlop_app/screens/profile_screen.dart';
import 'package:otlop_app/screens/login_screen.dart';
import 'package:otlop_app/screens/restaurant_details_screen.dart';
import 'package:otlop_app/screens/signup_screen.dart';
import 'package:otlop_app/services/account_service.dart';
import 'package:otlop_app/services/auth_service.dart';
import 'package:otlop_app/services/basket_service.dart';
import 'package:otlop_app/services/orders_service.dart';
import 'package:otlop_app/widgets/home_product_card.dart';

class _FakeAuthService extends AuthService {
  const _FakeAuthService();

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    return UserModel(displayName: 'Sam Example', email: email, token: 't');
  }

  @override
  Future<UserModel> register({
    required String displayName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    return UserModel(displayName: displayName, email: email, token: 't');
  }
}

class _FakeBasketService extends BasketService {
  const _FakeBasketService();

  @override
  Future<BasketModel> setItemQuantity({
    required BasketModel basket,
    required int productId,
    required int quantity,
  }) async {
    return BasketModel(
      id: basket.id,
      items: [
        for (final item in basket.items)
          if (item.id != productId)
            item
          else if (quantity > 0)
            item.copyWith(quantity: quantity),
      ],
    );
  }
}

class _FakeOrdersService extends OrdersService {
  const _FakeOrdersService();

  @override
  Future<OrderModel> createOrder({
    required int deliveryMethodId,
    required AddressModel shippingAddress,
  }) async {
    return _order;
  }

  @override
  Future<List<OrderModel>> getOrders() async => const [_order];
}

class _FakeAccountService extends AccountService {
  const _FakeAccountService();

  @override
  Future<AddressModel> updateAddress(AddressModel address) async => address;
}

const _basket = BasketModel(
  id: 'basket-1',
  items: [
    BasketItemModel(
      id: 28,
      productName: 'Costa Latte',
      price: 95,
      pictureUrl: '',
      category: 'Latte',
      brand: 'Costa',
      quantity: 2,
    ),
  ],
);

const _order = OrderModel(
  id: 10245,
  buyerEmail: 'sam@example.com',
  shippingAddress: AddressModel(
    firstName: 'Sam',
    lastName: 'Example',
    street: '14 Tahrir Square',
    city: 'Cairo',
    country: 'Egypt',
  ),
  status: 'Delivered',
  orderDate: null,
  items: [
    OrderItemModel(
      id: 1,
      productId: 28,
      productName: 'Costa Latte',
      pictureUrl: '',
      quantity: 2,
      price: 95,
    ),
  ],
  deliveryMethod: 'Express',
  deliveryCost: 25,
  subTotal: 190,
  total: 215,
);

const _product = ProductModel(
  id: 28,
  name: 'Costa Latte',
  description: 'Classic espresso with steamed milk.',
  pictureUrl: '',
  price: 95,
  brandId: 2,
  brand: 'Costa',
  categoryId: 2,
  category: 'Latte',
);

void main() {
  testWidgets('onboarding leads to signup', (tester) async {
    await tester.pumpWidget(const OtlopApp());
    expect(find.text('Your favorite coffee, delivered fast'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);
    expect(find.text('Create account'), findsNWidgets(2));
  });

  testWidgets('signup registers through the API service and opens home', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SignupScreen(
          authService: const _FakeAuthService(),
          homeBuilder: (_) => HomeScreen(
            categoryLoader: () async => const [
              HomeCategoryModel(id: 2, name: 'Latte'),
            ],
            brandsLoader: () async => const [
              BrandModel(id: 2, name: 'Costa'),
            ],
            productsLoader: () async => const [_product],
          ),
        ),
      ),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Sam Example');
    await tester.enterText(find.byType(TextFormField).at(1), 'sam@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), '123456789');
    await tester.enterText(find.byType(TextFormField).at(3), 'P@ssw0rd');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Popular right now'), findsOneWidget);
    expect(find.text('Latte'), findsAtLeastNWidgets(1));
    expect(find.text('Costa'), findsAtLeastNWidgets(1));
    expect(find.byType(HomeProductCard), findsOneWidget);
  });

  testWidgets('login screen matches the login flow and returns to signup', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SignupScreen(authService: _FakeAuthService()),
      ),
    );
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back 👋'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('or continue with'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsNWidgets(2));
  });

  testWidgets('restaurant details shows API menu items for the brand', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantDetailsScreen(
          brand: const BrandModel(id: 2, name: 'Costa'),
          productsLoader: () async => const [_product],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Costa'), findsAtLeastNWidgets(1));
    expect(find.text('Popular Items'), findsOneWidget);
    expect(find.text('Costa Latte'), findsOneWidget);
    expect(find.text('EGP 95'), findsOneWidget);
  });

  test('parses categories from the categories API response', () {
    final categories = HomeCategoryModel.listFromJson([
      {'id': 2, 'name': 'Latte', 'pictureUrl': 'https://example.com/l.jpg'},
      {'id': 6, 'name': 'Cake', 'pictureUrl': ''},
    ]);
    expect(categories.map((category) => category.name), ['Latte', 'Cake']);
    expect(categories.first.id, 2);
  });

  test('parses products from the products API response', () {
    final products = ProductModel.listFromPayload({
      'count': 1,
      'data': [
        {
          'id': 28,
          'name': 'Costa Latte',
          'description': 'Classic espresso.',
          'pictureUrl': '',
          'price': 95.0,
          'brandId': 2,
          'brand': 'Costa',
          'categoryId': 2,
          'category': 'Latte',
        },
      ],
    });
    expect(products.single.brand, 'Costa');
    expect(products.single.priceLabel, '95');
  });
  testWidgets('cart shows basket items and updates quantity', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(
          basketLoader: () async => _basket,
          basketService: const _FakeBasketService(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('Costa Latte'), findsOneWidget);
    expect(find.text('190'), findsWidgets);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('285'), findsWidgets);
  });

  testWidgets('checkout places an order with the chosen delivery method', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CheckoutScreen(
          basket: _basket,
          deliveryMethodsLoader: () async => const [
            DeliveryMethodModel(
              id: 1,
              shortName: 'Express',
              description: 'Fast delivery',
              cost: 25,
              deliveryTime: '30 mins',
            ),
          ],
          addressLoader: () async => _order.shippingAddress,
          ordersService: const _FakeOrdersService(),
          accountService: const _FakeAccountService(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Express'), findsOneWidget);
    expect(find.text('215 EGP'), findsOneWidget);

    await tester.ensureVisible(find.text('Place order · 215 EGP'));
    await tester.tap(find.text('Place order · 215 EGP'));
    await tester.pumpAndSettle();
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(find.text('Order #10245'), findsOneWidget);
  });

  testWidgets('orders list filters by status', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: OrdersScreen(ordersLoader: () async => const [_order])),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Order #10245'), findsOneWidget);
    expect(find.text('● Delivered'), findsOneWidget);

    await tester.tap(find.textContaining('Active'));
    await tester.pumpAndSettle();
    expect(find.text('No orders here yet.'), findsOneWidget);
  });

  testWidgets('profile shows the account user and menu', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          userLoader: () async => const UserModel(
            displayName: 'Sam Example',
            email: 'sam@example.com',
            token: 't',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Sam Example'), findsOneWidget);
    expect(find.text('sam@example.com'), findsOneWidget);
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('My Address'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  test('parses basket and order API responses', () {
    final basket = BasketModel.fromJson({
      'id': 'b1',
      'items': [
        {
          'id': 28,
          'productName': 'Costa Latte',
          'price': 95.0,
          'pictureUrl': '',
          'category': 'Latte',
          'brand': 'Costa',
          'quantity': 2,
        },
      ],
    });
    expect(basket.itemCount, 2);
    expect(basket.subtotal, 190);

    final orders = OrderModel.listFromJson([
      {
        'id': 7,
        'buyerEmail': 'sam@example.com',
        'shippingAddress': {
          'firstName': 'Sam',
          'lastName': 'Example',
          'street': '14 Tahrir Square',
          'city': 'Cairo',
          'country': 'Egypt',
        },
        'status': 'Processing',
        'orderDate': '2026-08-15T10:00:00',
        'items': [],
        'deliveryMethod': 'Standard',
        'deliveryCost': 15.0,
        'subTotal': 100.0,
        'total': 115.0,
      },
    ]);
    expect(orders.single.status, 'Processing');
    expect(orders.single.shippingAddress?.city, 'Cairo');
  });

}
