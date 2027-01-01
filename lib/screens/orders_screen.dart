import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/order_model.dart';
import 'package:otlop_app/screens/login_screen.dart';
import 'package:otlop_app/screens/order_details_screen.dart';
import 'package:otlop_app/services/api_client.dart';
import 'package:otlop_app/services/orders_service.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({this.ordersLoader, super.key});

  final Future<List<OrderModel>> Function()? ordersLoader;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

enum _OrderFilter { all, active, completed }

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<OrderModel>> _future;
  _OrderFilter _filter = _OrderFilter.all;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<OrderModel>> _load() {
    return widget.ordersLoader?.call() ??
        const OrdersService().getOrders();
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  bool _isCompleted(OrderModel order) {
    final status = order.status.toLowerCase();
    return status.contains('deliver') || status.contains('complet');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      bottomNavigationBar: const MainBottomNavigationBar(currentIndex: 3),
      body: SafeArea(
        bottom: false,
        child: !ApiClient.isLoggedIn && widget.ordersLoader == null
            ? _message(
                'Log in to see your orders.',
                actionLabel: 'Log in',
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
              )
            : FutureBuilder<List<OrderModel>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: HomeConstants.accent,
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _message(
                      'Could not load your orders.',
                      actionLabel: 'Retry',
                      onAction: _retry,
                    );
                  }
                  final orders = snapshot.data ?? const <OrderModel>[];
                  final active = orders
                      .where((order) => !_isCompleted(order))
                      .toList();
                  final completed = orders.where(_isCompleted).toList();
                  final visible = switch (_filter) {
                    _OrderFilter.all => orders,
                    _OrderFilter.active => active,
                    _OrderFilter.completed => completed,
                  };
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    children: [
                      const Text(
                        'My Orders',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: HomeConstants.text,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _filterBar(
                        allCount: orders.length,
                        activeCount: active.length,
                        completedCount: completed.length,
                      ),
                      const SizedBox(height: 20),
                      if (visible.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 48),
                          child: Center(
                            child: Text(
                              'No orders here yet.',
                              style: TextStyle(color: HomeConstants.muted),
                            ),
                          ),
                        )
                      else
                        for (final order in visible) ...[
                          _orderCard(order),
                          const SizedBox(height: 14),
                        ],
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _message(String text, {String? actionLabel, VoidCallback? onAction}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: HomeConstants.muted,
            ),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HomeConstants.muted, fontSize: 15),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: HomeConstants.accent,
                  foregroundColor: Colors.white,
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterBar({
    required int allCount,
    required int activeCount,
    required int completedCount,
  }) {
    final segments = [
      (_OrderFilter.all, 'All', allCount),
      (_OrderFilter.active, 'Active', activeCount),
      (_OrderFilter.completed, 'Completed', completedCount),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFECEEF1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final (filter, label, count) in segments)
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _filter = filter),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _filter == filter
                        ? Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: '$label ',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _filter == filter
                            ? HomeConstants.text
                            : HomeConstants.muted,
                      ),
                      children: [
                        TextSpan(
                          text: '$count',
                          style: const TextStyle(
                            color: HomeConstants.accent,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _orderCard(OrderModel order) {
    final completed = _isCompleted(order);
    final statusColor = completed
        ? const Color(0xFF1E9E5A)
        : HomeConstants.accent;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailsScreen(order: order),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: HomeConstants.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: HomeConstants.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: HomeConstants.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: HomeConstants.text,
                        ),
                      ),
                      Text(
                        order.dateLabel,
                        style: const TextStyle(
                          color: HomeConstants.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '● ${order.status}',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _thumbnails(order),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${order.itemCount} items'
                    '${order.deliveryMethod.isEmpty ? '' : ' · ${order.deliveryMethod}'}',
                    style: const TextStyle(color: HomeConstants.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: HomeConstants.border),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(color: HomeConstants.muted),
                ),
                Text.rich(
                  TextSpan(
                    text: order.totalLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: HomeConstants.text,
                    ),
                    children: const [
                      TextSpan(
                        text: ' EGP',
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 12,
                          color: HomeConstants.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbnails(OrderModel order) {
    final shown = order.items.take(2).toList();
    final extra = order.items.length - shown.length;
    return Row(
      children: [
        for (final item in shown)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ClipOval(
              child: item.pictureUrl.isEmpty
                  ? Container(
                      width: 40,
                      height: 40,
                      color: const Color(0xFFF1F2F4),
                      child: const Icon(
                        Icons.local_cafe_outlined,
                        size: 20,
                        color: HomeConstants.muted,
                      ),
                    )
                  : Image.network(
                      item.pictureUrl,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 40,
                        height: 40,
                        color: const Color(0xFFF1F2F4),
                        child: const Icon(
                          Icons.local_cafe_outlined,
                          size: 20,
                          color: HomeConstants.muted,
                        ),
                      ),
                    ),
            ),
          ),
        if (extra > 0)
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F2F4),
              shape: BoxShape.circle,
            ),
            child: Text(
              '+$extra',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: HomeConstants.muted,
              ),
            ),
          ),
      ],
    );
  }
}
