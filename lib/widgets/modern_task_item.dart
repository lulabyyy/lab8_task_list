import 'package:flutter/material.dart';
import '../models/task.dart';

class ModernTaskItem extends StatelessWidget {
  final Task task;
  final int index;
  final VoidCallback onFavorite;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  const ModernTaskItem({
    super.key,
    required this.task,
    required this.index,
    required this.onFavorite,
    required this.onToggleComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getCategoryColors(task.category);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            // ✅ หมายเลขลำดับด้านซ้าย
            Container(
              width: 50,
              height: 80,
              decoration: BoxDecoration(
                color: colors['bg'],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors['text'],
                  ),
                ),
              ),
            ),
            
            // 🎵 รูป/Icon และข้อมูล
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Dismissible(
                  key: ValueKey(task.id),
                  background: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    onDelete();
                  },
                  child: Row(
                    children: [
                      // Album artwork / Category Icon
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            colors: [
                              colors['primary'] as Color,
                              colors['secondary'] as Color
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Icon(
                          _getCategoryIcon(task.category),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      
                      // Title & Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              task.category,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // Favorite & Count
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: onFavorite,
                            child: Icon(
                              task.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: task.isFavorite ? Colors.red : Colors.grey.shade400,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${task.isCompleted ? 1 : 0}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, Color> _getCategoryColors(String category) {
    switch (category) {
      case 'Work':
        return {
          'primary': const Color(0xFF5B6FEA),
          'secondary': const Color(0xFF7B5FEA),
          'bg': const Color(0xFFEBEDFE),
          'text': const Color(0xFF5B6FEA),
        };
      case 'Personal':
        return {
          'primary': const Color(0xFFFF6B6B),
          'secondary': const Color(0xFFFF8E8E),
          'bg': const Color(0xFFFFEBEB),
          'text': const Color(0xFFFF6B6B),
        };
      case 'Shopping':
        return {
          'primary': const Color(0xFF4ECDC4),
          'secondary': const Color(0xFF45B7AA),
          'bg': const Color(0xFFE0F7F6),
          'text': const Color(0xFF4ECDC4),
        };
      default:
        return {
          'primary': const Color(0xFFFFA500),
          'secondary': const Color(0xFFFFB84D),
          'bg': const Color(0xFFFFF4E6),
          'text': const Color(0xFFFFA500),
        };
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Work':
        return Icons.work_outline;
      case 'Personal':
        return Icons.person_outline;
      case 'Shopping':
        return Icons.shopping_cart_outlined;
      default:
        return Icons.task_outlined;
    }
  }
}

// Fix Color assignment
extension ColorMapHelper on Map<String, Color> {
  Color getColor(String key, Color defaultValue) {
    return this[key] ?? defaultValue;
  }
}
