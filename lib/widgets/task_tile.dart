import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: task.isCompleted 
              ? Colors.grey.withOpacity(0.3)
              : task.priority.color.withOpacity(0.3),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: _buildCheckbox(),
        title: _buildTitle(),
        subtitle: _buildSubtitle(),
        trailing: _buildTrailing(),
        onTap: onEdit,
      ),
    );
  }

  Widget _buildCheckbox() {
    return InkWell(
      onTap: onToggleComplete,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: task.isCompleted 
              ? task.priority.color 
              : Colors.transparent,
          border: Border.all(
            color: task.priority.color,
            width: 2,
          ),
        ),
        child: task.isCompleted
            ? const Icon(
                Icons.check,
                size: 18,
                color: Colors.white,
              )
            : null,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      task.title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        decoration: task.isCompleted 
            ? TextDecoration.lineThrough 
            : null,
        color: task.isCompleted 
            ? Colors.grey 
            : null,
      ),
    );
  }

  Widget? _buildSubtitle() {
    if (task.description.isEmpty) return null;
    
    return Text(
      task.description,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.grey[600],
        fontSize: 13,
      ),
    );
  }

  Widget _buildTrailing() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Priority Badge
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: task.priority.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                task.priority.icon,
                size: 14,
                color: task.priority.color,
              ),
              const SizedBox(width: 4),
              Text(
                task.priority.label,
                style: TextStyle(
                  fontSize: 12,
                  color: task.priority.color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Drag Handle
        ReorderableDragStartListener(
          index: 0,  // จะถูกแทนที่โดย actual index
          child: Icon(
            Icons.drag_indicator,
            color: Colors.grey[400],
          ),
        ),
      ],
    );
  }
}