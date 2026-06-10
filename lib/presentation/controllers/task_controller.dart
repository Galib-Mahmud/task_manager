// lib/presentation/controllers/task_controller.dart

import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local.dart';
import '../../data/datasources/remote.dart';
import '../../data/repositories/task_repository.d.dart';
import '../../domain/entities/task_entity.dart';

enum TaskStatus { idle, loading, success, error }

class TaskController extends GetxController {
  late final TaskRepositoryImpl _repository;

  // Observable state
  final tasks = <TaskEntity>[].obs;
  final status = TaskStatus.idle.obs;
  final errorMessage = ''.obs;
  final isSeeding = false.obs;

  final _uuid = const Uuid();

  @override
  void onInit() {
    super.onInit();
    _repository = TaskRepositoryImpl(
      local: TaskLocalDatasource(),
      remote: TaskRemoteDatasource(),
    );
    loadTasks();
  }

  Future<void> loadTasks() async {
    status.value = TaskStatus.loading;
    try {
      // Seed from API on first launch
      final isEmpty = await _repository.isLocalEmpty();
      if (isEmpty) {
        await _seedFromApi();
      }
      final loaded = await _repository.getAllTasks();
      tasks.assignAll(loaded);
      status.value = TaskStatus.success;
    } catch (e) {
      errorMessage.value = 'Failed to load tasks. Please try again.';
      status.value = TaskStatus.error;
    }
  }

  Future<void> _seedFromApi() async {
    isSeeding.value = true;
    try {
      final apiTasks = await _repository.fetchSeedTasksFromApi();
      for (final task in apiTasks) {
        await _repository.addTask(task);
      }
    } catch (e) {
      // Show non-blocking snackbar for API failure, don't block app
      Get.snackbar(
        'Offline Mode',
        'Could not load seed tasks from API. Starting fresh.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isSeeding.value = false;
    }
  }

  Future<void> addTask({
    required String title,
    String? description,
  }) async {
    if (title.trim().isEmpty) return;
    final task = TaskEntity(
      id: _uuid.v4(),
      title: title.trim(),
      description: description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    await _repository.addTask(task);
    tasks.insert(0, task);
  }

  Future<void> toggleTask(String id) async {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final updated = tasks[index].copyWith(
      isCompleted: !tasks[index].isCompleted,
    );
    await _repository.updateTask(updated);
    tasks[index] = updated;
  }

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);
    tasks.removeWhere((t) => t.id == id);
  }

  int get completedCount => tasks.where((t) => t.isCompleted).length;
  int get pendingCount => tasks.where((t) => !t.isCompleted).length;
}