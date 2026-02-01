import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';

class CalendarView extends StatefulWidget {
  final int? userId; // Jeśli null -> ładuje dla "mnie"
  final bool readOnly; // Czy tylko do odczytu (np. trener patrzy na ucznia)
  
  const CalendarView({super.key, this.userId, this.readOnly = false});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  List _trainings = [];
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await Provider.of<AuthProvider>(context, listen: false)
        .getTrainings(userId: widget.userId);
    if (mounted) setState(() => _trainings = t);
  }

  List _getEvents(DateTime day) {
    String d = DateFormat('yyyy-MM-dd').format(day);
    return _trainings.where((t) => t['date'] == d).toList();
  }

  // Funkcja potwierdzenia usunięcia
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Usuń trening"),
        content: const Text("Czy na pewno chcesz usunąć tę aktywność?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Anuluj")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Zamknij dialog
              final success = await Provider.of<AuthProvider>(context, listen: false).deleteTraining(id);
              
              if (!mounted) return;

              if (success) {
                _load(); // Odśwież kalendarz
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Usunięto aktywność"))
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Błąd usuwania"))
                );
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
    final auth = Provider.of<AuthProvider>(context);
    final events = _getEvents(_selected ?? _focused);

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2024),
          lastDay: DateTime(2030),
          focusedDay: _focused,
          selectedDayPredicate: (day) => isSameDay(_selected, day),
          onDaySelected: (s, f) => setState(() { _selected = s; _focused = f; }),
          eventLoader: _getEvents,
          
          // --- STYLIZACJA ---
          calendarStyle: const CalendarStyle(
            markerDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            todayDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle), 
            selectedDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false, // UKRYWA PRZYCISK "2 weeks"
            titleCentered: true,        // Centruje "January 2026"
          ),
          // -------------------------------------
        ),
        const Divider(),
        Expanded(
          child: events.isEmpty 
          ? const Center(child: Text("Brak treningów tego dnia"))
          : ListView.builder(
              itemCount: events.length,
              itemBuilder: (ctx, i) {
                final t = events[i];
                bool isDone = t['status'] == 'DONE';
                
                return Card(
                  child: ListTile(
                    leading: Icon(isDone ? Icons.check_circle : Icons.run_circle, color: isDone ? Colors.green : Colors.grey),
                    title: Text("${t['title']} (${t['distance_km']} km)"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (t['runner_name'] != null && t['runner_name'] != auth.username)
                           Text("Uczeń: ${t['runner_name']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                        Text("Tempo: ${t['pace']} | ${t['description']}"),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!widget.readOnly && !isDone)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              minimumSize: const Size(60, 36)
                            ),
                            onPressed: () async {
                              await auth.completeTraining(t['id']);
                              _load();
                            },
                            child: const Text("Zalicz"),
                          ),
                        
                        if (isDone)
                          const Icon(Icons.check, color: Colors.green),
                        
                        const SizedBox(width: 8),

                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _confirmDelete(t['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        )
      ],
    );
  }
}