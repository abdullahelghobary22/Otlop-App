import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';
import 'package:otlop_app/models/signup_field_model.dart';

class SignupFormField extends StatelessWidget {
  const SignupFormField({
    required this.model,
    required this.controller,
    this.obscureText = false,
    this.highlighted = false,
    this.suffix,
    this.strictPassword = true,
    super.key,
  });

  final SignupFieldModel model;
  final TextEditingController controller;
  final bool obscureText;
  final bool highlighted;
  final Widget? suffix;
  final bool strictPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model.label,
          style: const TextStyle(
            color: SignupConstants.textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: SignupConstants.fieldLabelSpacing),
        TextFormField(
          controller: controller,
          validator: (value) => model.validate(value, strictPassword: strictPassword),
          keyboardType: model.keyboardType,
          textCapitalization: model.textCapitalization,
          obscureText: obscureText,
          style: const TextStyle(
            color: SignupConstants.textColor,
            fontSize: 12,
          ),
          decoration: InputDecoration(
            hintText: model.hint,
            hintStyle: const TextStyle(
              color: SignupConstants.hintColor,
              fontSize: 12,
            ),
            prefixIcon: Icon(
              model.icon,
              size: 16,
              color: SignupConstants.mutedColor,
            ),
            suffixIcon: suffix,
            isDense: true,
            constraints: const BoxConstraints(
              minHeight: SignupConstants.fieldHeight,
            ),
            filled: true,
            fillColor: SignupConstants.fieldBackgroundColor,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: highlighted
                    ? SignupConstants.primaryColor
                    : Colors.transparent,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: highlighted
                    ? SignupConstants.primaryColor
                    : Colors.transparent,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: SignupConstants.primaryColor,
                width: 1,
              ),
            ),
            errorStyle: const TextStyle(fontSize: 10, height: 1),
          ),
        ),
      ],
    );
  }
}
