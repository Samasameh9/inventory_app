import 'package:flutter/material.dart';

import '../data/database_helper.dart';
import '../widgets/common.dart';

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

  Widget stat(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon: icon, color: color),
              const SizedBox(height: 12),
              Text(value,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
              Text(label, style: const TextStyle(color: AppColors.muted)),
            ],
          ),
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
                // Hero: total stock value
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total stock value',
                          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(summary['value']!.toDouble().toStringAsFixed(2),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  stat(Icons.inventory_2_outlined, 'Products', '${summary['total']}',
                      AppColors.primary),
                  const SizedBox(width: 12),
                  stat(Icons.warning_amber_rounded, 'Low stock', '${summary['low']}',
                      AppColors.low),
                ]),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text('Products per category',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                if (categoryCounts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text('No categories yet'),
                  )
                else
                  ...categoryCounts.map(
                    (row) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: const IconBadge(
                              icon: Icons.category_outlined, color: AppColors.primary),
                          title: Text('${row['name']}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Text('${row['count']}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}