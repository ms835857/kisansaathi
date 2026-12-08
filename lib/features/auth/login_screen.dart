import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import 'profile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  int _requestAttempt = 0;
  String? _verificationId;
  String? _errorEn;
  String? _errorUr;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _error(String en, String ur) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _errorEn = en;
      _errorUr = ur;
    });
  }

  Future<void> _signedIn(PhoneAuthCredential credential) async {
    try {
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!mounted) return;
      final profile = Hive.box<String>('profile');
      if (profile.get('name') == null || profile.get('city') == null) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()));
      } else {
        Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
      }
    } on FirebaseAuthException {
      _error('Invalid or expired code. Try again.',
          'غلط یا ختم شدہ کوڈ۔ دوبارہ کوشش کریں۔');
    }
  }

  Future<void> _requestCode() async {
    final number = _phone.text.trim().replaceAll(' ', '');
    if (!RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(number)) {
      _error('Enter a full number with country code, such as +923001234567.',
          'ملکی کوڈ کے ساتھ مکمل نمبر درج کریں، جیسے +923001234567۔');
      return;
    }
    setState(() {
      _busy = true;
      _verificationId = null;
      _errorEn = null;
    });
    final attempt = ++_requestAttempt;
    // A missing network callback should not leave the button spinning forever.
    Future.delayed(const Duration(seconds: 45), () {
      if (mounted && attempt == _requestAttempt && _busy &&
          _verificationId == null) {
        _error('Verification timed out. Check internet and try again.',
            'تصدیق کا وقت ختم ہوا۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔');
      }
    });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: number,
        verificationCompleted: (credential) => _signedIn(credential),
        verificationFailed: (error) {
          debugPrint('Phone verification failed: ${error.code}');
          _error('Could not request a code. Check the number and Firebase setup.',
              'کوڈ کی درخواست ناکام ہوئی۔ نمبر اور Firebase سیٹ اپ چیک کریں۔');
        },
        codeSent: (verificationId, _) {
          if (!mounted) return;
          setState(() {
            _busy = false;
            // Pair this request with the code entered below.
            _verificationId = verificationId;
          });
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } catch (_) {
      _error('Could not request a code. Try again.',
          'کوڈ کی درخواست ناکام ہوئی۔ دوبارہ کوشش کریں۔');
    }
  }

  Future<void> _confirmCode() async {
    final code = _code.text.trim();
    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      _error('Enter the six-digit code.', 'چھ ہندسوں والا کوڈ درج کریں۔');
      return;
    }
    setState(() {
      _busy = true;
      _errorEn = null;
    });
    final credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!, smsCode: code,
    );
    await _signedIn(credential);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Login', 'لاگ ان'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr(context, 'Enter your phone number', 'اپنا فون نمبر درج کریں')),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: tr(context, 'Phone number', 'فون نمبر'),
              hintText: tr(context, '+92 300 1234567', '+92 300 1234567'),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _busy ? null : _requestCode,
            child: Text(tr(context, 'Request code', 'کوڈ حاصل کریں')),
          ),
          if (_verificationId != null) ...[
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr(context, 'Six-digit code', 'چھ ہندسوں والا کوڈ'),
              ),
            ),
            ElevatedButton(
              onPressed: _busy ? null : _confirmCode,
              child: Text(tr(context, 'Sign in', 'سائن اِن کریں')),
            ),
          ],
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (_errorEn != null) Text(tr(context, _errorEn!, _errorUr!)),
        ],
      ),
    );
  }
}
