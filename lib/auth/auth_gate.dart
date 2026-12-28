import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({required this.configured, super.key});

  final bool configured;

  @override
  Widget build(BuildContext context) {
    if (!configured) return const _BackendSetupPage();

    return StreamBuilder<AuthState>(
      stream: AuthService.instance.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ??
            AuthService.instance.currentSession;
        if (session == null) return const AuthPage();
        return const AppShellEntry();
      },
    );
  }
}

/// Kept as a small indirection so the authentication layer does not own
/// application navigation. The actual app shell is supplied by main.dart.
class AppShellEntry extends StatelessWidget {
  const AppShellEntry({super.key});

  @override
  Widget build(BuildContext context) => const _AuthenticatedAppEntry();
}

class _AuthenticatedAppEntry extends StatelessWidget {
  const _AuthenticatedAppEntry();

  @override
  Widget build(BuildContext context) {
    return const _AppShellPlaceholder();
  }
}

// This placeholder is replaced by the application shell through the
// authenticated builder in the next integration step.
class _AppShellPlaceholder extends StatelessWidget {
  const _AppShellPlaceholder();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('تم تسجيل الدخول')),
      );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _loading = false;
  bool _obscure = true;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      if (_register) {
        final result = await AuthService.instance.signUp(
          email: _email.text,
          password: _password.text,
          displayName: _name.text,
        );
        if (!mounted) return;
        setState(() {
          _message = result.session == null
              ? 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيده ثم سجّل الدخول.'
              : 'تم إنشاء الحساب بنجاح.';
          _messageIsError = false;
          _register = false;
        });
      } else {
        await AuthService.instance.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'تعذر إكمال العملية. تحقق من اتصال الإنترنت وحاول مجدداً.';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _message = 'اكتب بريدك الإلكتروني أولاً لإرسال رابط الاستعادة.';
        _messageIsError = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (mounted) {
        setState(() {
          _message = 'إذا كان البريد مسجلاً، سيصلك رابط استعادة كلمة المرور.';
          _messageIsError = false;
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF68);
    const panel = Color(0xFF16221C);
    return Scaffold(
      backgroundColor: const Color(0xFF0B100D),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 22),
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: gold.withValues(alpha: .55)),
                    ),
                    child: const Icon(Icons.shield_moon_rounded,
                        color: gold, size: 38),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'دِيناتي',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'حسابك، أعمالك، وبياناتك بأمان',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9AA89E)),
                  ),
                  const SizedBox(height: 34),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFF2A3A30)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _register ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _register
                                ? 'أنشئ حسابك للوصول إلى بياناتك من أجهزتك.'
                                : 'أدخل بيانات حسابك للمتابعة إلى دِيناتي.',
                            style: const TextStyle(color: Color(0xFF9AA89E)),
                          ),
                          const SizedBox(height: 22),
                          if (_register) ...[
                            _field(
                              controller: _name,
                              label: 'الاسم',
                              icon: Icons.person_outline,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'اكتب اسمك'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                          ],
                          _field(
                            controller: _email,
                            label: 'البريد الإلكتروني',
                            icon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => (v == null ||
                                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                        .hasMatch(v.trim()))
                                ? 'أدخل بريداً إلكترونياً صحيحاً'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _password,
                            obscureText: _obscure,
                            style: const TextStyle(color: Colors.white),
                            validator: (v) {
                              if (v == null || v.length < 8) {
                                return 'كلمة المرور يجب ألا تقل عن 8 أحرف';
                              }
                              return null;
                            },
                            decoration: _decoration(
                              'كلمة المرور',
                              Icons.lock_outline,
                            ).copyWith(
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: const Color(0xFF9AA89E),
                                ),
                              ),
                            ),
                          ),
                          if (!_register)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: _loading ? null : _resetPassword,
                                child: const Text('نسيت كلمة المرور؟'),
                              ),
                            ),
                          if (_message != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _message!,
                              style: TextStyle(
                                color: _messageIsError
                                    ? const Color(0xFFFF9A91)
                                    : const Color(0xFFB8D9B9),
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _loading ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: const Color(0xFF171B15),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF171B15),
                                    ),
                                  )
                                : Text(
                                    _register ? 'إنشاء الحساب' : 'دخول آمن',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () => setState(() {
                                      _register = !_register;
                                      _message = null;
                                    }),
                            child: Text(
                              _register
                                  ? 'لديك حساب؟ سجّل الدخول'
                                  : 'ليس لديك حساب؟ أنشئ حساباً',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'تُدار كلمات المرور والجلسات عبر مزوّد مصادقة آمن، ولا تُحفظ كلمات المرور داخل التطبيق.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF718078),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: _decoration(label, icon),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF9AA89E)),
      prefixIcon: Icon(icon, color: const Color(0xFFD4AF68)),
      filled: true,
      fillColor: const Color(0xFF0E1711),
      errorStyle: const TextStyle(color: Color(0xFFFF9A91)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF314237)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD4AF68)),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

class _BackendSetupPage extends StatelessWidget {
  const _BackendSetupPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B100D),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.cloud_off_rounded,
                    color: Color(0xFFD4AF68), size: 54),
                SizedBox(height: 20),
                Text(
                  'دِيناتي يحتاج إلى إعداد الخادم',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'لم يتم ربط مشروع المصادقة بعد. أضف SUPABASE_URL وSUPABASE_ANON_KEY عند البناء لتفعيل الحسابات. لن نسمح بتجاوز تسجيل الدخول أو فتح بيانات محلية دون ربط حساب.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF9AA89E),
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
