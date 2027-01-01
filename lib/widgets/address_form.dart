import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/address_model.dart';

class AddressForm extends StatelessWidget {
  const AddressForm({
    required this.firstNameController,
    required this.lastNameController,
    required this.streetController,
    required this.cityController,
    required this.countryController,
    super.key,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController streetController;
  final TextEditingController cityController;
  final TextEditingController countryController;

  void fill(AddressModel address) {
    firstNameController.text = address.firstName;
    lastNameController.text = address.lastName;
    streetController.text = address.street;
    cityController.text = address.city;
    countryController.text = address.country;
  }

  AddressModel get value => AddressModel(
    firstName: firstNameController.text,
    lastName: lastNameController.text,
    street: streetController.text,
    city: cityController.text,
    country: countryController.text,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _field('First name', firstNameController)),
            const SizedBox(width: 12),
            Expanded(child: _field('Last name', lastNameController)),
          ],
        ),
        const SizedBox(height: 12),
        _field('Street', streetController),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _field('City', cityController)),
            const SizedBox(width: 12),
            Expanded(child: _field('Country', countryController)),
          ],
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HomeConstants.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HomeConstants.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HomeConstants.accent),
        ),
      ),
    );
  }
}
