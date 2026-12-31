import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../dashboard/dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.authService});
  final AuthService authService;

  @override State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _register = false, _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_register && _password.text != _confirmPassword.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = _register
          ? await widget.authService.registerCustomer(_name.text, _email.text, _password.text)
          : await widget.authService.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => DashboardScreen(user: user, authService: widget.authService)));
    } on AuthException catch (e) { setState(() => _error = e.message); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440), child: Card(child: Padding(padding: const EdgeInsets.all(28), child: Form(
        key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(label: 'AirVault logo', image: true, child: Icon(Icons.ac_unit, size: 52)), const SizedBox(height: 12),
          Text(_register ? 'Create customer account' : 'Welcome to AirVault', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          if (_register) TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person)), validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null),
          if (_register) const SizedBox(height: 14),
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)), validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
          const SizedBox(height: 14), TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)), validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null),
          if (_register) ...[
            const SizedBox(height: 14),
            TextFormField(controller: _confirmPassword, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm password', prefixIcon: Icon(Icons.lock_outline)), validator: (v) => v == null || v.isEmpty ? 'Confirm your password' : null),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
          const SizedBox(height: 20), FilledButton(onPressed: _loading ? null : _submit, child: Text(_loading ? 'Please wait...' : _register ? 'Register' : 'Log in')),
          TextButton(onPressed: _loading ? null : () => setState(() { _register = !_register; _error = null; }), child: Text(_register ? 'Already have an account? Log in' : 'New customer? Create an account')),
          if (!_register) TextButton(onPressed: () => _showReset(context), child: const Text('Forgot password?')),
        ]),
      ))),
    ))),
  );

  void _showReset(BuildContext context) {
    final controller = TextEditingController(text: _email.text);
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Reset password'),
      content: TextField(controller: controller, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
      actions: [TextButton(onPressed: () async {
        try {
          await widget.authService.sendPasswordReset(controller.text);
          if (!dialogContext.mounted) return;
          Navigator.pop(dialogContext);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset link sent. Check your email.')));
        } on AuthException catch (e) {
          if (mounted) setState(() => _error = e.message);
        }
      }, child: const Text('Send link'))],
    ));
  }
}
