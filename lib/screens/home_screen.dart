import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Todo> _todos = [];
  final TextEditingController _controller = TextEditingController();
  Timer? _reminderTimer;
  final Set<String> _remindedIds = {};

  static const _storageKey = 'todos';

  @override
  void initState() {
    super.initState();
    _loadTodos().then((_) {
      _checkOverdueTodos();
      _reminderTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _checkOverdueTodos(),
      );
    });
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null) return;
    final List<dynamic> jsonList = jsonDecode(jsonStr);
    setState(() {
      _todos.addAll(jsonList.map((e) => Todo.fromJson(e as Map<String, dynamic>)));
    });
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_todos.map((t) => t.toJson()).toList()));
  }

  void _addTodo() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    setState(() {
      _todos.add(Todo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        dueDate: Todo.generateDueDate(),
      ));
    });
    _saveTodos();
    _controller.clear();
    Navigator.of(context).pop();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('やることを追加'),
        content: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'やることを入力してください'),
          onSubmitted: (_) => _addTodo(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _controller.clear();
              Navigator.of(context).pop();
            },
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: _addTodo,
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  void _toggleDone(Todo todo) {
    setState(() {
      todo.isDone = !todo.isDone;
    });
    _saveTodos();
  }

  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((t) => t.id == id);
    });
    _saveTodos();
  }

  String _formatDueDate(DateTime date) {
    return DateFormat('yyyy年M月d日 HH:mm').format(date);
  }

  Color _dueDateColor(DateTime dueDate) {
    final diff = dueDate.difference(DateTime.now()).inDays;
    if (diff < 3) return Colors.red;
    if (diff < 7) return Colors.orange;
    return Colors.green;
  }

  void _checkOverdueTodos() {
    final now = DateTime.now();
    final overdue = _todos
        .where((t) =>
            !t.isDone &&
            t.dueDate.isBefore(now) &&
            !_remindedIds.contains(t.id))
        .toList();
    if (overdue.isEmpty) return;
    _showReminderDialog(overdue.first);
  }

  Future<void> _showReminderDialog(Todo todo) async {
    await NotificationService().showNotification(todo.title);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('期日が過ぎています'),
        content: Text('「${todo.title}」の期日が過ぎました。どうしますか？'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                todo.dueDate = DateTime.now().add(const Duration(days: 7));
              });
              _saveTodos();
              _remindedIds.add(todo.id);
              Navigator.of(context).pop();
            },
            child: const Text('1週間後また聞く'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                todo.dueDate = DateTime.now().add(const Duration(days: 30));
              });
              _saveTodos();
              _remindedIds.add(todo.id);
              Navigator.of(context).pop();
            },
            child: const Text('1ヶ月後また聞く'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _remindedIds.add(todo.id);
              Navigator.of(context).pop();
              _deleteTodo(todo.id);
            },
            child: const Text('削除する'),
          ),
        ],
      ),
    );
    _checkOverdueTodos();
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _todos.where((t) => !t.isDone).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final done = _todos.where((t) => t.isDone).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('あとで'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _todos.isEmpty
          ? const Center(
              child: Text(
                'やることがありません。\n＋ボタンで追加してください。',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (pending.isNotEmpty) ...[
                  _sectionHeader('未完了 (${pending.length})'),
                  ...pending.map((todo) => _todoTile(todo)),
                ],
                if (done.isNotEmpty) ...[
                  _sectionHeader('完了 (${done.length})'),
                  ...done.map((todo) => _todoTile(todo)),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: '追加',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: Colors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _todoTile(Todo todo) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteTodo(todo.id),
      child: ListTile(
        leading: Checkbox(
          value: todo.isDone,
          onChanged: (_) => _toggleDone(todo),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isDone ? TextDecoration.lineThrough : null,
            color: todo.isDone ? Colors.grey : null,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              Icons.schedule,
              size: 13,
              color: todo.isDone ? Colors.grey : _dueDateColor(todo.dueDate),
            ),
            const SizedBox(width: 4),
            Text(
              _formatDueDate(todo.dueDate),
              style: TextStyle(
                fontSize: 12,
                color: todo.isDone ? Colors.grey : _dueDateColor(todo.dueDate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
