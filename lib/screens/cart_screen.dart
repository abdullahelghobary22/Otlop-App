import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/basket_model.dart';
import 'package:otlop_app/screens/checkout_screen.dart';
import 'package:otlop_app/screens/login_screen.dart';
import 'package:otlop_app/services/api_client.dart';
import 'package:otlop_app/services/basket_service.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({this.basketLoader, this.basketService, super.key});

  final Future<BasketModel> Function()? basketLoader;
  final BasketService? basketService;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<BasketModel> _future;
  BasketModel? _basket;
  bool _updating = false;

  BasketService get _service => widget.basketService ?? const BasketService();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<BasketModel> _load() async {
    final basket = await (widget.basketLoader?.call() ??
        _service.getBasket());
    _basket = basket;
    return basket;
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _changeQuantity(BasketItemModel item, int quantity) async {
    final basket = _basket;
    if (basket == null || _updating) return;
    setState(() => _updating = true);
    try {
      final updated = await _service.setItemQuantity(
        basket: basket,
        productId: item.id,
        quantity: quantity,
      );
      if (!mounted) return;
      setState(() {
        _basket = updated;
        _future = Future.value(updated);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      bottomNavigationBar: MainBottomNavigationBar(
        currentIndex: 2,
        cartCount: _basket?.itemCount ?? 0,
      ),
      body: SafeArea(
        bottom: false,
        child: !ApiClient.isLoggedIn && widget.basketLoader == null
            ? _loginPrompt()
            : FutureBuilder<BasketModel>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _basket == null) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: HomeConstants.accent,
                      ),
                    );
                  }
                  if (snapshot.hasError && _basket == null) {
                    return _message(
                      'Could not load your cart.',
                      actionLabel: 'Retry',
                      onAction: _retry,
                    );
                  }
                  final basket = _basket ?? snapshot.data ?? BasketModel.empty;
                  return Column(
                    children: [
                      _header(basket),
                      Expanded(
                        child: basket.isEmpty
                            ? _message(
                                'Your cart is empty.\nAdd something tasty from Home.',
                              )
                            : _itemsList(basket),
                      ),
                      if (!basket.isEmpty) _orderSummary(basket),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _loginPrompt() {
    return _message(
      'Log in to see your cart.',
      actionLabel: 'Log in',
      onAction: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        );
      },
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
              Icons.shopping_bag_outlined,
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

  Widget _header(BasketModel basket) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Your Cart',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 30,
              color: HomeConstants.text,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: HomeConstants.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${basket.items.length} items',
              style: const TextStyle(
                color: HomeConstants.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsList(BasketModel basket) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Items',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: HomeConstants.text,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: HomeConstants.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < basket.items.length; i++) ...[
                if (i > 0) const Divider(height: 28),
                _itemRow(basket.items[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _itemRow(BasketItemModel item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: item.pictureUrl.isEmpty
              ? Container(
                  width: 68,
                  height: 68,
                  color: const Color(0xFFF1F2F4),
                  child: const Icon(
                    Icons.local_cafe_outlined,
                    color: HomeConstants.muted,
                  ),
                )
              : Image.network(
                  item.pictureUrl,
                  width: 68,
                  height: 68,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 68,
                    height: 68,
                    color: const Color(0xFFF1F2F4),
                    child: const Icon(
                      Icons.local_cafe_outlined,
                      color: HomeConstants.muted,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: HomeConstants.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [item.brand, item.category]
                    .where((part) => part.isNotEmpty)
                    .join(' · '),
                style: const TextStyle(
                  color: HomeConstants.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      text: item.lineTotalLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: HomeConstants.text,
                      ),
                      children: const [
                        TextSpan(
                          text: ' EGP',
                          style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                            color: HomeConstants.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _quantityControl(item),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quantityControl(BasketItemModel item) {
    return Row(
      children: [
        _qtyButton(
          Icons.remove,
          false,
          () => _changeQuantity(item, item.quantity - 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '${item.quantity}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        _qtyButton(
          Icons.add,
          true,
          () => _changeQuantity(item, item.quantity + 1),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, bool filled, VoidCallback onTap) {
    return InkWell(
      onTap: _updating ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: filled ? HomeConstants.accent : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: filled ? null : Border.all(color: HomeConstants.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: filled ? Colors.white : HomeConstants.text,
        ),
      ),
    );
  }

  Widget _orderSummary(BasketModel basket) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order summary',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: HomeConstants.text,
            ),
          ),
          const SizedBox(height: 14),
          _summaryRow('Subtotal', '${basket.subtotalLabel} EGP'),
          const SizedBox(height: 10),
          _summaryRow('Delivery fee', 'At checkout'),
          const SizedBox(height: 14),
          const Divider(color: HomeConstants.border),
          const SizedBox(height: 10),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(color: HomeConstants.muted, fontSize: 12),
                  ),
                  Text.rich(
                    TextSpan(
                      text: basket.subtotalLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 28,
                        color: HomeConstants.text,
                      ),
                      children: const [
                        TextSpan(
                          text: ' EGP',
                          style: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 13,
                            color: HomeConstants.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      final placed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute<bool>(
                          builder: (_) => CheckoutScreen(basket: basket),
                        ),
                      );
                      if (placed == true && mounted) _retry();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HomeConstants.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Checkout',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: HomeConstants.muted)),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: HomeConstants.text,
          ),
        ),
      ],
    );
  }
}
