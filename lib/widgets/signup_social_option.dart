import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';

class SignupSocialOption extends StatelessWidget {
  const SignupSocialOption({
    required this.asset,
    required this.label,
    super.key,
  });

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SignupConstants.socialOptionHeight,
      decoration: BoxDecoration(
        border: Border.all(color: SignupConstants.borderColor),
        borderRadius: BorderRadius.circular(SignupConstants.buttonCornerRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(asset, width: 15, height: 15),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: SignupConstants.textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
