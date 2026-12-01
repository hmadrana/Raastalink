import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_service.dart';
import '../../widgets/raasta_widgets.dart';
import 'signup_screen.dart';
import '../passenger/passenger_shell.dart';
import '../driver/driver_shell.dart';
import '../operator_web/operator_portal_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isStaffMode = false;
  String _staffRole = 'driver';

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final selectedRole = _isStaffMode ? _staffRole : 'passenger';
      final user = await _apiService.login(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
        fallbackRole: selectedRole,
      );

      if (!mounted) return;
      Widget destination;
      if (user.role == 'driver') {
        destination = const DriverShell();
      } else if (user.role == 'operator' || user.role == 'admin') {
        destination = const OperatorPortalScreen();
      } else {
        destination = PassengerShell(userName: user.name);
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => destination),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.directions_bus_rounded,
                        color: AppTheme.background,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'Raasta',
                            style: TextStyle(color: AppTheme.textPrimary),
                          ),
                          TextSpan(
                            text: 'Link',
                            style: TextStyle(color: AppTheme.primaryTeal),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Smart Transit for a Connected City',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
                    ),
                    const SizedBox(height: 40),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isStaffMode ? 'Driver & Operator Portal' : 'Welcome Back',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isStaffMode
                                ? 'Sign in with your assigned fleet or operator ID'
                                : 'Sign in to track routes, fares & live buses',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (_isStaffMode) ...[
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'driver', label: Text('Driver App')),
                          ButtonSegment(value: 'operator', label: Text('Operator Web')),
                        ],
                        selected: {_staffRole},
                        onSelectionChanged: (val) => setState(() => _staffRole = val.first),
                      ),
                      const SizedBox(height: 16),
                    ],
                    RaastaTextField(
                      controller: _identifierController,
                      hintText: _isStaffMode
                          ? 'Operator / Driver Email or ID'
                          : 'Email or Mobile Number',
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your email or mobile number';
                        }
                        if (val.trim().length < 5) {
                          return 'Enter a valid email or 11-digit phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    RaastaTextField(
                      controller: _passwordController,
                      hintText: 'Password',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (val.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppTheme.textSecondary,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: AppTheme.primaryTeal,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    RaastaPrimaryButton(
                      label: _isStaffMode
                          ? (_staffRole == 'driver' ? 'Sign In as Driver' : 'Open Operator Portal')
                          : 'Sign In',
                      isLoading: _isLoading,
                      onPressed: _handleSignIn,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppTheme.surfaceBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or continue as',
                            style: TextStyle(
                              color: AppTheme.textSecondary.withValues(alpha: 0.85),
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppTheme.surfaceBorder)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _isStaffMode = !_isStaffMode),
                      icon: Icon(
                        _isStaffMode
                            ? Icons.directions_walk_rounded
                            : Icons.person_outline_rounded,
                        color: AppTheme.primaryTeal,
                        size: 20,
                      ),
                      label: Text(
                        _isStaffMode
                            ? 'Back to Passenger Login'
                            : 'Driver / Operator Portal Login',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppTheme.surface,
                        minimumSize: const Size(double.infinity, 52),
                        side: const BorderSide(color: AppTheme.surfaceBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (!_isStaffMode)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Don't have a passenger account? ",
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SignUpScreen()),
                            ),
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                color: AppTheme.primaryTeal,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}