import 'package:flutter/material.dart';
import '../services/backend.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Backend.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 44)),
          const SizedBox(height: 14),
          Text(user?.email ?? '', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 24),
          const Text('إدارة الملف الشخصي والصور وإعدادات الخصوصية ستُستكمل في المرحلة التالية.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async { await Backend.signOut(); },
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
          ),
        ]),
      )),
    );
  }
}
