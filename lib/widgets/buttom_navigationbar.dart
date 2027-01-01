import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/screens/cart_screen.dart';
import 'package:otlop_app/screens/explore_screen.dart';
import 'package:otlop_app/screens/home_screen.dart';
import 'package:otlop_app/screens/orders_screen.dart';
import 'package:otlop_app/screens/profile_screen.dart';

class MainBottomNavigationBar extends StatelessWidget {
  const MainBottomNavigationBar({
    required this.currentIndex,
    this.cartCount = 0,
    super.key,
  });

  final int currentIndex;
  final int cartCount;

  static const _items = [
    (label: 'Home', icon: Icons.home_outlined),
    (label: 'Explore', icon: Icons.search),
    (label: 'Cart', icon: Icons.shopping_bag_outlined),
    (label: 'Orders', icon: Icons.receipt_long_outlined),
    (label: 'Profile', icon: Icons.person_outline),
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      case 1:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ExploreScreen()),
        );
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CartScreen()),
        );
      case 3:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
        );
      case 4:
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: HomeConstants.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var index = 0; index < _items.length; index++)
              Expanded(
                child: InkWell(
                  onTap: () => _onTap(context, index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            _items[index].icon,
                            size: 27,
                            color: index == currentIndex
                                ? HomeConstants.accent
                                : HomeConstants.muted,
                          ),
                          if (index == 2 && cartCount > 0)
                            Positioned(
                              right: -9,
                              top: -7,
                              child: Container(
                                width: 16,
                                height: 16,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: HomeConstants.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$cartCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _items[index].label,
                        style: TextStyle(
                          color: index == currentIndex
                              ? HomeConstants.accent
                              : HomeConstants.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
