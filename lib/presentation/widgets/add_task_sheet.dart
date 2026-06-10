// lib/presentation/widgets/add_task_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../controllers/task_controller.dart';

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const AddTaskSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // Slower entry for smoothness, snappier exit for responsiveness
      enterBottomSheetDuration: const Duration(milliseconds: 350),
      exitBottomSheetDuration: const Duration(milliseconds: 250),
    );
  }

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descController  = TextEditingController();
  final _formKey         = GlobalKey<FormState>();
  bool _loading          = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // 1. Smoothly dismiss keyboard before processing to prevent UI jumping
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(milliseconds: 100));

    setState(() => _loading = true);
    HapticFeedback.mediumImpact();

    try {
      // 2. Trim inputs to avoid saving empty spaces
      await Get.find<TaskController>().addTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
      );

      HapticFeedback.lightImpact(); // Success feedback
      if (mounted) Get.back();
    } catch (e) {
      // 3. Graceful error handling
      if (mounted) {
        setState(() => _loading = false);
        Get.snackbar(
          'Error',
          'Failed to add task. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          margin: EdgeInsets.all(16.w),
        );
      }
    }
  }

  // Helper method to keep the build method clean and consistent
  InputDecoration _buildInputDecoration({
    required String labelText,
    required String hintText,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: Icon(icon, color: AppTheme.primary, size: 20.sp),
      filled: true,
      fillColor: AppTheme.textSecondary.withOpacity(0.05), // Subtle modern fill
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppTheme.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red, width: 1.5),
      ),
      labelStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 14.sp),
      hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.6), fontSize: 14.sp),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final bottomSafe    = MediaQuery.of(context).padding.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.only(top: 30,bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          // Subtle shadow to separate sheet from background
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, bottomSafe + 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Visible Drag Handle
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppTheme.textSecondary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Header row
            Row(
              children: [
                Text(
                  'New Task',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _loading ? null : () => Get.back(), // Disable while loading
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),

            SizedBox(height: 16.h),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Title field
                  TextFormField(
                    controller: _titleController,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 15.sp, fontWeight: FontWeight.w500),
                    decoration: _buildInputDecoration(
                      labelText: 'Title',
                      hintText: 'What needs to be done?',
                      icon: Icons.title_rounded,
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Please enter a title'
                        : null,
                  ),

                  SizedBox(height: 16.h),

                  // Description field
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    minLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 15.sp, fontWeight: FontWeight.w500),
                    decoration: _buildInputDecoration(
                      labelText: 'Description (optional)',
                      hintText: 'Add more details...',
                      icon: Icons.notes_rounded,
                    ).copyWith(
                      alignLabelWithHint: true, // Keeps label aligned with multiline text
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Add button
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                        elevation: 2, // Subtle elevation
                        shadowColor: AppTheme.primary.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _loading
                          ? SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        'Add Task',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          letterSpacing: 0.2,
                        ),
                      ),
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
}