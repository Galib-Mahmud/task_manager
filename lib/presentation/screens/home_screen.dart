// lib/presentation/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../controllers/task_controller.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/card.dart';
import '../widgets/row.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TaskController>();

    return Scaffold(
      body: Stack(
        children: [
          // Animated gradient background
          _buildBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAppBar(controller),
                Expanded(
                  child: Obx(() {
                    switch (controller.status.value) {
                      case TaskStatus.loading:
                        return _buildLoader(controller);
                      case TaskStatus.error:
                        return _buildError(controller);
                      default:
                        return _buildContent(controller);
                    }
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F0E1A),
            Color(0xFF1A1035),
            Color(0xFF0F0E1A),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Orb 1
          Positioned(
            top: -80,
            left: -60,
            child: _buildOrb(200, AppTheme.primary.withOpacity(0.25)),
          ),
          // Orb 2
          Positioned(
            top: 200,
            right: -80,
            child: _buildOrb(180, AppTheme.gradient2.withOpacity(0.20)),
          ),
          // Orb 3
          Positioned(
            bottom: 100,
            left: 20,
            child: _buildOrb(150, AppTheme.secondary.withOpacity(0.15)),
          ),
        ],
      ),
    );
  }

  Widget _buildOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _buildAppBar(TaskController controller) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task Manager',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                Obx(() => Text(
                  '${controller.tasks.length} tasks total',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13.sp,
                  ),
                )),
              ],
            ),
          ),
          // Refresh button
          GlassCard(
            padding: EdgeInsets.all(10.w),
            onTap: controller.loadTasks,
            child: Icon(Icons.refresh_rounded,
                color: AppTheme.textPrimary, size: 20.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(TaskController controller) {
    return RefreshIndicator(
      onRefresh: controller.loadTasks,
      color: AppTheme.primary,
      backgroundColor: const Color(0xFF1E1B2E),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              child: Obx(() => StatsRow(
                total: controller.tasks.length,
                completed: controller.completedCount,
                pending: controller.pendingCount,
              )),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          Obx(() {
            if (controller.tasks.isEmpty) {
              return SliverToBoxAdapter(child: _buildEmptyState());
            }
            return SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final task = controller.tasks[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: TaskTile(
                        task: task,
                        onToggle: () => controller.toggleTask(task.id),
                        onDelete: () => controller.deleteTask(task.id),
                      ),
                    );
                  },
                  childCount: controller.tasks.length,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 60.h),
      child: Column(
        children: [
          Icon(Icons.task_alt_rounded, size: 72.sp, color: AppTheme.primary.withOpacity(0.5)),
          SizedBox(height: 16.h),
          Text(
            'No tasks yet',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Tap the + button to add your first task',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoader(TaskController controller) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppTheme.primary),
          SizedBox(height: 16.h),
          Obx(() => Text(
            controller.isSeeding.value
                ? 'Loading tasks from API...'
                : 'Loading your tasks...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13.sp,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildError(TaskController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: GlassCard(
          borderColor: AppTheme.danger.withOpacity(0.4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48.sp, color: AppTheme.danger),
              SizedBox(height: 12.h),
              Text(
                'Something went wrong',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Obx(() => Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13.sp,
                ),
              )),
              SizedBox(height: 20.h),
              ElevatedButton.icon(
                onPressed: controller.loadTasks,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.gradient1, AppTheme.gradient2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: AddTaskSheet.show,
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}