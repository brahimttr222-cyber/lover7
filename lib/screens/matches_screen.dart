import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/backend.dart';
import 'chat_screen.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مطابقاتي ❤️')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: Backend.matches(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return const Center(child: Text('تعذر تحميل المطابقات.'));
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('لا توجد مطابقات بعد. أرسل إعجاباً!'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i];
              final data = d.data();
              final members = List<String>.from(data['memberIds'] ?? []);
              final other = members.firstWhere((id) => id != Backend.auth.currentUser!.uid, orElse: () => '');
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.favorite)),
                title: Text(data['displayNames']?[other] ?? 'Match'),
                subtitle: const Text('ابدأ المحادثة'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ChatScreen(matchId: d.id, title: data['displayNames']?[other] ?? 'Match'),
                )),
              );
            },
          );
        },
      ),
    );
  }
}
