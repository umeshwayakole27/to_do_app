import 'package:hive_flutter/hive_flutter.dart';

class ToDoDatabase {
  List toDoList = [];
  List recycleBin = [];

  // reference our box
  final _myBox = Hive.box('mybox');

  //run this method if this is the first time ever opening this app
  void createInitialData() {
    toDoList = [
      ["Make Tutorial", false],
      ["Do Exercise", false],
    ];
    recycleBin = [];
  }

  // load the data from database
  void loadData() {
    toDoList = _myBox.get("TODOLIST") ?? [];
    recycleBin = _myBox.get("RECYCLEBIN") ?? [];
  }

  // update the database
  void updateDataBase() {
    _myBox.put("TODOLIST", toDoList);
    _myBox.put("RECYCLEBIN", recycleBin);
  }

  // sort tasks with completed ones at the bottom
  void sortTasks() {
    toDoList.sort((a, b) {
      if (a[1] == b[1]) return 0; // same completion status
      if (a[1]) return 1; // completed task goes to bottom
      return -1; // incomplete task stays at top
    });
  }

  // move task to recycle bin
  void moveToRecycleBin(int index) {
    if (index >= 0 && index < toDoList.length) {
      recycleBin.add(toDoList[index]);
      toDoList.removeAt(index);
      updateDataBase();
    }
  }

  // restore task from recycle bin
  void restoreFromRecycleBin(int index) {
    if (index >= 0 && index < recycleBin.length) {
      toDoList.add(recycleBin[index]);
      recycleBin.removeAt(index);
      sortTasks();
      updateDataBase();
    }
  }

  // permanently delete from recycle bin
  void permanentlyDelete(int index) {
    if (index >= 0 && index < recycleBin.length) {
      recycleBin.removeAt(index);
      updateDataBase();
    }
  }

  // empty recycle bin
  void emptyRecycleBin() {
    recycleBin.clear();
    updateDataBase();
  }
}
