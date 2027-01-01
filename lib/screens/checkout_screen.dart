import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/address_model.dart';
import 'package:otlop_app/models/basket_model.dart';
import 'package:otlop_app/models/order_model.dart';
import 'package:otlop_app/screens/orders_screen.dart';
import 'package:otlop_app/services/account_service.dart';
import 'package:otlop_app/services/orders_service.dart';
import 'package:otlop_app/widgets/address_form.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    required this.basket,
    this.deliveryMethodsLoader,
    this.addressLoader,
    this.ordersService,
    this.accountService,
    super.key,
  });

  final BasketModel basket;
  final Future<List<DeliveryMethodModel>> Function()? deliveryMethodsLoader;
  final Future<AddressModel?> Function()? addressLoader;
  final OrdersService? ordersService;
  final AccountService? accountService;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _country = TextEditingController();

  List<DeliveryMethodModel> _methods = const [];
  DeliveryMethodModel? _selected;
  bool _loading = true;
  bool _placing = false;
  String? _error;

  OrdersService get _orders => widget.ordersService ?? const OrdersService();
  AccountService get _account =>
      widget.accountService ?? const AccountService();

  AddressForm get _form => AddressForm(
    firstNameController: _firstName,
    lastNameController: _lastName,
    streetController: _street,
    cityController: _city,
    countryController: _country,
  );

  double get _total => widget.basket.subtotal + (_selected?.cost ?? 0);
  String get _totalLabel => _total == _total.roundToDouble()
      ? _total.toStringAsFixed(0)
      : _total.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _street.dispose();
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final methods = await (widget.deliveryMethodsLoader?.call() ??
          _orders.getDeliveryMethods());
      AddressModel? address;
      try {
        address = await (widget.addressLoader?.call() ??
            _account.getAddress());
      } catch (_) {
        address = null;
      }
      if (!mounted) return;
      if (address != null) _form.fill(address);
      setState(() {
        _methods = methods;
        _selected = methods.isEmpty ? null : methods.first;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    final method = _selected;
    if (method == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a delivery method first.')),
      );
      return;
    }
    setState(() => _placing = true);
    try {
      final address = _form.value;
      final order = await _orders.createOrder(
        deliveryMethodId: method.id,
        shippingAddress: address,
      );
      // Keep the saved address in sync; a failure here should not
      // undo an order that was already placed.
      try {
        await _account.updateAddress(address);
      } catch (_) {}
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${order.id} placed successfully.')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      appBar: AppBar(
        backgroundColor: HomeConstants.background,
        elevation: 0,
        foregroundColor: HomeConstants.text,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: HomeConstants.accent),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(color: HomeConstants.accent),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _sectionTitle('Delivery address'),
                  const SizedBox(height: 12),
                  _form,
                  const SizedBox(height: 24),
                  _sectionTitle('Delivery method'),
                  const SizedBox(height: 12),
                  if (_methods.isEmpty)
                    const Text(
                      'No delivery methods available.',
                      style: TextStyle(color: HomeConstants.muted),
                    )
                  else
                    for (final method in _methods) _methodTile(method),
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
                        _row(
                          'Subtotal',
                          '${widget.basket.subtotalLabel} EGP',
                        ),
                        const SizedBox(height: 10),
                        _row(
                          'Delivery fee',
                          _selected == null
                              ? '-'
                              : '${_selected!.costLabel} EGP',
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: HomeConstants.border),
                        const SizedBox(height: 12),
                        _row('Total', '$_totalLabel EGP', bold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _placing ? null : _placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeConstants.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: _placing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : Text(
                              'Place order · $_totalLabel EGP',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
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

  Widget _methodTile(DeliveryMethodModel method) {
    final selected = _selected?.id == method.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => setState(() => _selected = method),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? HomeConstants.accent
                  : HomeConstants.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected
                    ? HomeConstants.accent
                    : HomeConstants.muted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.shortName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: HomeConstants.text,
                      ),
                    ),
                    if (method.description.isNotEmpty ||
                        method.deliveryTime.isNotEmpty)
                      Text(
                        [
                          method.description,
                          method.deliveryTime,
                        ].where((part) => part.isNotEmpty).join(' · '),
                        style: const TextStyle(
                          color: HomeConstants.muted,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '${method.costLabel} EGP',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: HomeConstants.accent,
                ),
              ),
            ],
          ),
        ),
      ),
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
