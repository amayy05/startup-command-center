import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  String _currentUser = '@founder';
  String _currentSprint = 'This Week';
  int _streak = 0;
  String? _lastShippedDate;

  List<Task> get tasks => _tasks;
  String get currentUser => _currentUser;
  String get currentSprint => _currentSprint;
  int get streak => _streak;

  List<Task> get activeTasks {
    if (_currentSprint == 'Archive') {
      return _tasks.where((t) => t.status == 'Shipped').toList();
    }
    return _tasks.where((t) => t.sprint == _currentSprint).toList();
  }

  double get progressPercent {
    final thisWeek = _tasks.where((t) => t.sprint == 'This Week').toList();
    if (thisWeek.isEmpty) return 0.0;
    final shipped = thisWeek.where((t) => t.status == 'Shipped').length;
    return shipped / thisWeek.length;
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _currentUser = prefs.getString('currentUser') ?? '@founder';
    _streak = prefs.getInt('streak') ?? 0;
    _lastShippedDate = prefs.getString('lastShippedDate');
    
    final tasksJson = prefs.getStringList('tasks');
    if (tasksJson != null && tasksJson.isNotEmpty) {
      _tasks = tasksJson.map((t) => Task.fromJson(t)).toList();
    } else {
      _tasks = [
        Task(id: '1', title: 'Finalize Series A deck narrative', priority: 'P0', status: 'In Progress', sprint: 'This Week', owner: '@founder', assignedBy: '@investor', labels: ['Fundraising'], isBlocked: false, blockReason: '', createdAt: DateTime.now()),
        Task(id: '2', title: 'Fix auth race condition on mobile', priority: 'P0', status: 'Backlog', sprint: 'This Week', owner: '@eng', assignedBy: '@founder', labels: ['Bug'], isBlocked: true, blockReason: 'Waiting on Supabase support', createdAt: DateTime.now()),
      ];
    }
    
    // Automatic Week Rollover Logic
    DateTime now = DateTime.now();
    DateTime currentStartOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    String? savedStartOfWeekStr = prefs.getString('currentStartOfWeek');
    
    if (savedStartOfWeekStr != null) {
      DateTime savedStartOfWeek = DateTime.parse(savedStartOfWeekStr);
      if (currentStartOfWeek.isAfter(savedStartOfWeek)) {
        bool changed = false;
        for (var task in _tasks) {
          if (task.sprint == 'Next Week') {
            task.sprint = 'This Week';
            changed = true;
          }
        }
        if (changed) prefs.setStringList('tasks', _tasks.map((t) => t.toJson()).toList());
      }
    }
    prefs.setString('currentStartOfWeek', currentStartOfWeek.toIso8601String());

    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('currentUser', _currentUser);
    prefs.setInt('streak', _streak);
    if (_lastShippedDate != null) prefs.setString('lastShippedDate', _lastShippedDate!);
    prefs.setStringList('tasks', _tasks.map((t) => t.toJson()).toList());
  }

  void setCurrentUser(String user) {
    _currentUser = user.startsWith('@') ? user : '@$user';
    saveData();
    notifyListeners();
  }

  void setSprint(String sprint) {
    _currentSprint = sprint;
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.add(task);
    saveData();
    notifyListeners();
  }

  void updateTask(String id, {String? title, String? status, bool? isBlocked, String? blockReason, DateTime? dueDate}) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      if (title != null) _tasks[index].title = title;
      if (isBlocked != null) _tasks[index].isBlocked = isBlocked;
      if (blockReason != null) _tasks[index].blockReason = blockReason;
      if (dueDate != null) _tasks[index].dueDate = dueDate;
      if (status != null && _tasks[index].status != status) {
        if (status == 'Shipped') {
          _checkStreak();
          _tasks[index].shippedAt = DateTime.now();
        } else {
          _tasks[index].shippedAt = null;
        }
        _tasks[index].status = status;
      }
      saveData();
      notifyListeners();
    }
  }

  void removeTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    saveData();
    notifyListeners();
  }

  void _checkStreak() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    if (_lastShippedDate == today) return;
    
    final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
    if (_lastShippedDate == yesterday) {
      _streak++;
    } else {
      _streak = 1;
    }
    _lastShippedDate = today;
  }
}
