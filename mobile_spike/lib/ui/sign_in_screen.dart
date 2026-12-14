import 'package:material_ui/material_ui.dart';

import '../api/cloud_api.dart';
import 'common.dart';

/// First screen: connect this phone to your Rememo account.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onSignIn});

  /// Throws [CloudException] with a readable message when it does not work.
  final Future<void> Function({
    required String serverUrl,
    required String email,
    required String password,
    required bool createAccount,
  }) onSignIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _url = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _create = false;
  bool _show = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_url.text.trim().isEmpty || _email.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Please fill in all three boxes.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSignIn(
        serverUrl: _url.text,
        email: _email.text,
        password: _pass.text,
        createAccount: _create,
      );
    } on CloudException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 24),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.graphic_eq, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 18),
            const Text('Every conversation, remembered.',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15)),
            const SizedBox(height: 8),
            const Text(
              'Connect this phone to your Rememo account. Your Pendant then syncs by itself.',
              style: TextStyle(color: kMuted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Server address',
                hintText: 'http://192.168.1.20:8000',
                helperText: 'Shown on the Mac app under "Phone setup". The phone must be on the same Wi-Fi.',
                helperMaxLines: 3,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _pass,
              obscureText: !_show,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _show ? 'Hide password' : 'Show password',
                  icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
              onSubmitted: (_) => _go(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: kBad)),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: _busy ? 'Please wait...' : (_create ? 'Create account' : 'Sign in'),
              onPressed: _busy ? null : _go,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => setState(() => _create = !_create),
              child: Text(_create ? 'I already have an account' : 'New here? Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
