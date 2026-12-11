import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/backend.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.matchId, required this.title});
  final String matchId;
  final String title;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() { _text.dispose(); super.dispose(); }

  Future<void> _send() async {
    final value = _text.text.trim();
    if (value.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await Backend.sendMessage(widget.matchId, value);
      _text.clear();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر إرسال الرسالة. تحقق من وجود Match صالح.')),
      );
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _call(String kind) async {
    try {
      await Backend.requestCall(widget.matchId, kind);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلب المكالمة. أضف مزود الاتصال لإكمال المكالمة الحقيقية.')),
      );
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يمكن بدء المكالمة دون Match صالح.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(tooltip: 'مكالمة صوتية', onPressed: () => _call('audio'), icon: const Icon(Icons.call)),
          IconButton(tooltip: 'مكالمة فيديو', onPressed: () => _call('video'), icon: const Icon(Icons.videocam)),
        ],
      ),
      body: Column(children: [
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: Backend.messages(widget.matchId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snap.hasError) return const Center(child: Text('تعذر تحميل الرسائل.'));
            final docs = snap.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('ابدأ المحادثة 👋'));
            return ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(12),
              itemCount: docs.length,
              itemBuilder: (context, i) {
                final m = docs[i].data();
                final mine = m['senderId'] == Backend.auth.currentUser!.uid;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: mine ? const Color(0xFF7040B0) : const Color(0xFF2A2035),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(m['text'] as String? ?? ''),
                  ),
                );
              },
            );
          },
        )),
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            Expanded(child: TextField(controller: _text, decoration: const InputDecoration(hintText: 'اكتب رسالة...'))),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _busy ? null : _send, icon: const Icon(Icons.send)),
          ]),
        )),
      ]),
    );
  }
}
