import 'package:flutter/material.dart';
import '../models/task_model.dart';

class OptimizedTaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const OptimizedTaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: task.isCompleted ? 1 : 2,
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => onToggle(),
          activeColor: Colors.green,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey[600] : null,
            fontWeight: _getPriorityWeight(),
          ),
        ),
        subtitle: _buildSubtitle(),
        trailing: _buildTrailing(context),
        onTap: onToggle,
      ),
    );
  }

  FontWeight _getPriorityWeight() {
    switch (task.priority) {
      case 2:
        return FontWeight.bold; // High priority
      case 1:
        return FontWeight.w500; // Medium priority
      default:
        return FontWeight.normal; // Low priority
    }
  }

  Widget? _buildSubtitle() {
    final List<Widget> chips = [];

    if (task.priority > 0) {
      chips.add(
        Chip(
          label: Text(
            task.priority == 2 ? 'High' : 'Medium',
            style: const TextStyle(fontSize: 10),
          ),
          backgroundColor: task.priority == 2
              ? Colors.red[100]
              : Colors.orange[100],
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }

    if (task.isCompleted && task.completedAt != null) {
      chips.add(
        Chip(
          label: Text(
            'Completed ${_formatDate(task.completedAt!)}',
            style: const TextStyle(fontSize: 10),
          ),
          backgroundColor: Colors.green[100],
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }

    return chips.isNotEmpty ? Wrap(spacing: 4, children: chips) : null;
  }

  Widget _buildTrailing(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!task.isCompleted)
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (value) {
              if (value == 0) {
                // Edit priority
                _showPriorityDialog(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(Icons.flag, size: 16),
                    SizedBox(width: 8),
                    Text('Priority'),
                  ],
                ),
              ),
            ],
          ),
        IconButton(
          icon: const Icon(Icons.delete_outline, size: 20),
          onPressed: onDelete,
          tooltip: 'Delete task',
        ),
      ],
    );
  }

  void _showPriorityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Priority'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.flag, color: Colors.grey[600]),
              title: const Text('Low Priority'),
              onTap: () {
                task.priority = 0;
                task.save();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.flag, color: Colors.orange[600]),
              title: const Text('Medium Priority'),
              onTap: () {
                task.priority = 1;
                task.save();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.flag, color: Colors.red[600]),
              title: const Text('High Priority'),
              onTap: () {
                task.priority = 2;
                task.save();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'today';
    if (difference == 1) return 'yesterday';
    if (difference < 7) return '${difference}d ago';
    return '${date.day}/${date.month}';
  }
}
