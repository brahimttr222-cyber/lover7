import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/backend.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  static Stream<User?> get authStateChanges => Backend.auth.authStateChanges();

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _city = TextEditingController();
  final _bio = TextEditingController();
  DateTime? _birthDate;
  String _gender = 'male';
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _city.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      if (_register) {
        if (_birthDate == null) throw Exception('اختر تاريخ الميلاد أولاً.');
        final age = _age(_birthDate!);
        if (age < 18) throw Exception('هذا التطبيق متاح للبالغين 18+ فقط.');
        if (_gender != 'male' && _gender != 'female') {
          throw Exception('اختر أحد الخيارين للمتابعة.');
        }
        final credential = await Backend.auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final user = AppUser(
          uid: credential.user!.uid,
          displayName: _name.text.trim(),
          gender: _gender,
          birthDate: _birthDate!,
          city: _city.text.trim(),
          bio: _bio.text.trim(),
        );
        await Backend.createProfile(user);
      } else {
        await Backend.auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? 'تعذر تسجيل الدخول.');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  int _age(DateTime date) {
    final now = DateTime.now();
    var age = now.year - date.year;
    if (now.month < date.month || (now.month == date.month && now.day < date.day)) age--;
    return age;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1998),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.favorite, color: Color(0xFFCE79FF), size: 64),
                  const SizedBox(height: 8),
                  const Text('LOVE MATCH', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 6),
                  const Text('Meet • Match • Connect', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60)),
                  const SizedBox(height: 28),
                  if (_register) ...[
                    _field(_name, 'الاسم الظاهر', required: true),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: 'الجنس'),
                      items: const [
                        DropdownMenuItem(value: 'male', child: Text('ذكر')),
                        DropdownMenuItem(value: 'female', child: Text('أنثى')),
                      ],
                      onChanged: (v) => setState(() => _gender = v ?? 'male'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.cake_outlined),
                      label: Text(_birthDate == null
                        ? 'اختر تاريخ الميلاد (18+ فقط)'
                        : '${_birthDate!.year}-${_birthDate!.month}-${_birthDate!.day}'),
                    ),
                    const SizedBox(height: 12),
                    _field(_city, 'المدينة', required: true),
                    const SizedBox(height: 12),
                    _field(_bio, 'نبذة قصيرة (اختياري)', required: false),
                    const SizedBox(height: 12),
                  ],
                  _field(_email, 'البريد الإلكتروني', email: true),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'كلمة المرور'),
                    validator: (v) => (v == null || v.length < 8) ? 'استخدم 8 أحرف على الأقل.' : null,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_register ? 'إنشاء حساب' : 'تسجيل الدخول'),
                  ),
                  TextButton(
                    onPressed: () => setState(() { _register = !_register; _error = null; }),
                    child: Text(_register ? 'لديك حساب؟ تسجيل الدخول' : 'ليس لديك حساب؟ إنشاء حساب'),
                  ),
                  const Text('للبالغين 18 سنة فما فوق فقط.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {bool required = false, bool email = false}) {
    return TextFormField(
      controller: c,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (required && (v == null || v.trim().isEmpty)) return 'هذا الحقل مطلوب.';
        if (email && (v == null || !v.contains('@'))) return 'أدخل بريداً إلكترونياً صحيحاً.';
        return null;
      },
    );
  }
}
