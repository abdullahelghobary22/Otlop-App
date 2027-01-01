import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';

enum SignupFieldType { fullName, email, phone, password }

class SignupFieldModel {
  const SignupFieldModel({
    required this.type,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  final SignupFieldType type;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  static const SignupFieldModel fullName = SignupFieldModel(
    type: SignupFieldType.fullName,
    label: SignupConstants.fullNameLabel,
    hint: SignupConstants.fullNameHint,
    icon: Icons.person_outline,
    textCapitalization: TextCapitalization.words,
  );
  static const SignupFieldModel email = SignupFieldModel(
    type: SignupFieldType.email,
    label: SignupConstants.emailLabel,
    hint: SignupConstants.emailHint,
    icon: Icons.mail_outline,
    keyboardType: TextInputType.emailAddress,
  );
  static const SignupFieldModel phone = SignupFieldModel(
    type: SignupFieldType.phone,
    label: SignupConstants.phoneLabel,
    hint: SignupConstants.phoneHint,
    icon: Icons.phone_iphone,
    keyboardType: TextInputType.phone,
  );
  static const SignupFieldModel password = SignupFieldModel(
    type: SignupFieldType.password,
    label: SignupConstants.passwordLabel,
    hint: SignupConstants.passwordHint,
    icon: Icons.lock_outline,
  );

  static const List<SignupFieldModel> fields = [
    fullName,
    email,
    phone,
    password,
  ];

  String? validate(String? value, {bool strictPassword = true}) {
    final trimmedValue = value?.trim() ?? '';

    switch (type) {
      case SignupFieldType.fullName:
        return trimmedValue.isEmpty ? SignupConstants.nameRequiredError : null;
      case SignupFieldType.email:
        if (trimmedValue.isEmpty) {
          return SignupConstants.emailRequiredError;
        }
        if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(trimmedValue)) {
          return SignupConstants.invalidEmailError;
        }
        return null;
      case SignupFieldType.phone:
        return trimmedValue.isEmpty ? SignupConstants.phoneRequiredError : null;
      case SignupFieldType.password:
        if (value == null || value.isEmpty) {
          return SignupConstants.passwordRequiredError;
        }
        if (!strictPassword) return null;
        final pattern = RegExp(
          r'^(?=.{6,10}$)(?=.*\d)(?=.*[a-z])(?=.*[A-Z])(?=.*[^A-Za-z0-9]).*$',
        );
        if (!pattern.hasMatch(value)) {
          return SignupConstants.passwordLengthError;
        }
        return null;
    }
  }
}
