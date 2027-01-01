import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';
import 'package:otlop_app/models/signup_field_model.dart';
import 'package:otlop_app/screens/home_screen.dart';
import 'package:otlop_app/screens/login_screen.dart';
import 'package:otlop_app/widgets/auth_footer.dart';
import 'package:otlop_app/widgets/signup_form_field.dart';
import 'package:otlop_app/widgets/signup_header.dart';
import 'package:otlop_app/widgets/signup_social_divider.dart';
import 'package:otlop_app/widgets/signup_social_option.dart';
import 'package:otlop_app/services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({this.homeBuilder, this.authService, super.key});

  final WidgetBuilder? homeBuilder;
  final AuthService? authService;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtr = TextEditingController();
  final emailCtr = TextEditingController();
  final phoneCtr = TextEditingController();
  final passwordCtr = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    nameCtr.dispose();
    emailCtr.dispose();
    phoneCtr.dispose();
    passwordCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SignupConstants.pageHorizontalPadding,
                  SignupConstants.pageTopPadding,
                  SignupConstants.pageHorizontalPadding,
                  SignupConstants.pageBottomPadding,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SignupHeader(),
                      const SizedBox(height: SignupConstants.sectionSpacing),
                      ..._buildFields(),
                      const SizedBox(height: SignupConstants.sectionSpacing),
                      SizedBox(
                        height: SignupConstants.fieldHeight,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _createAccount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SignupConstants.primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 8,
                            shadowColor: SignupConstants.primaryColor
                                .withValues(
                                  alpha: SignupConstants.buttonShadowOpacity,
                                ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                SignupConstants.buttonCornerRadius,
                              ),
                            ),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Text(
                            SignupConstants.createAccount,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: SignupConstants.sectionSpacing),
                      const SignupSocialDivider(),
                      const SizedBox(
                        height: SignupConstants.socialSectionSpacing,
                      ),
                      const Row(
                        children: [
                          Expanded(
                            child: SignupSocialOption(
                              asset: SignupConstants.githubAsset,
                              label: SignupConstants.githubLabel,
                            ),
                          ),
                          SizedBox(width: SignupConstants.socialOptionSpacing),
                          Expanded(
                            child: SignupSocialOption(
                              asset: SignupConstants.gitlabAsset,
                              label: SignupConstants.gitlabLabel,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                SignupConstants.pageHorizontalPadding,
                SignupConstants.footerTopPadding,
                SignupConstants.pageHorizontalPadding,
                SignupConstants.footerBottomPadding,
              ),
              child: AuthFooter(
                prompt: SignupConstants.existingAccountLabel,
                actionLabel: SignupConstants.loginLabel,
                onAction: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    final fields = SignupFieldModel.fields;

    return [
      for (var index = 0; index < fields.length; index++) ...[
        SignupFormField(
          model: fields[index],
          controller: _controllerFor(fields[index].type),
          obscureText:
              fields[index].type == SignupFieldType.password &&
              _obscurePassword,
          suffix: fields[index].type == SignupFieldType.password
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 17,
                    color: SignupConstants.mutedColor,
                  ),
                  tooltip: _obscurePassword
                      ? SignupConstants.showPassword
                      : SignupConstants.hidePassword,
                )
              : null,
        ),
        if (index < fields.length - 1)
          const SizedBox(height: SignupConstants.fieldSpacing),
      ],
    ];
  }

  TextEditingController _controllerFor(SignupFieldType type) {
    return switch (type) {
      SignupFieldType.fullName => nameCtr,
      SignupFieldType.email => emailCtr,
      SignupFieldType.phone => phoneCtr,
      SignupFieldType.password => passwordCtr,
    };
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _loading = true);
    try {
      await (widget.authService ?? const AuthService()).register(
        displayName: nameCtr.text,
        email: emailCtr.text,
        phoneNumber: phoneCtr.text,
        password: passwordCtr.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: widget.homeBuilder ?? (_) => const HomeScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
