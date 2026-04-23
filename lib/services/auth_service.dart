import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Future<User?> register(String name, String email, String password) async {
    var userCred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);

    await _firestore.collection('users').doc(userCred.user!.uid).set({
      'name': name,
      'email': email,
      'createdAt': DateTime.now(),
    });

    return userCred.user;
  }

  Future<User?> login(String email, String password) async {
    var userCred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    return userCred.user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}