import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/quick_add_bar.dart';
import 'analytics_screen.dart';

class CommandCenterScreen extends StatefulWidget {
  const CommandCenterScreen({super.key});

  @override
  State<CommandCenterScreen> createState() => _CommandCenterScreenState();
}

class _CommandCenterScreenState extends State<CommandCenterScreen> with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late TabController _tabController;
  int _bottomNavIndex = 0;

  final List<String> _sprints = ['This Week', 'Next Week', 'Someday'];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    _tabController = TabController(length: _sprints.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        HapticFeedback.selectionClick();
        context.read<TaskProvider>().setSprint(_sprints[_tabController.index]);
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _showQuickAddSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const QuickAddSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    Widget getBody() {
      if (_bottomNavIndex == 0) return _buildBoardView(provider);
      if (_bottomNavIndex == 1) return _buildArchiveView(provider);
      return const AnalyticsScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: _buildAppBar(provider),
      body: Stack(
        children: [
          getBody(),
          
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.greenAccent, Colors.blueAccent, Colors.pinkAccent, Colors.orangeAccent],
            ),
          ),
        ],
      ),
      floatingActionButton: _bottomNavIndex == 2 ? null : FloatingActionButton(
        onPressed: _showQuickAddSheet,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 8,
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF141414),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey.shade700,
        currentIndex: _bottomNavIndex,
        onTap: (index) {
          HapticFeedback.selectionClick();
          setState(() => _bottomNavIndex = index);
          if (index == 0) {
            provider.setSprint(_sprints[_tabController.index]);
          } else {
            provider.setSprint('Archive');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Board'),
          BottomNavigationBarItem(icon: Icon(Icons.archive_rounded), label: 'Archive'),
          BottomNavigationBarItem(icon: Icon(Icons.insights_rounded), label: 'Insights'),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(TaskProvider provider) {
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());
    
    return AppBar(
      backgroundColor: const Color(0xFF141414),
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('YC', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'monospace', fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Command Center', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              Text(today, style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: Colors.grey)),
            ],
          ),
        ],
      ),
      actions: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: provider.streak > 0 ? Colors.orange.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: provider.streak > 0 ? Colors.orange.withOpacity(0.3) : Colors.transparent)
            ),
            child: Row(
              children: [
                Icon(Icons.local_fire_department, color: provider.streak > 0 ? Colors.orange : Colors.grey, size: 16),
                const SizedBox(width: 4),
                Text('${provider.streak}', style: TextStyle(fontSize: 14, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: provider.streak > 0 ? Colors.orange : Colors.grey)),
              ],
            ),
          ),
        ),
      ],
      bottom: _bottomNavIndex == 0 ? TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey.shade600,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        tabs: _sprints.map((s) => Tab(text: s.toUpperCase())).toList(),
      ) : null,
    );
  }

  Widget _buildBoardView(TaskProvider provider) {
    return TabBarView(
      controller: _tabController,
      children: _sprints.map((sprint) {
        final tasks = provider.tasks.where((t) => t.sprint == sprint).toList();
        final inProgress = tasks.where((t) => t.status == 'In Progress').toList();
        final backlog = tasks.where((t) => t.status == 'Backlog').toList();
        final shipped = tasks.where((t) => t.status == 'Shipped').toList();

        return ListView(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 100),
          children: [
            if (sprint == 'This Week') _buildProgressBar(provider),
            
            _buildSectionHeader('In Progress', inProgress.length, Colors.blueAccent),
            ...inProgress.map((t) => TaskCard(task: t, onShipped: () => _confettiController.play())),
            
            _buildSectionHeader('Backlog', backlog.length, Colors.grey),
            ...backlog.map((t) => TaskCard(task: t, onShipped: () => _confettiController.play())),
            
            if (shipped.isNotEmpty) ...[
              _buildSectionHeader('Shipped', shipped.length, Colors.greenAccent),
              ...shipped.map((t) => TaskCard(task: t, onShipped: () => _confettiController.play())),
            ]
          ],
        );
      }).toList(),
    );
  }

  Widget _buildArchiveView(TaskProvider provider) {
    final archived = provider.activeTasks;
    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 100),
      children: [
        _buildSectionHeader('Archived / Shipped', archived.length, Colors.white),
        if (archived.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(child: Text("No shipped tasks yet.", style: TextStyle(color: Colors.grey, fontFamily: 'monospace'))),
          ),
        ...archived.map((t) => TaskCard(task: t, onShipped: () {})),
      ],
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Row(
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFF262626), borderRadius: BorderRadius.circular(12)),
            child: Text('$count', style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(TaskProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF262626)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Weekly Progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              Text('${(provider.progressPercent * 100).toInt()}%', style: const TextStyle(fontSize: 14, fontFamily: 'monospace', color: Colors.greenAccent)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: provider.progressPercent,
              backgroundColor: const Color(0xFF262626),
              color: Colors.greenAccent,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
