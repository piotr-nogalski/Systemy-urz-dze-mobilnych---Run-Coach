import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameC = TextEditingController();
  final _surnameC = TextEditingController();
  final _emailC = TextEditingController();
  
  final _oldPassC = TextEditingController();
  final _newPassC = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameC.text = auth.firstName;
    _surnameC.text = auth.lastName;
    _emailC.text = auth.email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ustawienia Konta")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("Edytuj dane osobowe", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          TextField(controller: _nameC, decoration: const InputDecoration(labelText: 'Imię', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _surnameC, decoration: const InputDecoration(labelText: 'Nazwisko', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _emailC, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              final success = await Provider.of<AuthProvider>(context, listen: false)
                  .updateProfile(_nameC.text, _surnameC.text, _emailC.text);
              
              if (!mounted) return; 

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(success ? "Dane zapisane" : "Błąd zapisu"))
              );
            },
            child: const Text("Zapisz zmiany"),
          ),
          
          const Divider(height: 40, thickness: 2),
          
          const Text("Zmiana hasła", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          TextField(controller: _oldPassC, decoration: const InputDecoration(labelText: 'Stare hasło', border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 10),
          TextField(controller: _newPassC, decoration: const InputDecoration(labelText: 'Nowe hasło', border: OutlineInputBorder()), obscureText: true),
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              bool ok = await Provider.of<AuthProvider>(context, listen: false)
                  .changePassword(_oldPassC.text, _newPassC.text);

              if (!mounted) return; 

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ok ? "Hasło zmienione pomyślnie" : "Błąd: Sprawdź stare hasło"))
              );
              if (ok) {
                 _oldPassC.clear();
                 _newPassC.clear();
              }
            },
            child: const Text("Zmień hasło", style: TextStyle(color: Colors.white)),
          ),
          
          const Divider(height: 40, thickness: 2),
          
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.all(15)),
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text("Wyloguj się", style: TextStyle(color: Colors.white, fontSize: 16)),
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false).logout();
              if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
            },
          )
        ],
      ),
    );
  }
}