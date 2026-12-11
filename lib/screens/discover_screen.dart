import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/backend.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<List<AppUser>> _people;
  bool _sending = false;

  @override
  void initState() { super.initState(); _people = Backend.discover(); }

  void _reload() => setState(() => _people = Backend.discover());

  Future<void> _like(AppUser person) async {
    setState(() => _sending = true);
    try {
      await Backend.like(person.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال الإعجاب ❤️ إذا أعجب بك الطرف الآخر سيحدث Match!')),
        );
        _reload();
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر إرسال الإعجاب. تأكد من إعداد وظائف Firebase.')),
      );
    } finally { if (mounted) setState(() => _sending = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LOVE MATCH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5))),
      body: FutureBuilder<List<AppUser>>(
        future: _people,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return _empty('حدث خطأ أثناء تحميل الأشخاص.');
          final people = snap.data ?? [];
          if (people.isEmpty) return _empty('لا توجد اقتراحات حالياً. حاول لاحقاً.');
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: people.length,
            itemBuilder: (context, i) {
              final p = people[i];
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 38)),
                    const SizedBox(height: 12),
                    Text('${p.displayName}, ${p.age}', style: Theme.of(context).textTheme.titleLarge),
                    Text(p.city, style: const TextStyle(color: Colors.white60)),
                    if (p.bio.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(p.bio)),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, child: FilledButton.icon(
                      onPressed: _sending ? null : () => _like(p),
                      icon: const Icon(Icons.favorite),
                      label: const Text('إعجاب'),
                    )),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _empty(String message) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [const Icon(Icons.people_outline, size: 54, color: Colors.white38),
        const SizedBox(height: 12), Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12), OutlinedButton(onPressed: _reload, child: const Text('إعادة المحاولة'))],
    )),
  );
}
