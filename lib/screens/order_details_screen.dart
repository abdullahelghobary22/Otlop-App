import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/order_model.dart';
import 'package:otlop_app/services/orders_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({required this.order, this.orderLoader, super.key});

  final OrderModel order;
  final Future<OrderModel> Function()? orderLoader;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late OrderModel _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final fresh = await (widget.orderLoader?.call() ??
          const OrdersService().getOrder(widget.order.id));
      if (!mounted) return;
      setState(() => _order = fresh);
    } catch (_) {
      // Keep showing the order passed from the list.
    }
  }

  @override
  Widget build(BuildContext context) {
    final address = _order.shippingAddress;
    return Scaffold(
      backgroundColor: HomeConstants.background,
      appBar: AppBar(
        backgroundColor: HomeConstants.background,
        elevation: 0,
        foregroundColor: HomeConstants.text,
        title: Text(
          'Order #${_order.id}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _order.dateLabel,
                style: const TextStyle(color: HomeConstants.muted),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: HomeConstants.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '● ${_order.status}',
                  style: const TextStyle(
                    color: HomeConstants.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle('Items'),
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
                for (var i = 0; i < _order.items.length; i++) ...[
                  if (i > 0) const Divider(height: 28),
                  _itemRow(_order.items[i]),
                ],
              ],
            ),
          ),
          if (address != null && address.summary.isNotEmpty) ...[
            const SizedBox(height: 24),
            _sectionTitle('Delivery address'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: HomeConstants.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: HomeConstants.accent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (address.fullName.isNotEmpty)
                          Text(
                            address.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: HomeConstants.text,
                            ),
                          ),
                        Text(
                          address.summary,
                          style: const TextStyle(color: HomeConstants.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          _sectionTitle('Order summary'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: HomeConstants.border),
            ),
            child: Column(
              children: [
                _row('Subtotal', '${_order.subTotalLabel} EGP'),
                const SizedBox(height: 10),
                _row(
                  'Delivery${_order.deliveryMethod.isEmpty ? '' : ' (${_order.deliveryMethod})'}',
                  '${_order.deliveryCostLabel} EGP',
                ),
                const SizedBox(height: 12),
                const Divider(color: HomeConstants.border),
                const SizedBox(height: 12),
                _row('Total', '${_order.totalLabel} EGP', bold: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        color: HomeConstants.text,
      ),
    );
  }

  Widget _itemRow(OrderItemModel item) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: item.pictureUrl.isEmpty
              ? Container(
                  width: 56,
                  height: 56,
                  color: const Color(0xFFF1F2F4),
                  child: const Icon(
                    Icons.local_cafe_outlined,
                    color: HomeConstants.muted,
                  ),
                )
              : Image.network(
                  item.pictureUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 56,
                    height: 56,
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
                  color: HomeConstants.text,
                ),
              ),
              Text(
                '${item.priceLabel} EGP × ${item.quantity}',
                style: const TextStyle(
                  color: HomeConstants.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${item.lineTotalLabel} EGP',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: HomeConstants.text,
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: bold ? HomeConstants.text : HomeConstants.muted,
            fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: bold ? HomeConstants.accent : HomeConstants.text,
          ),
        ),
      ],
    );
  }
}
