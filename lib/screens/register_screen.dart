import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    final auth = AuthService();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: email,
                decoration: const InputDecoration(labelText: "Email")),
            TextField(
                controller: password,
                decoration: const InputDecoration(labelText: "Password")),
            ElevatedButton(
              onPressed: () async {
                await auth.register(
                    name.text, email.text, password.text);
                Navigator.pop(context);
              },
              child: const Text("Register"),
            )
          ],
        ),
      ),
    );
  }
}