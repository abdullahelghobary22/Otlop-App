import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';

class SignupHeader extends StatelessWidget {
  const SignupHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          SignupConstants.title,
          style: TextStyle(
            color: SignupConstants.textColor,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          SignupConstants.subtitle,
          style: TextStyle(color: SignupConstants.mutedColor, fontSize: 12),
        ),
      ],
    );
  }
}
