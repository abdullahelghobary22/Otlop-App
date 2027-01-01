import 'package:flutter/material.dart';
import 'package:otlop_app/constants/signup_constants.dart';
import 'package:otlop_app/models/signup_field_model.dart';
import 'package:otlop_app/widgets/auth_footer.dart';
import 'package:otlop_app/widgets/login_header.dart';
import 'package:otlop_app/widgets/signup_form_field.dart';
import 'package:otlop_app/widgets/signup_social_divider.dart';
import 'package:otlop_app/widgets/signup_social_option.dart';
import 'package:otlop_app/screens/home_screen.dart';
import 'package:otlop_app/screens/signup_screen.dart';
import 'package:otlop_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({this.authService, super.key});

  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
                  22,
                  SignupConstants.pageHorizontalPadding,
                  SignupConstants.pageBottomPadding,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LoginHeader(),
                      const SizedBox(height: 18),
                      SignupFormField(
                        model: SignupFieldModel.email,
                        controller: _emailController,
                        highlighted: true,
                      ),
                      const SizedBox(height: SignupConstants.fieldSpacing),
                      SignupFormField(
                        model: SignupFieldModel.password,
                        controller: _passwordController,
                        strictPassword: false,
                        obscureText: _obscurePassword,
                        suffix: IconButton(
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
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildRememberPasswordRow(),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: SignupConstants.fieldHeight,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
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
                            SignupConstants.loginLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: SignupConstants.sectionSpacing),
                      const SignupSocialDivider(
                        label: SignupConstants.socialContinueLabel,
                      ),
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
              padding: const EdgeInsets.fromLTRB(
                SignupConstants.pageHorizontalPadding,
                SignupConstants.footerTopPadding,
                SignupConstants.pageHorizontalPadding,
                SignupConstants.footerBottomPadding,
              ),
              child: AuthFooter(
                prompt: SignupConstants.dontHaveAccountLabel,
                actionLabel: SignupConstants.signupLabel,
                onAction: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignupScreen(),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRememberPasswordRow() {
    return Row(
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: _rememberMe,
            onChanged: (value) {
              setState(() {
                _rememberMe = value ?? false;
              });
            },
            activeColor: SignupConstants.primaryColor,
            checkColor: Colors.white,
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 4),
        const Text(
          SignupConstants.rememberMe,
          style: TextStyle(
            color: SignupConstants.textColor,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Password reset is not available in the API yet.'),
              ),
            );
          },
          child: const Text(
          SignupConstants.forgotPassword,
          style: TextStyle(
            color: SignupConstants.primaryColor,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          ),
        ),
      ],
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await (widget.authService ?? const AuthService()).login(
        email: _emailController.text,
        password: _passwordController.text,
        remember: _rememberMe,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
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
