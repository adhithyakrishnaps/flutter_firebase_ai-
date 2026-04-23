import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';
import '../widgets/message_bubble.dart';
import 'profile_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  final firestore = FirestoreService();
  final ai = AIService();
  final user = FirebaseAuth.instance.currentUser!;

  bool isLoading = false;

  void send() async {
    if (controller.text.trim().isEmpty) return;

    final msg = controller.text;
    controller.clear();

    await firestore.sendMessage(user.uid, msg, "user");

    setState(() => isLoading = true);

    try {
      final reply = await ai.sendMessage(msg);
      await firestore.sendMessage(user.uid, reply, "ai");
    } catch (e) {
      await firestore.sendMessage(user.uid, "⚠️ AI Error", "ai");
    }

    setState(() => isLoading = false);

    scrollToBottom();
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Widget buildInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.grey[200],
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: "Type a message...",
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: send,
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Chat"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: firestore.getMessages(user.uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(10),
                  children: docs.map((doc) {
                    return MessageBubble(
                      text: doc['message'],
                      isUser: doc['sender'] == "user",
                      time: (doc['timestamp']?.toDate() ?? DateTime.now()),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text("AI is typing..."),
            ),

          buildInput(),
        ],
      ),
    );
  }
}