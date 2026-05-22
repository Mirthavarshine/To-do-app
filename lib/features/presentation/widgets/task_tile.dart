import 'dart:ui';
import 'package:flutter/material.dart';
import '../../task/data/models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  Color get _priorityColor {
    switch (task.priority) {
      case 'high':
        return const Color(0xFFE24B4A);
      case 'medium':
        return const Color(0xFFEF9F27);
      default:
        return const Color(0xFF1D9E75);
    }
  }

  Color get _categoryColor {
    switch (task.category) {
      case 'Work':
        return const Color(0xFF185FA5);
      case 'Shopping':
        return const Color(0xFF993C1D);
      case 'Health':
        return const Color(0xFF0F6E56);
      default:
        return const Color(0xFF534AB7);
    }
  }

  IconData get _categoryIcon {
    switch (task.category) {
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Health':
        return Icons.favorite_border_rounded;
      default:
        return Icons.person_outline_rounded;
    }
  }

  String get _priorityLabel {
    switch (task.priority) {
      case 'high':
        return 'High';
      case 'medium':
        return 'Mid';
      default:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      background: _swipeBackground(
        alignment: Alignment.centerLeft,
        color: const Color(0xFFE24B4A).withOpacity(0.15),
        icon: Icons.delete_outline_rounded,
        iconColor: const Color(0xFFE24B4A),
        padding: const EdgeInsets.only(left: 24),
      ),
      secondaryBackground: _swipeBackground(
        alignment: Alignment.centerRight,
        color: const Color(0xFFEF9F27).withOpacity(0.15),
        icon: Icons.edit_outlined,
        iconColor: const Color(0xFFEF9F27),
        padding: const EdgeInsets.only(right: 24),
      ),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) onDelete();
      },
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          onEdit();
          return false;
        }
        return true;
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: task.isDone
                    ? Colors.white.withOpacity(0.03)
                    : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: task.isDone
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.12),
                ),
              ),
              child: Row(
                children: [
                  // ── Checkbox ──
                  GestureDetector(
                    onTap: onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: task.isDone
                            ? const Color(0xFF1D9E75)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: task.isDone
                              ? const Color(0xFF1D9E75)
                              : Colors.white.withOpacity(0.25),
                          width: 1.5,
                        ),
                      ),
                      child: task.isDone
                          ? const Icon(Icons.check_rounded,
                              size: 15, color: Colors.white)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // ── Content ──
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: task.isDone
                                ? Colors.white.withOpacity(0.3)
                                : Colors.white.withOpacity(0.9),
                            decoration:
                                task.isDone ? TextDecoration.lineThrough : null,
                            decorationColor: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        if (task.note.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            task.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.38),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Category chip
                            _MetaChip(
                              icon: _categoryIcon,
                              label: task.category,
                              color: _categoryColor,
                            ),
                            const SizedBox(width: 6),
                            // Priority chip
                            _MetaChip(
                              icon: Icons.flag_outlined,
                              label: _priorityLabel,
                              color: _priorityColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Priority dot ──
                  const SizedBox(width: 8),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _priorityColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _priorityColor.withOpacity(0.6),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeBackground({
    required AlignmentGeometry alignment,
    required Color color,
    required IconData icon,
    required Color iconColor,
    required EdgeInsetsGeometry padding,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        alignment: alignment,
        padding: padding,
        color: color,
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
