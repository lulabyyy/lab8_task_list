import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/modern_task_item.dart';
import '../widgets/task_dialog.dart';

class ModernTaskScreen extends StatefulWidget {
  const ModernTaskScreen({super.key});

  @override
  State<ModernTaskScreen> createState() => _ModernTaskScreenState();
}

class _ModernTaskScreenState extends State<ModernTaskScreen> with TickerProviderStateMixin {
  // รายการ Task ทั้งหมด
  final List<Task> _tasks = [
    Task.create(
      title: 'เรียนรู้ Flutter ListView',
      description: 'ศึกษาการใช้งาน ListView และ ListView.builder',
      category: 'Work',
      priority: Priority.high,
    ),
    Task.create(
      title: 'ทำความเข้าใจ Key',
      description: 'เรียนรู้ความแตกต่างของ ValueKey, ObjectKey, UniqueKey',
      category: 'Personal',
      priority: Priority.medium,
    ),
    Task.create(
      title: 'ฝึกใช้ Dismissible',
      description: 'สร้าง Swipe to delete feature',
      category: 'Shopping',
      priority: Priority.low,
    ),
    Task.create(
      title: 'ออกแบบ UI Modern',
      category: 'Work',
      priority: Priority.high,
    ),
  ];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleFavorite(int index) {
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isFavorite: !_tasks[index].isFavorite);
    });
  }

  void _toggleComplete(int index) {
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
    });
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => TaskDialog(
        onSave: (title, description, priority) {
          setState(() {
            _tasks.insert(
              0,
              Task.create(
                title: title,
                description: description,
                priority: priority,
              ),
            );
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // 🎵 Custom App Bar
          SliverAppBar(
            expandedHeight: 220,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.teal.shade400,
                      Colors.cyan.shade300,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Manager',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_tasks.length} tasks • ${_tasks.where((t) => t.isFavorite).length} favorites',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(58),
              child: Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.teal,
                  labelColor: Colors.teal,
                  unselectedLabelColor: Colors.grey.shade400,
                  labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  tabs: [
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.task_outlined, size: 18),
                          const SizedBox(width: 6),
                          Text('Tasks (${_tasks.length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.favorite_outlined, size: 18),
                          const SizedBox(width: 6),
                          Text('Favorites (${_tasks.where((t) => t.isFavorite).length})'),
                        ],
                      ),
                    ),
                    Tab(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 18),
                          const SizedBox(width: 6),
                          Text('Done (${_tasks.where((t) => t.isCompleted).length})'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // 📋 Tab Views
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                // All Tasks
                _buildTaskList(_tasks),
                // Favorites
                _buildTaskList(_tasks.where((t) => t.isFavorite).toList()),
                // Completed
                _buildTaskList(_tasks.where((t) => t.isCompleted).toList()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        elevation: 4,
        backgroundColor: Colors.teal.shade400,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'ไม่มี Task',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'เพิ่ม task ใหม่เพื่อเริ่มต้น',
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: tasks.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          final task = tasks.removeAt(oldIndex);
          tasks.insert(newIndex, task);
        });
      },
      itemBuilder: (context, index) {
        final task = tasks[index];
        final originalIndex = _tasks.indexOf(task);

        return ModernTaskItem(
          key: ValueKey(task.id),
          task: task,
          index: index,
          onFavorite: () => _toggleFavorite(originalIndex),
          onToggleComplete: () => _toggleComplete(originalIndex),
          onDelete: () => _deleteTask(originalIndex),
        );
      },
    );
  }
}
