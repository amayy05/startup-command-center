import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final allTasks = provider.tasks;
    final shippedTasks = allTasks.where((t) => t.status == 'Shipped').toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatsRow(shippedTasks.length, provider.streak),
          const SizedBox(height: 24),
          _buildVelocityChart(shippedTasks),
          const SizedBox(height: 24),
          _buildLabelsChart(shippedTasks),
          const SizedBox(height: 100), // padding for bottom nav
        ],
      ),
    );
  }

  Widget _buildStatsRow(int totalShipped, int streak) {
    return Row(
      children: [
        Expanded(
          child: _statCard('Tasks Shipped', totalShipped.toString(), Icons.rocket_launch, Colors.greenAccent),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _statCard('Current Streak', '$streak Days', Icons.local_fire_department, Colors.orangeAccent),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262626)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontFamily: 'monospace')),
        ],
      ),
    );
  }

  Widget _buildVelocityChart(List<Task> shippedTasks) {
    // Group tasks shipped in the last 7 days
    final now = DateTime.now();
    final List<int> dailyCounts = List.filled(7, 0);
    final List<String> days = [];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      days.add(DateFormat('E').format(date)); // Mon, Tue, etc.
      
      dailyCounts[6 - i] = shippedTasks.where((t) {
        if (t.shippedAt == null) return false;
        return t.shippedAt!.year == date.year && t.shippedAt!.month == date.month && t.shippedAt!.day == date.day;
      }).length;
    }

    double maxY = dailyCounts.reduce((a, b) => a > b ? a : b).toDouble();
    if (maxY == 0) maxY = 5;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262626)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Velocity (Last 7 Days)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY + 1,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(days[value.toInt()], style: const TextStyle(color: Colors.grey, fontSize: 10, fontFamily: 'monospace')),
                      ),
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(color: const Color(0xFF262626), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: dailyCounts[index].toDouble(),
                        color: Colors.blueAccent,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      )
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelsChart(List<Task> shippedTasks) {
    Map<String, int> labelCounts = {};
    for (var task in shippedTasks) {
      if (task.labels.isEmpty) {
        labelCounts['Unlabeled'] = (labelCounts['Unlabeled'] ?? 0) + 1;
      }
      for (var label in task.labels) {
        labelCounts[label] = (labelCounts[label] ?? 0) + 1;
      }
    }

    if (labelCounts.isEmpty) return const SizedBox();

    final colors = [Colors.blueAccent, Colors.pinkAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent];
    int colorIndex = 0;

    List<PieChartSectionData> sections = [];
    labelCounts.forEach((label, count) {
      sections.add(
        PieChartSectionData(
          color: colors[colorIndex % colors.length],
          value: count.toDouble(),
          title: '$label\n$count',
          radius: 60,
          titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
      colorIndex++;
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF262626)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Focus Areas (Shipped by Tag)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: sections,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
