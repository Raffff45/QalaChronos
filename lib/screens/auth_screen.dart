import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_theme.dart';
import '../state/app_scope.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.register = false, this.requiredAccess = false, this.onSignedIn});
  final bool register;
  final bool requiredAccess;
  final VoidCallback? onSignedIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  late bool _register;
  bool _busy = false;
  bool _hidden = true;
  String? _notice;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _register = widget.register;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppScope.read(context).t;
    final auth = Supabase.instance.client.auth;
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _notice = null; _error = false; });
    try {
      final AuthResponse result;
      if (_register) {
        result = await auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {'display_name': _name.text.trim()},
        );
      } else {
        result = await auth.signInWithPassword(
          email: _email.text.trim(), password: _password.text,
        );
      }
      if (!mounted) return;
      if (result.session != null) {
        if (widget.requiredAccess) {
          widget.onSignedIn?.call();
        } else {
          Navigator.of(context).pop();
        }
        return;
      }
      setState(() {
        _error = true;
        _password.clear();
        _notice = t(
          'Сессия не создана. Проверьте, отключено ли Confirm email в Supabase, затем попробуйте войти.',
          'Сессия ашылмады. Supabase жүйесінде Confirm email өшірілгенін тексеріп, кіріп көріңіз.',
          'No session was created. Check that Confirm email is disabled in Supabase, then try signing in.',
        );
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      final code = e.code;
      setState(() {
        _error = true;
        _notice = switch (code) {
          'invalid_credentials' => t('Неверная почта или пароль.', 'Пошта немесе құпиясөз қате.', 'Incorrect email or password.'),
          'email_not_confirmed' => t('Почта не подтверждена. Проверьте настройки Supabase или используйте новый аккаунт.', 'Пошта расталмаған. Supabase баптауларын тексеріңіз немесе жаңа аккаунт қолданыңыз.', 'Email is unconfirmed. Check Supabase settings or use a new account.'),
          'user_already_exists' || 'email_exists' => t('Аккаунт уже существует. Нажмите «Войти».', 'Аккаунт бар. «Кіру» түймесін басыңыз.', 'Account already exists. Choose Sign in.'),
          'weak_password' => t('Выберите более надёжный пароль.', 'Күрделірек құпиясөз таңдаңыз.', 'Choose a stronger password.'),
          'over_email_send_rate_limit' || 'over_request_rate_limit' => t('Слишком много запросов. Попробуйте позже.', 'Сұрау тым көп. Кейін қайталаңыз.', 'Too many requests. Try again later.'),
          _ => t('Не удалось выполнить запрос. Проверьте данные и настройки Supabase.', 'Сұрау орындалмады. Деректер мен Supabase баптауларын тексеріңіз.', 'Request failed. Check your details and Supabase settings.'),
        };
      });
      debugPrint('Auth error code: $code');
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = true; _notice = t('Ошибка соединения. Попробуйте ещё раз.', 'Байланыс қатесі. Қайта көріңіз.', 'Connection failed. Try again.'); });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    final title = _register ? t('Регистрация', 'Тіркелу', 'Create account') : t('Вход', 'Кіру', 'Sign in');
    return Scaffold(
      appBar: widget.requiredAccess ? null : AppBar(title: Text(title)),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.85), radius: 1.35,
            colors: [Color(0xFF284B3D), darkBg, Color(0xFF0B1512)],
          ),
        ),
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                decoration: BoxDecoration(
                  color: darkBg.withOpacity(0.82),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: gold.withOpacity(0.32)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.22), blurRadius: 32, offset: const Offset(0, 12))],
                ),
                child: Form(
                key: _form,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFF36584A), panelBg]),
                      border: Border.all(color: gold.withOpacity(0.7)),
                      boxShadow: [BoxShadow(color: gold.withOpacity(0.15), blurRadius: 24)],
                    ),
                    child: const Icon(Icons.account_balance_outlined, size: 44, color: gold),
                  )),
                  const SizedBox(height: 12),
                  const Text('QalaChronos', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, color: gold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(t('Откройте город по-новому', 'Қаланы жаңаша ашыңыз', 'Discover the city anew'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 26),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(title, key: ValueKey(_register), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 22),
                  if (_register) ...[
                    TextFormField(controller: _name, enabled: !_busy, maxLength: 50,
                      decoration: InputDecoration(labelText: t('Имя (необязательно)', 'Аты (міндетті емес)', 'Name (optional)'), prefixIcon: const Icon(Icons.person_outline), border: const OutlineInputBorder())),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(controller: _email, enabled: !_busy, keyboardType: TextInputType.emailAddress, autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(labelText: t('Электронная почта', 'Электрондық пошта', 'Email'), prefixIcon: const Icon(Icons.mail_outline), border: const OutlineInputBorder()),
                    validator: (v) => (v == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())) ? t('Введите корректную почту', 'Дұрыс пошта мекенжайын енгізіңіз', 'Enter a valid email') : null),
                  const SizedBox(height: 16),
                  TextFormField(controller: _password, enabled: !_busy, obscureText: _hidden, autocorrect: false, enableSuggestions: false,
                    autofillHints: [_register ? AutofillHints.newPassword : AutofillHints.password],
                    decoration: InputDecoration(labelText: t('Пароль', 'Құпиясөз', 'Password'), prefixIcon: const Icon(Icons.lock_outline), border: const OutlineInputBorder(), suffixIcon: IconButton(onPressed: () => setState(() => _hidden = !_hidden), icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                    validator: (v) => (v == null || v.isEmpty || (_register && v.length < 8)) ? t('Введите пароль (при регистрации от 8 символов)', 'Құпиясөз енгізіңіз (тіркелу үшін кемінде 8 таңба)', 'Enter a password (at least 8 characters to register)') : null,
                    onFieldSubmitted: (_) => _submit()),
                  const SizedBox(height: 20),
                  if (_notice != null) ...[
                    Text(_notice!, style: TextStyle(color: _error ? Theme.of(context).colorScheme.error : gold)),
                    const SizedBox(height: 16),
                  ],
                  FilledButton(onPressed: _busy ? null : _submit, child: Padding(padding: const EdgeInsets.all(12), child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_register ? t('Создать аккаунт', 'Аккаунт ашу', 'Create account') : t('Войти', 'Кіру', 'Sign in')))),
                  TextButton(onPressed: _busy ? null : () => setState(() { _register = !_register; _notice = null; _form.currentState?.reset(); _password.clear(); }), child: Text(_register ? t('Уже есть аккаунт? Войти', 'Аккаунтыңыз бар ма? Кіру', 'Already have an account? Sign in') : t('Нет аккаунта? Зарегистрироваться', 'Аккаунтыңыз жоқ па? Тіркелу', 'No account? Register'))),
                ]),
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
