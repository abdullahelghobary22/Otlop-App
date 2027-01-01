import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: SignupConstants.primaryColor,
            borderRadius: BorderRadius.circular(11),
            boxShadow: [
              BoxShadow(
                color: SignupConstants.primaryColor.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.lock,
            color: Colors.white,
            size: 16,
            semanticLabel: SignupConstants.lockIconTooltip,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          SignupConstants.loginTitle,
          style: TextStyle(
            color: SignupConstants.textColor,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          SignupConstants.loginSubtitle,
          style: TextStyle(color: SignupConstants.mutedColor, fontSize: 12),
        ),
      ],
    );
  }
}
