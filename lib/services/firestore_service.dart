import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Send Message
  Future<void> sendMessage(String uid, String message, String sender) async {
    await _firestore.collection('chats').add({
      'uid': uid,
      'message': message,
      'sender': sender,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 🔹 Get Messages (Realtime)
  Stream<QuerySnapshot> getMessages(String uid) {
    return _firestore
        .collection('chats')
        .where('uid', isEqualTo: uid)
        .orderBy('timestamp', descending: false)
        .snapshots();
  }
}