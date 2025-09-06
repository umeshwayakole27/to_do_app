import 'package:flutter/material.dart';
import 'package:to_do_app/data/database.dart';

class RecycleBinPage extends StatefulWidget {
  final ToDoDatabase database;
  final VoidCallback onUpdate;

  const RecycleBinPage({
    super.key,
    required this.database,
    required this.onUpdate,
  });

  @override
  State<RecycleBinPage> createState() => _RecycleBinPageState();
}

class _RecycleBinPageState extends State<RecycleBinPage> {
  void restoreTask(int index) {
    setState(() {
      widget.database.restoreFromRecycleBin(index);
    });
    widget.onUpdate();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task restored!')));
  }

  void permanentlyDeleteTask(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permanently Delete'),
        content: const Text(
          'This task will be permanently deleted. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.database.permanentlyDelete(index);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task permanently deleted!')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void emptyRecycleBin() {
    if (widget.database.recycleBin.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Empty Recycle Bin'),
        content: Text(
          'This will permanently delete all ${widget.database.recycleBin.length} tasks. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                widget.database.emptyRecycleBin();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recycle bin emptied!')),
              );
            },
            child: const Text('Empty', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow[200],
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline),
            const SizedBox(width: 8),
            const Text('Recycle Bin'),
          ],
        ),
        backgroundColor: Colors.yellow,
        actions: [
          if (widget.database.recycleBin.isNotEmpty)
            IconButton(
              onPressed: emptyRecycleBin,
              icon: const Icon(Icons.delete_forever),
              tooltip: 'Empty Recycle Bin',
            ),
        ],
      ),
      body: widget.database.recycleBin.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Recycle bin is empty',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Deleted tasks will appear here',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = 1;
                if (constraints.maxWidth > 1200) {
                  crossAxisCount = 3;
                } else if (constraints.maxWidth > 800) {
                  crossAxisCount = 2;
                }

                if (crossAxisCount == 1) {
                  return ListView.builder(
                    itemCount: widget.database.recycleBin.length,
                    itemBuilder: (context, index) {
                      return RecycleBinTile(
                        taskName: widget.database.recycleBin[index].title,
                        taskCompleted:
                            widget.database.recycleBin[index].isCompleted,
                        onRestore: () => restoreTask(index),
                        onPermanentDelete: () => permanentlyDeleteTask(index),
                      );
                    },
                  );
                } else {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 3.5,
                    ),
                    itemCount: widget.database.recycleBin.length,
                    itemBuilder: (context, index) {
                      return RecycleBinTile(
                        taskName: widget.database.recycleBin[index].title,
                        taskCompleted:
                            widget.database.recycleBin[index].isCompleted,
                        onRestore: () => restoreTask(index),
                        onPermanentDelete: () => permanentlyDeleteTask(index),
                      );
                    },
                  );
                }
              },
            ),
    );
  }
}

class RecycleBinTile extends StatelessWidget {
  final String taskName;
  final bool taskCompleted;
  final VoidCallback onRestore;
  final VoidCallback onPermanentDelete;

  const RecycleBinTile({
    super.key,
    required this.taskName,
    required this.taskCompleted,
    required this.onRestore,
    required this.onPermanentDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 12.5),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              taskCompleted ? Icons.check_box : Icons.check_box_outline_blank,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                taskName,
                style: TextStyle(
                  decoration: taskCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: Colors.grey[700],
                ),
              ),
            ),
            IconButton(
              onPressed: onRestore,
              icon: const Icon(Icons.restore),
              color: Colors.green[600],
              tooltip: 'Restore',
            ),
            IconButton(
              onPressed: onPermanentDelete,
              icon: const Icon(Icons.delete_forever),
              color: Colors.red[600],
              tooltip: 'Delete permanently',
            ),
          ],
        ),
      ),
    );
  }
}
