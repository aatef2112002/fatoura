import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'repo.dart';

class BusinessSettings {
  final String name;
  final String vatNumber;
  final String phone;
  final String address;
  const BusinessSettings({
    this.name = '',
    this.vatNumber = '',
    this.phone = '',
    this.address = '',
  });
  factory BusinessSettings.fromMap(Map<String, dynamic> m) =>
      BusinessSettings(
        name: (m['name'] ?? '') as String,
        vatNumber: (m['vatNumber'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        address: (m['address'] ?? '') as String,
      );
  Map<String, dynamic> toMap() => {
        'name': name,
        'vatNumber': vatNumber,
        'phone': phone,
        'address': address,
      };
}

final settingsProvider = StreamProvider<BusinessSettings>((ref) {
  final db = ref.watch(dbProvider);
  return FirebaseAuth.instance.authStateChanges().asyncExpand((user) {
    if (user == null) return Stream.value(const BusinessSettings());
    return db.collection('fatoura_users').doc(user.uid).snapshots().map((d) =>
        d.exists
            ? BusinessSettings.fromMap(d.data()!)
            : const BusinessSettings());
  });
});

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _name = TextEditingController();
  final _vat = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _vat.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    setState(() => _saving = true);
    await ref.read(dbProvider).collection('fatoura_users').doc(uid).set(
          BusinessSettings(
            name: _name.text.trim(),
            vatNumber: _vat.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
          ).toMap(),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) Navigator.pop(context);
  }
   @override
  Widget build(BuildContext context) {
    final async = ref.watch(settingsProvider);
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('بيانات النشاط')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (s) {
          if (!_loaded) {
            _name.text = s.name;
            _vat.text = s.vatNumber;
            _phone.text = s.phone;
            _address.text = s.address;
            _loaded = true;
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(email,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: const Text('الحساب الحالي'),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'اسم النشاط'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _vat,
                decoration:
                    const InputDecoration(labelText: 'رقم التسجيل الضريبي'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'التليفون'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'العنوان'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'بيحفظ...' : 'حفظ'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _logout,
                child: const Text('تسجيل خروج'),
              ),
            ],
          );
        },
      ),
    );
  }
}

