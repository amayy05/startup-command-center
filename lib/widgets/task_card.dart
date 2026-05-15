import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onShipped;

  const TaskCard({super.key, required this.task, required this.onShipped});

  Color _getPriorityColor() {
    switch (task.priority) {
      case 'P0': return Colors.redAccent;
      case 'P1': return Colors.orangeAccent;
      case 'P2': return Colors.blueAccent;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(task.id),
        direction: task.status == 'Shipped' ? DismissDirection.endToStart : DismissDirection.horizontal,
        background: Container(
          decoration: BoxDecoration(color: Colors.green.shade800, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.check_circle, color: Colors.white, size: 28),
        ),
        secondaryBackground: Container(
          decoration: BoxDecoration(color: Colors.red.shade800, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete_sweep, color: Colors.white, size: 28),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            HapticFeedback.heavyImpact();
            provider.updateTask(task.id, status: 'Shipped');
            onShipped();
            return false; // Don't actually remove from list, just update status
          } else {
            HapticFeedback.mediumImpact();
            return await showDialog(
              context: context,
              builder: (c) => AlertDialog(
                backgroundColor: const Color(0xFF141414),
                title: const Text('Delete Task?', style: TextStyle(color: Colors.white)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Colors.redAccent))),
                ],
              )
            );
          }
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            provider.removeTask(task.id);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: task.isBlocked ? Colors.red.withOpacity(0.08) : const Color(0xFF141414),
            border: Border.all(color: task.isBlocked ? Colors.red.withOpacity(0.4) : const Color(0xFF262626), width: 1.5),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      final newStatus = task.status == 'Backlog' ? 'In Progress' : (task.status == 'In Progress' ? 'Shipped' : 'Backlog');
                      provider.updateTask(task.id, status: newStatus);
                      if (newStatus == 'Shipped') onShipped();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12, top: 2),
                      width: 20, height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: task.status == 'Shipped' ? Colors.greenAccent : (task.status == 'In Progress' ? Colors.blueAccent : Colors.grey),
                          width: 2
                        ),
                        color: task.status == 'Shipped' ? Colors.greenAccent.withOpacity(0.2) : Colors.transparent,
                      ),
                      child: task.status == 'Shipped' ? const Icon(Icons.check, size: 14, color: Colors.greenAccent) : null,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        decoration: task.status == 'Shipped' ? TextDecoration.lineThrough : null,
                        color: task.status == 'Shipped' ? Colors.grey.shade600 : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              
              if (task.isBlocked) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(task.blockReason, style: const TextStyle(fontSize: 13, color: Colors.redAccent, fontFamily: 'monospace'))),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(color: _getPriorityColor().withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                        child: Text(task.priority, style: TextStyle(fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: _getPriorityColor())),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          final date = await showDatePicker(
                            context: context,
                            initialDate: task.dueDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
                          );
                          if (date != null) {
                            final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                            if (time != null) {
                              final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                              provider.updateTask(task.id, dueDate: dt);
                            }
                          }
                        },
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, size: 14, color: task.dueDate != null ? Colors.amber : Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              task.dueDate != null ? DateFormat('MMM d').format(task.dueDate!) : 'Set Due Date',
                              style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: task.dueDate != null ? Colors.amber : Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(task.owner, style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: Colors.grey.shade400)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
