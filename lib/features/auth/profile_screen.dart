import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final city = _city.text.trim();
    if (name.isEmpty || city.isEmpty) return;
    setState(() => _saving = true);
    final profile = Hive.box<String>('profile');
    await profile.put('name', name);
    await profile.put('city', city);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Your details', 'آپ کی معلومات'))),
      body: FarmList(
        children: [
          FarmHeading(
            tr(context, 'Set up your profile', 'اپنا تعارف درج کریں'),
            detail: tr(
              context,
              'Enter your name and city.',
              'اپنا نام اور شہر درج کریں۔',
            ),
          ),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: tr(context, 'Name', 'نام')),
          ),
          TextField(
            controller: _city,
            decoration: InputDecoration(labelText: tr(context, 'City', 'شہر')),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
              tr(context, 'Save and continue', 'محفوظ کریں اور آگے بڑھیں'),
            ),
          ),
        ],
      ),
    );
  }
}
