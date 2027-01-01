import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/address_model.dart';
import 'package:otlop_app/services/account_service.dart';
import 'package:otlop_app/widgets/address_form.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({this.addressLoader, this.accountService, super.key});

  final Future<AddressModel?> Function()? addressLoader;
  final AccountService? accountService;

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _country = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  AccountService get _service =>
      widget.accountService ?? const AccountService();

  AddressForm get _form => AddressForm(
    firstNameController: _firstName,
    lastNameController: _lastName,
    streetController: _street,
    cityController: _city,
    countryController: _country,
  );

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
      final address = await (widget.addressLoader?.call() ??
          _service.getAddress());
      if (!mounted) return;
      if (address != null) _form.fill(address);
      setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.updateAddress(_form.value);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Address saved.')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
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
          'My Address',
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
                  const Text(
                    'Saved delivery address',
                    style: TextStyle(color: HomeConstants.muted),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: HomeConstants.accent),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _form,
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeConstants.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Save address',
                              style: TextStyle(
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
}
