import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/calendar_view.dart';
import 'settings_screen.dart';
import '../utils.dart';

class CoachHomeScreen extends StatefulWidget {
  const CoachHomeScreen({super.key});
  @override
  State<CoachHomeScreen> createState() => _CoachHomeScreenState();
}

class _CoachHomeScreenState extends State<CoachHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Panel Trenera"),
          backgroundColor: Colors.green,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            )
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "Mój Plan"),
              Tab(text: "Podopieczni"),
              Tab(text: "Baza Biegaczy"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Scaffold(
              body: const CalendarView(),
              floatingActionButton: FloatingActionButton(
                backgroundColor: Colors.green,
                child: const Icon(Icons.add),
                onPressed: () => showAddTrainingDialog(context, null),
              ),
            ),
            const MyStudentsView(),
            const AllRunnersView(),
          ],
        ),
      ),
    );
  }
}

class MyStudentsView extends StatefulWidget {
  const MyStudentsView({super.key});
  @override
  State<MyStudentsView> createState() => _MyStudentsViewState();
}

class _MyStudentsViewState extends State<MyStudentsView> {
  List _students = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Provider.of<AuthProvider>(context, listen: false).getMyStudents();
    if (mounted) setState(() => _students = s);
  }
  
  void _confirmDelete(Map student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Usuń podopiecznego"),
        content: Text("Czy na pewno chcesz usunąć ${student['username']} ze swojej listy?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Anuluj")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await Provider.of<AuthProvider>(context, listen: false).removeStudent(student['id']);
              
              if (!mounted) return;

              if (success) {
                _load();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Usunięto")));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Błąd usuwania")));
              }
            },
            child: const Text("Usuń", style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _students.length,
      itemBuilder: (ctx, i) {
        final s = _students[i];
        return Card(
          child: ListTile(
            title: Text(s['username']),
            subtitle: Text("Punkty: ${s['total_points']}"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StudentDetailScreen(student: s),
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(s),
            ),
          ),
        );
      },
    );
  }
}

class AllRunnersView extends StatefulWidget {
  const AllRunnersView({super.key});
  @override
  State<AllRunnersView> createState() => _AllRunnersViewState();
}

class _AllRunnersViewState extends State<AllRunnersView> {
  List _runners = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Provider.of<AuthProvider>(context, listen: false).getAllRunners();
    if (mounted) setState(() => _runners = r);
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _runners.length,
      itemBuilder: (ctx, i) {
        final s = _runners[i];
        return Card(
          child: ListTile(
            title: Text(s['username']),
            subtitle: Text(s['coach_name'] != null ? "Ma trenera: ${s['coach_name']}" : "Wolny"),
            trailing: ElevatedButton(
              onPressed: () async {
                await Provider.of<AuthProvider>(context, listen: false).assignStudent(s['id']);
                
                if (!mounted) return; 

                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dodano studenta")));
                _load();
              },
              child: const Text("Dodaj"),
            ),
          ),
        );
      },
    );
  }
}

class StudentDetailScreen extends StatelessWidget {
  final Map student;
  const StudentDetailScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(student['username'])),
      body: Column(children: [
        Expanded(
          child: CalendarView(userId: student['id'], readOnly: true),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => showAddTrainingDialog(context, student['id']),
      ),
    );
  }
}