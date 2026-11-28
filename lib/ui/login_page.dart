import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/auth_api.dart';
import 'root_page.dart';

/// 登录/注册页（设计文档 §3 - §8：邮箱+验证码+密码）。
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _account = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  String? _devCode;
  String? _error;

  @override
  void dispose() {
    _account.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_account.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      final devCode = await AuthApi.instance.sendCode(
        type: 'REGISTER',
        accountType: 'EMAIL',
        account: _account.text.trim(),
      );
      setState(() => _devCode = devCode);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      final account = _account.text.trim();
      if (_isRegister) {
        await AuthApi.instance.register(
          accountType: 'EMAIL',
          account: account,
          code: _code.text.trim(),
          password: _password.text,
        );
      } else {
        await AuthApi.instance.login(
          accountType: 'EMAIL',
          account: account,
          password: _password.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RootPage()));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.appTitle, style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(l.loginTagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(_isRegister ? l.loginRegisterTitle : l.loginTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 32),
                TextField(
                  controller: _account,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                      labelText: l.loginEmailField, border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.email_outlined)),
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _code,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                            labelText: l.loginCodeField,
                            border: const OutlineInputBorder(),
                            helperText: _devCode == null
                                ? null
                                : l.loginDevCodeHint(_devCode!)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                        onPressed: _loading ? null : _sendCode,
                        child: Text(l.loginSendCode)),
                  ]),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                      labelText: l.loginPasswordField, border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock_outline)),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _loading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_isRegister ? l.loginRegisterSubmit : l.loginSubmit),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isRegister = !_isRegister;
                    _error = null;
                    _devCode = null;
                  }),
                  child: Text(_isRegister ? l.loginSwitchToLogin : l.loginSwitchToRegister),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_error!, style: const TextStyle(color: Colors.red)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
