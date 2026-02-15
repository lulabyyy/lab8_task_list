import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/task_dialog.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // รายการ Task ทั้งหมด
  final List<Task> _tasks = [
    Task.create(
      title: 'เรียนรู้ Flutter ListView',
      description: 'ศึกษาการใช้งาน ListView และ ListView.builder',
      priority: Priority.high,
    ),
    Task.create(
      title: 'ทำความเข้าใจ Key',
      description: 'เรียนรู้ความแตกต่างของ ValueKey, ObjectKey, UniqueKey',
      priority: Priority.medium,
    ),
    Task.create(
      title: 'ฝึกใช้ Dismissible',
      description: 'สร้าง Swipe to delete feature',
      priority: Priority.low,
    ),
  ];

  // เก็บ Task ที่เพิ่งลบไว้สำหรับ Undo
  Task? _lastDeletedTask;
  int? _lastDeletedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Task Manager'),
        elevation: 0,
      ),
      body: _tasks.isEmpty
          ? _buildEmptyState()
          : _buildTaskList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  // แสดงเมื่อไม่มี Task
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'ไม่มี Task',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'กดปุ่ม + เพื่อเพิ่ม Task ใหม่',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // สร้าง Task List พร้อม Reorder และ Dismiss
  Widget _buildTaskList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tasks.length,
      onReorder: _onReorder,
      proxyDecorator: _proxyDecorator,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        
        // ⚠️ Key ต้องอยู่ที่ Dismissible (widget นอกสุด)
        return Dismissible(
          key: ValueKey(task.id),  // ใช้ task.id เป็น Key
          background: _buildDismissBackground(DismissDirection.startToEnd),
          secondaryBackground: _buildDismissBackground(DismissDirection.endToStart),
          confirmDismiss: (direction) => _confirmDelete(task),
          onDismissed: (direction) => _deleteTask(index, task),
          child: TaskTile(
            task: task,
            onToggleComplete: () => _toggleComplete(index),
            onEdit: () => _showEditTaskDialog(index),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════
// 📦 REORDER - จัดลำดับ Task ใหม่
// ═══════════════════════════════════════════════════════
void _onReorder(int oldIndex, int newIndex) {
  setState(() {
    // ⚠️ สำคัญ: ปรับ newIndex เมื่อย้ายลง
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    
    final task = _tasks.removeAt(oldIndex);
    _tasks.insert(newIndex, task);
  });
}

// Decoration ขณะลาก
Widget _proxyDecorator(
  Widget child,
  int index,
  Animation<double> animation,
) {
  return AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final scale = Curves.easeInOut.transform(animation.value);
      return Transform.scale(
        scale: 1.0 + (scale * 0.05),
        child: Material(
          elevation: 8 * animation.value,
          borderRadius: BorderRadius.circular(12),
          shadowColor: Colors.black26,
          child: child,
        ),
      );
    },
    child: child,
  );
}

// ═══════════════════════════════════════════════════════
// 🗑️ DELETE - ลบ Task พร้อม Undo
// ═══════════════════════════════════════════════════════
Future<bool> _confirmDelete(Task task) async {
  return await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ยืนยันการลบ'),
      content: Text('ต้องการลบ "${task.title}" หรือไม่?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('ยกเลิก'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('ลบ'),
        ),
      ],
    ),
  ) ?? false;
}

void _deleteTask(int index, Task task) {
  setState(() {
    _lastDeletedTask = task;
    _lastDeletedIndex = index;
    _tasks.removeAt(index);
  });

  // แสดง SnackBar พร้อมปุ่ม Undo
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('ลบ "${task.title}" แล้ว'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: _undoDelete,
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

void _undoDelete() {
  if (_lastDeletedTask != null && _lastDeletedIndex != null) {
    setState(() {
      _tasks.insert(_lastDeletedIndex!, _lastDeletedTask!);
      _lastDeletedTask = null;
      _lastDeletedIndex = null;
    });
  }
}

// ═══════════════════════════════════════════════════════
// ✅ TOGGLE COMPLETE
// ═══════════════════════════════════════════════════════
void _toggleComplete(int index) {
  setState(() {
    final task = _tasks[index];
    _tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
  });
}

// ═══════════════════════════════════════════════════════
// ➕ ADD TASK
// ═══════════════════════════════════════════════════════
void _showAddTaskDialog() {
  showDialog(
    context: context,
    builder: (context) => TaskDialog(
      onSave: (title, description, priority) {
        setState(() {
          _tasks.insert(
            0,  // เพิ่มที่ตำแหน่งแรก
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

// ═══════════════════════════════════════════════════════
// ✏️ EDIT TASK
// ═══════════════════════════════════════════════════════
void _showEditTaskDialog(int index) {
  final task = _tasks[index];
  
  showDialog(
    context: context,
    builder: (context) => TaskDialog(
      initialTitle: task.title,
      initialDescription: task.description,
      initialPriority: task.priority,
      isEditing: true,
      onSave: (title, description, priority) {
        setState(() {
          _tasks[index] = task.copyWith(
            title: title,
            description: description,
            priority: priority,
          );
        });
      },
    ),
  );
}

// ═══════════════════════════════════════════════════════
// 🎨 DISMISS BACKGROUND
// ═══════════════════════════════════════════════════════
Widget _buildDismissBackground(DismissDirection direction) {
  final isStartToEnd = direction == DismissDirection.startToEnd;
  
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      color: Colors.red.withOpacity(0.9),
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: isStartToEnd 
        ? Alignment.centerLeft 
        : Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: const Icon(
      Icons.delete_forever,
      color: Colors.white,
      size: 28,
    ),
  );
}
}