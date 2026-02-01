import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _u = TextEditingController();
  final _p = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.run_circle, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              TextField(
                  controller: _u,
                  decoration: const InputDecoration(labelText: "Login")),
              TextField(
                  controller: _p,
                  decoration: const InputDecoration(labelText: "Hasło"),
                  obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!await Provider.of<AuthProvider>(context, listen: false)
                      .login(_u.text, _p.text)) {
                    
                    if (!mounted) return;

                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text("Błąd logowania")));
                  }
                },
                child: const Text("Zaloguj"),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const RegisterScreen())),
                child: const Text("Rejestracja"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _u = TextEditingController();
  final _p = TextEditingController();
  final _e = TextEditingController();
  String _r = 'RUNNER';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rejestracja")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
                controller: _u,
                decoration: const InputDecoration(labelText: "User")),
            TextField(
                controller: _e,
                decoration: const InputDecoration(labelText: "Email")),
            TextField(
                controller: _p,
                decoration: const InputDecoration(labelText: "Pass"),
                obscureText: true),
            const SizedBox(height: 20),
            DropdownButton<String>(
              value: _r,
              items: const [
                DropdownMenuItem(value: 'RUNNER', child: Text("Biegacz")),
                DropdownMenuItem(value: 'COACH', child: Text("Trener")),
              ],
              onChanged: (v) => setState(() => _r = v!),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                String res = await Provider.of<AuthProvider>(context,
                        listen: false)
                    .register(_u.text, _e.text, _p.text, _r);
                
                if (!mounted) return;

                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(res)));
                if (res == "OK") Navigator.pop(context);
              },
              child: const Text("Zarejestruj"),
            )
          ],
        ),
      ),
    );
  }
}