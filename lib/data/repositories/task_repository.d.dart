import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local.dart';
import '../datasources/remote.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDatasource _local;
  final TaskRemoteDatasource _remote;

  TaskRepositoryImpl({
    required TaskLocalDatasource local,
    required TaskRemoteDatasource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<List<TaskEntity>> getAllTasks() async {
    final models = await _local.getAllTasks();
    return models.map((m) => m.toEntity()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> addTask(TaskEntity task) async {
    await _local.saveTask(TaskModel.fromEntity(task));
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    await _local.saveTask(TaskModel.fromEntity(task));
  }

  @override
  Future<void> deleteTask(String id) async {
    await _local.deleteTask(id);
  }

  @override
  Future<List<TaskEntity>> fetchSeedTasksFromApi() async {
    final models = await _remote.fetchTodos();
    return models.map((m) => m.toEntity()).toList();
  }

  Future<bool> isLocalEmpty() => _local.isEmpty();
}