import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role; // AppConstants.roleCustomer or roleAdmin
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  bool get _isStaff => widget.role == AppConstants.roleAdmin;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = context.read<AuthService>();
    final result = await auth.signIn(
      email: _emailCtrl.text,
      password: _passCtrl.text,
      expectedRole: widget.role,
    );

    if (!mounted) return;

    setState(() => _loading = false);

    if (result != null) {
      setState(() => _error = result);
    } else {
      // Login succeeded. LoginScreen (and RoleSelectScreen beneath it) were
      // reached via Navigator.push, so they are still sitting on top of the
      // navigation stack even though AuthGate has already swapped to the
      // logged-in screen underneath. Pop back to the root route so the
      // AuthGate-rendered screen (CustomerHome / AdminDashboard) becomes
      // visible immediately instead of requiring a manual reload.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailCtrl = TextEditingController(text: _emailCtrl.text);
    final dialogFormKey = GlobalKey<FormState>();
    bool sending = false;
    String? dialogError;
    String? dialogSuccess;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Reset Password'),
              content: Form(
                key: dialogFormKey,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      const Text(
                        'Enter your email address and we\'ll send you a link to reset your password.',
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: resetEmailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                      ),
                      if (dialogError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          dialogError!,
                          style: const TextStyle(color: AppColors.cancelled),
                        ),
                      ],
                      if (dialogSuccess != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          dialogSuccess!,
                          style: const TextStyle(color: Colors.green),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sending ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: sending
                      ? null
                      : () async {
                    if (!dialogFormKey.currentState!.validate()) return;
                    setDialogState(() {
                      sending = true;
                      dialogError = null;
                      dialogSuccess = null;
                    });
                    final auth = context.read<AuthService>();
                    final result = await auth.resetPassword(resetEmailCtrl.text.trim());

                    setDialogState(() {
                      sending = false;
                      if (result != null) {
                        dialogError = result;
                      } else {
                        dialogSuccess = 'Reset link sent. Check your inbox.';
                      }
                    });
                  },
                  child: sending
                      ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Send Link'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isStaff ? 'Staff Login' : 'Customer Login'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 24),

              const Icon(Icons.spa, size: 90, color: AppColors.primary),


              Center(
                child:const Text(
                    'Glow Beauty Parlor',
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                ),
              ),


              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.length < 6) ? 'Min 6 characters' : null,
              ),
              if (!_isStaff) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _showForgotPasswordDialog,
                    child: const Text('Forgot Password?'),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.cancelled)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Login'),
                ),
              ),
              if (!_isStaff) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  ),
                  child: const Text("Don't have an account? Sign up"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}