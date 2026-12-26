import 'login_panel.dart';
import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/auth_service.dart';

enum AccountMode {
  login('Login', 'Sign in'),
  register('Create customer account', 'Create account'),
  forgot('Forgot password?', 'Send reset link'),
  logout('Log out of AirVault?', 'Log out');

  const AccountMode(this.title, this.action);
  final String title;
  final String action;
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.auth, required this.mode});
  final AuthService auth;
  final AccountMode mode;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  String? _error;
  AccountMode get mode => widget.mode;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login(String? message) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
      arguments: message,
    );
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    try {
      switch (mode) {
        case AccountMode.register:
          await widget.auth.register(_name.text.trim(), email, _password.text);
          if (mounted) {
            _login('Account created. Sign in with your new password.');
          }
        case AccountMode.login:
          await widget.auth.login(email, _password.text);
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.splash,
              (_) => false,
            );
          }
        case AccountMode.forgot:
          await widget.auth.forgot(email);
          if (mounted) {
            _login(
              'If the email is registered, check your inbox for a reset link.',
            );
          }
        case AccountMode.logout:
          await widget.auth.logout();
          if (mounted) _login('You have logged out.');
      }
    } on AuthFailure catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.message;
        _busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Could not access your session. Please try again.';
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final login = mode == AccountMode.login;
    final register = mode == AccountMode.register;
    final notice = ModalRoute.of(context)?.settings.arguments;
    final form = Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (login && notice is String && _error == null)
            Semantics(
              liveRegion: true,
              child: Text(
                notice,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          if (register) _field('Full name', _name, Icons.person_outline),
          if (mode != AccountMode.logout)
            _field('Email', _email, Icons.mail_outline, email: true),
          if (login || register)
            _field('Password', _password, Icons.lock_outline, password: true),
          if (register)
            _field(
              'Confirm password',
              null,
              Icons.lock_outline,
              password: true,
            ),
          if (login)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.pushNamed(context, AppRoutes.forgot),
                child: const Text('Forgot password?'),
              ),
            ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 20,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? Semantics(
                    label: 'Processing request',
                    child: const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Text(mode.action),
          ),
          if (login) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.register),
              child: const Text('Sign up'),
            ),
          ] else
            TextButton(
              onPressed: _busy
                  ? null
                  : () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        _login(null);
                      }
                    },
              child: Text(
                mode == AccountMode.logout ? 'Cancel' : 'Back to sign in',
              ),
            ),
        ],
      ),
    );
    return PopScope(
      canPop: !_busy,
      child: LoginPanel(
        title: mode.title,
        subtitle: switch (mode) {
          AccountMode.login => 'Sign in to AirVault',
          AccountMode.register => 'Use your email to register with AirVault.',
          AccountMode.forgot =>
            'Enter your email to get a password reset link.',
          AccountMode.logout =>
            'You will need to sign in again on this device.',
        },
        symbol: switch (mode) {
          AccountMode.login => null,
          AccountMode.register => Icons.person_add_alt_1_outlined,
          AccountMode.forgot => Icons.mark_email_read_outlined,
          AccountMode.logout => Icons.logout,
        },
        form: AutofillGroup(child: form),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController? controller,
    IconData icon, {
    bool password = false,
    bool email = false,
  }) {
    final login = mode == AccountMode.login;
    final last =
        controller == null || (login && password) || mode == AccountMode.forgot;
    final field = TextFormField(
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: last ? (_) => _submit() : null,
      autofillHints: [
        if (email)
          login ? AutofillHints.username : AutofillHints.email
        else if (password)
          login ? AutofillHints.password : AutofillHints.newPassword
        else
          AutofillHints.name,
      ],
      controller: controller,
      enabled: !_busy,
      keyboardType: email
          ? TextInputType.emailAddress
          : password
          ? TextInputType.visiblePassword
          : TextInputType.name,
      obscureText: password && !_visible,
      autocorrect: !password && !email,
      enableSuggestions: !password,
      decoration: InputDecoration(
        prefixIcon: login ? null : Icon(icon, size: 20),
        helperText: controller == _password && mode == AccountMode.register
            ? 'At least 8 characters'
            : null,
        suffixIcon: controller == _password
            ? IconButton(
                tooltip: _visible ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => _visible = !_visible),
                icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
              )
            : null,
      ),
      validator: (input) {
        final value = input ?? '';
        if (value.trim().isEmpty) return '$label is required';
        if (email &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
          return 'Enter a valid email address';
        }
        if (controller == _password &&
            mode == AccountMode.register &&
            value.length < 8) {
          return 'Use at least 8 characters';
        }
        if (controller == null && value != _password.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF393849),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Semantics(textField: true, label: label, child: field),
        ],
      ),
    );
  }
}
