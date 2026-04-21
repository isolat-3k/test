import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_card.dart';
import '../widgets/todo_dialog.dart';

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  int _selectedIndex = 0; // 0: 全部, 1: 待完成, 2: 已完成

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();

    List<Todo> filteredTodos;
    switch (_selectedIndex) {
      case 1:
        filteredTodos = provider.pendingTodos;
        break;
      case 2:
        filteredTodos = provider.completedTodos;
        break;
      default:
        filteredTodos = provider.todos;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的待办'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${provider.pendingTodos.length} 项待完成',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
      body: _selectedIndex == 0 && filteredTodos.isEmpty
          ? _buildEmptyState('还没有待办事项\n点击右下角按钮添加一个吧')
          : filteredTodos.isEmpty
              ? _buildEmptyState(
                  _selectedIndex == 1 ? '没有待完成的事项QuQ' : '还没有已完成的事项')
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: filteredTodos.length,
                  itemBuilder: (context, index) {
                    final todo = filteredTodos[index];
                    return TodoCard(
                      todo: todo,
                      onToggle: () => provider.toggleTodo(todo.id),
                      onDelete: () => _confirmDelete(context, todo),
                      onEdit: () => _showEditDialog(context, todo),
                    );
                  },
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() {
          _selectedIndex = index;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list),
            selectedIcon: Icon(Icons.list),
            label: '全部',
          ),
          NavigationDestination(
            icon: Icon(Icons.pending_actions),
            selectedIcon: Icon(Icons.pending_actions),
            label: '待完成',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: '已完成',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('添加待办'),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFF1A237E),
        ),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const TodoDialog(title: '添加待办事项'),
    );

    if (result != null) {
      final provider = context.read<TodoProvider>();
      provider.addTodo(Todo(
        // id由创建时使用uuid包自动生成
        title: result['title']!,
        description: result['description'] ?? '',
      ));
    }
  }

  Future<void> _showEditDialog(BuildContext context, Todo todo) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => TodoDialog(
        title: '编辑待办事项',
        initialTitle: todo.title,
        initialDescription: todo.description,
      ),
    );

    if (result != null) {
      final provider = context.read<TodoProvider>();
      provider.updateTodo(
        todo.id,
        result['title']!,
        result['description'] ?? '',
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Todo todo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除[${todo.title}]吗? QAQ'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final provider = context.read<TodoProvider>();
      provider.deleteTodo(todo.id);
    }
  }
}