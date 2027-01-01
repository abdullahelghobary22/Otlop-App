import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/user_model.dart';
import 'package:otlop_app/screens/address_screen.dart';
import 'package:otlop_app/screens/login_screen.dart';
import 'package:otlop_app/screens/onboarding_screen.dart';
import 'package:otlop_app/screens/orders_screen.dart';
import 'package:otlop_app/services/account_service.dart';
import 'package:otlop_app/services/api_client.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({this.userLoader, super.key});

  final Future<UserModel> Function()? userLoader;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = ApiClient.displayName ?? '';
  String _email = ApiClient.email ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!ApiClient.isLoggedIn && widget.userLoader == null) return;
    try {
      final user = await (widget.userLoader?.call() ??
          const AccountService().getCurrentUser());
      if (!mounted) return;
      setState(() {
        if (user.displayName.isNotEmpty) _name = user.displayName;
        if (user.email.isNotEmpty) _email = user.email;
      });
    } catch (_) {
      // Fall back to the saved session name/email.
    }
  }

  Future<void> _logout() async {
    await ApiClient.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = ApiClient.isLoggedIn || widget.userLoader != null;
    return Scaffold(
      backgroundColor: HomeConstants.background,
      bottomNavigationBar: const MainBottomNavigationBar(currentIndex: 4),
      body: !loggedIn
          ? SafeArea(child: _loginPrompt())
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                _headerBand(),
                Transform.translate(
                  offset: const Offset(0, -36),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _userCard(),
                        const SizedBox(height: 24),
                        const Text(
                          'Support',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: HomeConstants.text,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: HomeConstants.border),
                          ),
                          child: Column(
                            children: [
                              _menuRow(
                                icon: Icons.settings_outlined,
                                title: 'Settings',
                                subtitle: 'App preferences',
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  );
                                },
                              ),
                              const Divider(
                                height: 1,
                                indent: 72,
                                color: HomeConstants.border,
                              ),
                              _menuRow(
                                icon: Icons.help_outline,
                                title: 'Help & Support',
                                subtitle: 'Get help or contact us',
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const HelpSupportScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout),
                            label: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFE9E4),
                              foregroundColor: HomeConstants.accent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _loginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_outline,
              size: 56,
              color: HomeConstants.muted,
            ),
            const SizedBox(height: 16),
            const Text(
              'Log in to see your profile.',
              style: TextStyle(color: HomeConstants.muted, fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeConstants.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log in'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBand() {
    return Container(
      height: 190,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF7A4D), HomeConstants.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: 24,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Profile',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _userCard() {
    final initial = _name.trim().isEmpty
        ? 'A'
        : _name.trim()[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: HomeConstants.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE9E4),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: HomeConstants.accent,
                  ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: HomeConstants.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _name.isEmpty ? 'OTLOB User' : _name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: HomeConstants.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(_email, style: const TextStyle(color: HomeConstants.muted)),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _quickAction(
                  icon: Icons.receipt_long_outlined,
                  label: 'My Orders',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OrdersScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _quickAction(
                  icon: Icons.location_on_outlined,
                  label: 'My Address',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddressScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: HomeConstants.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: HomeConstants.accent, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: HomeConstants.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: HomeConstants.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: HomeConstants.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: HomeConstants.text,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: HomeConstants.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: HomeConstants.muted),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _offers = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      appBar: AppBar(
        backgroundColor: HomeConstants.background,
        elevation: 0,
        foregroundColor: HomeConstants.text,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: HomeConstants.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: _notifications,
                  onChanged: (value) =>
                      setState(() => _notifications = value),
                  activeThumbColor: HomeConstants.accent,
                  title: const Text(
                    'Order notifications',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Updates about your orders'),
                ),
                const Divider(height: 1, color: HomeConstants.border),
                SwitchListTile(
                  value: _offers,
                  onChanged: (value) => setState(() => _offers = value),
                  activeThumbColor: HomeConstants.accent,
                  title: const Text(
                    'Offers & promotions',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Deals from your favorite brands'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'OTLOB · Version 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: HomeConstants.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I place an order?',
      'Add items to your cart, tap Checkout, confirm your delivery address and delivery method, then place the order.',
    ),
    (
      'Where can I see my orders?',
      'Open the Orders tab or My Orders in your profile to see your order history and status.',
    ),
    (
      'How do I change my delivery address?',
      'Open Profile, tap My Address, update the fields and save. The new address is used at checkout.',
    ),
    (
      'Can I change an order after placing it?',
      'Orders cannot be edited in the app after they are placed. Check the order status in the Orders tab.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      appBar: AppBar(
        backgroundColor: HomeConstants.background,
        elevation: 0,
        foregroundColor: HomeConstants.text,
        title: const Text(
          'Help & Support',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Frequently asked questions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: HomeConstants.text,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: HomeConstants.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _faqs.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: HomeConstants.border),
                  ExpansionTile(
                    title: Text(
                      _faqs[i].$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: HomeConstants.text,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _faqs[i].$2,
                            style: const TextStyle(
                              color: HomeConstants.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
