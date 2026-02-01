import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'providers/auth_provider.dart';

void showAddTrainingDialog(BuildContext context, int? studentId) {
  final titleC = TextEditingController();
  final distC = TextEditingController();
  final paceC = TextEditingController();
  
  // Zmienne stanu dla dialogu
  String recurrence = 'NONE';
  String count = '1';
  DateTime selectedDate = DateTime.now(); // Domyślnie dzisiaj

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text("Dodaj Trening"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- WYBÓR DATY ---
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null && picked != selectedDate) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.blue),
                    const SizedBox(width: 10),
                    Text(
                      "Data: ${DateFormat('yyyy-MM-dd').format(selectedDate)}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    const Text("Zmień", style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ),
              const Divider(height: 20, thickness: 1),
              // ---------------------------

              TextField(controller: titleC, decoration: const InputDecoration(labelText: "Tytuł")),
              
              Row(
                children: [
                  Expanded(child: TextField(controller: distC, decoration: const InputDecoration(labelText: "Dystans (km)"), keyboardType: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: paceC, decoration: const InputDecoration(labelText: "Tempo (np. 5:30)"))),
                ],
              ),
              
              const SizedBox(height: 15),
              const Text("Cykliczność:", style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                isExpanded: true,
                value: recurrence,
                items: const [
                  DropdownMenuItem(value: 'NONE', child: Text("Jednorazowo")),
                  DropdownMenuItem(value: 'DAILY', child: Text("Codziennie")),
                  DropdownMenuItem(value: 'WEEKLY', child: Text("Co tydzień")),
                  DropdownMenuItem(value: 'MONTHLY', child: Text("Co miesiąc")),
                ],
                onChanged: (v) => setState(() => recurrence = v!),
              ),
              
              if (recurrence != 'NONE')
                TextField(
                    onChanged: (v) => count = v,
                    decoration: const InputDecoration(labelText: "Ile razy powtórzyć?"),
                    keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Anuluj"),
          ),
          ElevatedButton(
            onPressed: () async {
              await Provider.of<AuthProvider>(context, listen: false)
                  .addTraining({
                'runner_id': studentId,
                //WYSYŁAM WYBRANĄ DATĘ:
                'date': DateFormat('yyyy-MM-dd').format(selectedDate),
                'title': titleC.text,
                'distance_km': double.tryParse(distC.text) ?? 5.0,
                'pace': paceC.text,
                'recurrence': recurrence,
                'recurrence_count': count
              });
              if (context.mounted) Navigator.pop(ctx);
            },
            child: const Text("Zapisz"),
          )
        ],
      ),
    ),
  );
}