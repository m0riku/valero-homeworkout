import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_colors.dart';
import '../widgets/app_text_field.dart';
import '../widgets/page_header.dart';

// Email + password login and registration, backed by Supabase Auth.
// After a successful login AuthGate switches to the next screen by itself.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _register = false;
  bool _loading = false;
  bool _showPassword = false;
  String? _emailError;
  String? _passwordError;
  String? _message;
  bool _messageIsError = false;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() {
      _emailError = _emailPattern.hasMatch(email)
          ? null
          : 'Masukkan email yang valid';
      _passwordError = password.length >= 6
          ? null
          : 'Password minimal 6 karakter';
    });
    return _emailError == null && _passwordError == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_validate()) return;
    setState(() {
      _loading = true;
      _message = null;
    });

    final auth = Supabase.instance.client.auth;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      if (_register) {
        final res = await auth.signUp(email: email, password: password);
        // With email confirmation on, there is no session until the link is clicked
        if (res.session == null && mounted) {
          setState(() {
            _register = false;
            _messageIsError = false;
            _message =
                'Akun dibuat. Cek email $email untuk konfirmasi, '
                'lalu masuk di sini.';
          });
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _messageIsError = true;
          _message = _translate(e);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _messageIsError = true;
          _message = 'Tidak bisa terhubung. Periksa koneksi internetmu.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _translate(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login')) return 'Email atau password salah.';
    if (msg.contains('not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk emailmu.';
    }
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    if (msg.contains('rate limit') || e.statusCode == '429') {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    }
    return e.message;
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _emailError = 'Isi email dulu untuk reset password');
      return;
    }
    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (mounted) {
        setState(() {
          _messageIsError = false;
          _message = 'Link reset password sudah dikirim ke $email.';
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _messageIsError = true;
          _message = _translate(e);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleMode() => setState(() {
    _register = !_register;
    _message = null;
    _emailError = null;
    _passwordError = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            children: [
              Text(
                (_register ? 'Buat akun' : 'Selamat datang').toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _register ? 'Daftar ke Valero' : 'Masuk ke Valero',
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _register
                    ? 'Buat akun supaya latihan dan riwayatmu tersimpan '
                          'dan bisa dibuka di HP mana pun.'
                    : 'Masuk untuk melanjutkan latihan dan melihat '
                          'riwayatmu.',
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              AppTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'nama@email.com',
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'Minimal 6 karakter',
                errorText: _passwordError,
                obscureText: !_showPassword,
                autofillHints: [
                  _register ? AutofillHints.newPassword : AutofillHints.password,
                ],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              if (!_register)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _resetPassword,
                    child: const Text(
                      'Lupa password?',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                const SizedBox(height: 16),
              if (_message != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _messageIsError
                          ? Colors.redAccent
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    _message!,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: _messageIsError
                          ? Colors.redAccent
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 8),
              PrimaryButton(
                label: _register ? 'Daftar' : 'Masuk',
                icon: _register
                    ? Icons.person_add_alt_1_rounded
                    : Icons.login_rounded,
                loading: _loading,
                onTap: _submit,
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: _register
                    ? 'Sudah punya akun? Masuk'
                    : 'Belum punya akun? Daftar',
                outlined: true,
                onTap: _loading ? null : _toggleMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
