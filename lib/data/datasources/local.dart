import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class TaskLocalDatasource {
  static const String _boxName = 'tasks';

  Future<Box<TaskModel>> get _box async => Hive.box<TaskModel>(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskModelAdapter());
    }
    await Hive.openBox<TaskModel>(_boxName);
  }

  Future<List<TaskModel>> getAllTasks() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> saveTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Future<bool> isEmpty() async {
    final box = await _box;
    return box.isEmpty;
  }
}