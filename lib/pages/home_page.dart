import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/utils/dialog_box.dart';
import 'package:to_do_app/utils/to_do_tile.dart';
import 'package:to_do_app/pages/recycle_bin_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Database instance
  ToDoDatabase? db;
  bool isLoading = true;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeDatabase();
  }

  Future<void> _initializeDatabase() async {
    try {
      db = await ToDoDatabase.create();
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      // Handle initialization error
      print('Database initialization error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  // Toggle task completion status
  void checkBoxChanged(bool? value, int index) async {
    if (db == null) return;

    await db!.toggleTask(index);
    setState(() {});
  } // Save new task

  void saveNewTask() async {
    if (db == null || _controller.text.trim().isEmpty) return;

    await db!.addTask(_controller.text.trim());
    _controller.clear();
    if (mounted) {
      Navigator.of(context).pop();
      setState(() {});
    }
  }

  // Create new task dialog
  void createNewTask() {
    showDialog(
      context: context,
      builder: (context) {
        return DialogBox(
          controller: _controller,
          onSave: saveNewTask,
          onCancel: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  // Delete task (move to recycle bin)
  void deleteTask(int index) async {
    if (db == null) return;

    await db!.moveToRecycleBin(index);
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task moved to recycle bin'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              // Get the last item from recycle bin
              final recycleBinCount = db!.recycleBin.length;
              if (recycleBinCount > 0) {
                await db!.restoreFromRecycleBin(recycleBinCount - 1);
                setState(() {});
              }
            },
          ),
        ),
      );
    }
  } // Get cross axis count for responsive grid

  int getCrossAxisCount(double width) {
    if (width < 600) return 1;
    if (width < 900) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Initializing database...'),
            ],
          ),
        ),
      );
    }

    if (db == null) {
      return Scaffold(
        body: Center(child: Text('Failed to initialize database')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.yellow[200],
      appBar: AppBar(
        title: Row(
          children: [
            SvgPicture.asset('assets/icons/todo.svg', height: 24, width: 24),
            SizedBox(width: 8),
            Text('TO DO'),
          ],
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecycleBinPage(
                    database: db!,
                    onUpdate: () => setState(() {}),
                  ),
                ),
              ).then((_) => setState(() {}));
            },
            tooltip: 'Recycle Bin',
          ),
          IconButton(
            icon: Icon(Icons.analytics_outlined),
            onPressed: () {
              final stats = db!.getStatistics();
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Statistics'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Tasks: ${stats['totalTasks']}'),
                      Text('Completed: ${stats['completedTasks']}'),
                      Text('Pending: ${stats['pendingTasks']}'),
                      Text('In Recycle Bin: ${stats['recycleBinCount']}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Statistics',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewTask,
        child: Icon(Icons.add),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = getCrossAxisCount(constraints.maxWidth);
          final tasks = db!.toDoList;

          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/todo.svg',
                    height: 64,
                    width: 64,
                    colorFilter: ColorFilter.mode(Colors.grey, BlendMode.srcIn),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No tasks yet!',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the + button to add your first task',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          if (crossAxisCount == 1) {
            // Use ListView for single column (mobile)
            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return RepaintBoundary(
                  child: ToDoTile(
                    taskName: tasks[index].title,
                    taskCompleted: tasks[index].isCompleted,
                    onChanged: (value) => checkBoxChanged(value, index),
                    deleteFunction: (context) => deleteTask(index),
                  ),
                );
              },
            );
          } else {
            // Use GridView for multiple columns (tablet/desktop)
            return GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3.5,
              ),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return RepaintBoundary(
                  child: ToDoTile(
                    taskName: tasks[index].title,
                    taskCompleted: tasks[index].isCompleted,
                    onChanged: (value) => checkBoxChanged(value, index),
                    deleteFunction: (context) => deleteTask(index),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
