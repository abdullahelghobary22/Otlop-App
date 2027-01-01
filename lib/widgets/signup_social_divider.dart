import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';

class SignupSocialDivider extends StatelessWidget {
  const SignupSocialDivider({
    this.label = SignupConstants.socialSignupLabel,
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: SignupConstants.borderColor)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: TextStyle(color: SignupConstants.mutedColor, fontSize: 10),
          ),
        ),
        Expanded(child: Divider(color: SignupConstants.borderColor)),
      ],
    );
  }
}
