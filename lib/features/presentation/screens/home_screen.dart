import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../task/data/models/task.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import '../widgets/task_tile.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/progress_card.dart';
import '../widgets/empty_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Blurred background image (same asset as onboarding) ──
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Image.asset(
                'assets/images/_ (1).jpeg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          // ── Dark overlay for legibility ──
          Container(
            color: const Color(0xFF0A0A0A).withOpacity(0.72),
          ),
          // ── Content ──
          SafeArea(
            child: BlocBuilder<TaskCubit, TaskState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, state),
                    _buildFilterRow(context, state),
                    const SizedBox(height: 8),
                    _buildSectionLabel(state),
                    Expanded(
                      child: state.filteredTasks.isEmpty
                          ? const EmptyState(
                              title: 'Nothing here',
                              subtitle: 'Tap + to add your first task',
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 100),
                              itemCount: state.filteredTasks.length,
                              itemBuilder: (_, index) {
                                final task = state.filteredTasks[index];
                                return TaskTile(
                                  task: task,
                                  onToggle: () => context
                                      .read<TaskCubit>()
                                      .toggleTask(task),
                                  onDelete: () => context
                                      .read<TaskCubit>()
                                      .deleteTask(task),
                                  onEdit: () => _openSheet(context, task: task),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildHeader(BuildContext context, TaskState state) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 13,
                  letterSpacing: 0.8,
                  color: Color(0xFFD2915A),
                  fontWeight: FontWeight.w500,
                ),
              ),
              _GlassChip(
                label: '${state.pendingCount} pending',
                color: const Color(0xFFEF9F27),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'My Tasks',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          // Progress bar
          _buildProgressBar(state),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProgressBar(TaskState state) {
    final total = state.totalCount;
    final done = state.doneCount;
    final pct = total == 0 ? 0.0 : done / total;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$done of $total tasks done',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                  Text(
                    '${(pct * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD2915A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFD2915A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow(BuildContext context, TaskState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ProgressCard(
            label: 'All',
            count: state.totalCount,
            color: const Color(0xFF8B7CF6),
            isSelected: state.selectedFilter == TaskFilter.all,
            onTap: () => context.read<TaskCubit>().changeFilter(TaskFilter.all),
          ),
          const SizedBox(width: 10),
          ProgressCard(
            label: 'Pending',
            count: state.pendingCount,
            color: const Color(0xFFEF9F27),
            isSelected: state.selectedFilter == TaskFilter.pending,
            onTap: () =>
                context.read<TaskCubit>().changeFilter(TaskFilter.pending),
          ),
          const SizedBox(width: 10),
          ProgressCard(
            label: 'Done',
            count: state.doneCount,
            color: const Color(0xFF1D9E75),
            isSelected: state.selectedFilter == TaskFilter.done,
            onTap: () =>
                context.read<TaskCubit>().changeFilter(TaskFilter.done),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(TaskState state) {
    final label = switch (state.selectedFilter) {
      TaskFilter.all => 'All tasks',
      TaskFilter.pending => 'Pending tasks',
      TaskFilter.done => 'Completed tasks',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600,
          color: Colors.white.withOpacity(0.35),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onTap: () => _openSheet(context),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFD2915A), Color(0xFFEF9F27)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD2915A).withOpacity(0.45),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  void _openSheet(BuildContext context, {Task? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(existingTask: task),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final String label;
  final Color color;
  const _GlassChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
