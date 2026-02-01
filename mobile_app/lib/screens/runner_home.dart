import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../widgets/calendar_view.dart';
import 'settings_screen.dart';
import '../utils.dart';

class RunnerHomeScreen extends StatelessWidget {
  const RunnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Biegacz: ${auth.points} pkt"),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
            )
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.calendar_month), text: "Kalendarz"),
              Tab(icon: Icon(Icons.bar_chart), text: "Statystyki"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const CalendarView(),
            const RunnerStatsView(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () => showAddTrainingDialog(context, null),
        ),
      ),
    );
  }
}

class RunnerStatsView extends StatefulWidget {
  const RunnerStatsView({super.key});
  @override
  State<RunnerStatsView> createState() => _RSVState();
}

class _RSVState extends State<RunnerStatsView> {
  Map _s = {};

  @override
  void initState() {
    super.initState();
    _l();
  }

  void _l() async {
    final s =
        await Provider.of<AuthProvider>(context, listen: false).getStats();
    if (mounted) setState(() => _s = s);
  }

  @override
  Widget build(BuildContext context) {
    final cd = _s['chart_data'] as List? ?? [];
    double totalKm = _s['total_km'] ?? 0.0;

    List<FlSpot> spots = [];
    double currentSum = 0.0;
    
    for (int i = 0; i < cd.length; i++) {
      double dailyKm = (cd[i]['km'] as num).toDouble();
      currentSum += dailyKm;
      spots.add(FlSpot(i.toDouble(), currentSum));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            color: Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Text("Całkowity Dystans", style: TextStyle(fontSize: 14)),
                  Text("${totalKm.toStringAsFixed(1)} km",
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: spots.isEmpty
                ? const Center(child: Text("Brak danych do wykresu"))
                : LineChart(
                    LineChartData(
                      minY: 0,
                      gridData: const FlGridData(
                          show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              int index = value.toInt();
                              if (index >= 0 && index < cd.length) {
                                String dateStr = cd[index]['date'];
                                DateTime date = DateTime.parse(dateStr);
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    "${date.day}/${date.month}",
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              }
                              return const Text("");
                            },
                            interval: 1,
                          ),
                        ),
                      ),
                      
                      borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.3))),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: false,
                          color: Colors.orange,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          
                          belowBarData: BarAreaData(
                              show: true,
                              color: Colors.orange.withValues(alpha: 0.2)),
                        )
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}