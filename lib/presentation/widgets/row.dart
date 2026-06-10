// lib/presentation/widgets/stats_row.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';
import 'card.dart';

class StatsRow extends StatelessWidget {
  final int total;
  final int completed;
  final int pending;

  const StatsRow({
    super.key,
    required this.total,
    required this.completed,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total',
            value: total,
            icon: Icons.list_alt_rounded,
            color: AppTheme.primary,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _StatCard(
            label: 'Done',
            value: completed,
            icon: Icons.check_circle_outline_rounded,
            color: AppTheme.success,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _StatCard(
            label: 'Pending',
            value: pending,
            icon: Icons.pending_actions_rounded,
            color: AppTheme.gradient2,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: color.withOpacity(0.3),
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22.sp),
          SizedBox(height: 6.h),
          Text(
            value.toString(),
            style: TextStyle(
              color: color,
              fontSize: 22.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}