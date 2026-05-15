import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final TextEditingController _controller = TextEditingController();

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    String title = text;
    String priority = 'P2';
    String owner = '@founder';
    List<String> labels = [];

    final pMatch = RegExp(r'\b(P0|P1|P2)\b', caseSensitive: false).firstMatch(title);
    if (pMatch != null) {
      priority = pMatch.group(1)!.toUpperCase();
      title = title.replaceFirst(pMatch.group(0)!, '');
    }

    final oMatch = RegExp(r'@\w+').firstMatch(title);
    if (oMatch != null) {
      owner = oMatch.group(0)!;
      title = title.replaceFirst(oMatch.group(0)!, '');
    }

    final lMatches = RegExp(r'#\w+').allMatches(title);
    for (final m in lMatches) {
      labels.add(m.group(0)!.substring(1));
      title = title.replaceFirst(m.group(0)!, '');
    }

    final provider = Provider.of<TaskProvider>(context, listen: false);
    String sprint = provider.currentSprint == 'Archive' ? 'This Week' : provider.currentSprint;

    // Parse sprint overrides (!nextweek, !someday)
    if (RegExp(r'!nextweek', caseSensitive: false).hasMatch(title.replaceAll(' ', ''))) {
      sprint = 'Next Week';
      title = title.replaceAll(RegExp(r'!next\s*week', caseSensitive: false), '');
    } else if (RegExp(r'!someday', caseSensitive: false).hasMatch(title)) {
      sprint = 'Someday';
      title = title.replaceAll(RegExp(r'!someday', caseSensitive: false), '');
    }

    title = title.replaceAll(RegExp(r'\s+'), ' ').trim();

    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      priority: priority,
      status: 'Backlog',
      sprint: sprint,
      owner: owner,
      assignedBy: provider.currentUser,
      labels: labels,
      isBlocked: false,
      blockReason: '',
      createdAt: DateTime.now(),
    );

    HapticFeedback.mediumImpact();
    provider.addTask(task);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('New Task', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              hintText: "E.g., Design new landing page P0 @design",
              hintStyle: TextStyle(color: Colors.grey.shade600),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade800),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white),
              ),
              filled: true,
              fillColor: const Color(0xFF0A0A0A),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: Colors.grey),
                  SizedBox(width: 8),
                  Text('Use P0/P1, @owner, #tags', style: TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'monospace')),
                ],
              ),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Create Task', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }
}
