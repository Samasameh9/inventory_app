import 'package:flutter/material.dart';

import '../data/database_helper.dart';

/// Main screen 4: simple numbers about the inventory
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final db = DatabaseHelper.instance;
  Map<String, num> summary = {'total': 0, 'low': 0, 'value': 0};
  List<Map<String, Object?>> categoryCounts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final result = await db.getSummary();
    final counts = await db.getCategoryCounts();
    if (!mounted) return;
    setState(() {
      summary = result;
      categoryCounts = counts;
      loading = false;
    });
  }

  Widget buildCard(IconData icon, String label, String value, {Color? color}) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        trailing: Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Summary')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                buildCard(Icons.inventory_2, 'Total products',
                    '${summary['total']}'),
                buildCard(Icons.warning_amber, 'Low stock products',
                    '${summary['low']}',
                    color: Colors.red),
                buildCard(Icons.attach_money, 'Total stock value',
                    summary['value']!.toDouble().toStringAsFixed(2)),
                const SizedBox(height: 16),
                const Text('Products per category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (categoryCounts.isEmpty)
                  const Text('No categories yet')
                else
                  ...categoryCounts.map(
                    (row) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.category),
                        title: Text('${row['name']}'),
                        trailing: Text(
                          '${row['count']}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
