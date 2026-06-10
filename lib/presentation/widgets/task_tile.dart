// lib/presentation/widgets/task_tile.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/task_entity.dart';
import 'card.dart';

class TaskTile extends StatefulWidget {
  final TaskEntity task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool _expanded = false;

  bool get _hasLongDescription {
    final desc = widget.task.description;
    if (desc == null || desc.isEmpty) return false;
    return desc.length > 60;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(widget.task.id),
      direction: DismissDirection.endToStart,
      background: _buildDismissBackground(),
      confirmDismiss: (_) async => await _confirmDelete(context),
      onDismissed: (_) => widget.onDelete(),
      child: GlassCard(
        borderColor: widget.task.isCompleted
            ? AppTheme.success.withOpacity(0.4)
            : AppTheme.bgCardBorder,
        padding: EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Main row ──
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 14.h, 10.w, 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Circle toggle
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: _buildStatusIndicator(),
                  ),
                  SizedBox(width: 12.w),
                  // Title + description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.task.title,
                          style: TextStyle(
                            color: widget.task.isCompleted
                                ? AppTheme.textSecondary
                                : AppTheme.textPrimary,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            decoration: widget.task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: AppTheme.textSecondary,
                          ),
                        ),
                        if (widget.task.description != null &&
                            widget.task.description!.isNotEmpty) ...[
                          SizedBox(height: 5.h),
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 220),
                            crossFadeState: _expanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: Text(
                              widget.task.description!,
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12.sp,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            secondChild: Text(
                              widget.task.description!,
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12.sp,
                                height: 1.4,
                              ),
                            ),
                          ),
                          // "Show more / less" toggle
                          if (_hasLongDescription) ...[
                            SizedBox(height: 4.h),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _expanded = !_expanded),
                              child: Text(
                                _expanded ? 'Show less' : 'Show more',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  // Delete button
                  _buildDeleteButton(),
                ],
              ),
            ),

            // ── Bottom status badge ──
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 12.h),
              child: Row(
                children: [
                  // Status badge
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: widget.task.isCompleted
                          ? AppTheme.success.withOpacity(0.15)
                          : AppTheme.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: widget.task.isCompleted
                            ? AppTheme.success.withOpacity(0.3)
                            : AppTheme.primary.withOpacity(0.3),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.task.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 10.sp,
                          color: widget.task.isCompleted
                              ? AppTheme.success
                              : AppTheme.primary,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          widget.task.isCompleted ? 'Completed' : 'Pending',
                          style: TextStyle(
                            color: widget.task.isCompleted
                                ? AppTheme.success
                                : AppTheme.primary,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    return GestureDetector(
      onTap: widget.onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.task.isCompleted ? AppTheme.success : Colors.transparent,
          border: Border.all(
            color: widget.task.isCompleted
                ? AppTheme.success
                : AppTheme.bgCardBorder,
            width: 2,
          ),
          boxShadow: widget.task.isCompleted
              ? [
            BoxShadow(
              color: AppTheme.success.withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 1,
            )
          ]
              : null,
        ),
        child: widget.task.isCompleted
            ? Icon(Icons.check, color: Colors.white, size: 13.sp)
            : null,
      ),
    );
  }

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: widget.onDelete,
      child: Container(
        padding: EdgeInsets.all(7.w),
        decoration: BoxDecoration(
          color: AppTheme.danger.withOpacity(0.10),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: AppTheme.danger,
          size: 17.sp,
        ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: EdgeInsets.only(right: 20.w),
      decoration: BoxDecoration(
        color: AppTheme.danger.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_forever_rounded,
              color: AppTheme.danger, size: 24.sp),
          SizedBox(width: 6.w),
          Text(
            'Delete',
            style: TextStyle(
              color: AppTheme.danger,
              fontWeight: FontWeight.w600,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1B2E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Are you sure you want to delete this task?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    ) ??
        false;
  }
}