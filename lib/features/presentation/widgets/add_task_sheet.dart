import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../task/data/models/task.dart';
import '../cubit/task_cubit.dart';

class AddTaskSheet extends StatefulWidget {
  final Task? existingTask;

  const AddTaskSheet({super.key, this.existingTask});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  late String _category;
  late String _priority;

  static const _categories = [
    {
      'label': 'Personal',
      'color': Color(0xFF534AB7),
      'icon': Icons.person_outline_rounded
    },
    {
      'label': 'Work',
      'color': Color(0xFF185FA5),
      'icon': Icons.work_outline_rounded
    },
    {
      'label': 'Shopping',
      'color': Color(0xFF993C1D),
      'icon': Icons.shopping_bag_outlined
    },
    {
      'label': 'Health',
      'color': Color(0xFF0F6E56),
      'icon': Icons.favorite_border_rounded
    },
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existingTask?.title ?? '');
    _noteCtrl = TextEditingController(text: widget.existingTask?.note ?? '');
    _category = widget.existingTask?.category ?? 'Personal';
    _priority = widget.existingTask?.priority ?? 'medium';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) return;
    final task = Task(
      id: widget.existingTask?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      category: _category,
      priority: _priority,
      isDone: widget.existingTask?.isDone ?? false,
    );
    if (widget.existingTask != null) {
      context.read<TaskCubit>().updateTask(task);
    } else {
      context.read<TaskCubit>().addTask(task);
    }
    Navigator.of(context).pop();
  }

  bool get _isEditing => widget.existingTask != null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            decoration: BoxDecoration(
              color: const Color(0xFF111111).withOpacity(0.88),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFD2915A), Color(0xFFEF9F27)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _isEditing ? Icons.edit_rounded : Icons.add_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isEditing ? 'Edit Task' : 'New Task',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Title field
                _GlassField(
                  controller: _titleCtrl,
                  label: 'Task name',
                  hint: 'e.g. Buy groceries',
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),

                // Note field
                _GlassField(
                  controller: _noteCtrl,
                  label: 'Note (optional)',
                  hint: 'Add details…',
                  maxLines: 2,
                ),
                const SizedBox(height: 22),

                // Category
                _SectionLabel(label: 'Category'),
                const SizedBox(height: 10),
                Row(
                  children: _categories.map((cat) {
                    final label = cat['label'] as String;
                    final color = cat['color'] as Color;
                    final icon = cat['icon'] as IconData;
                    final selected = _category == label;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _category = label),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? color.withOpacity(0.25)
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? color.withOpacity(0.7)
                                  : Colors.white.withOpacity(0.08),
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(icon,
                                  size: 18,
                                  color: selected
                                      ? color
                                      : Colors.white.withOpacity(0.35)),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? color
                                      : Colors.white.withOpacity(0.35),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 22),

                // Priority
                _SectionLabel(label: 'Priority'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _PriorityBtn(
                      value: 'high',
                      label: '🔴  High',
                      color: const Color(0xFFE24B4A),
                      isSelected: _priority == 'high',
                      onTap: () => setState(() => _priority = 'high'),
                    ),
                    const SizedBox(width: 8),
                    _PriorityBtn(
                      value: 'medium',
                      label: '🟡  Medium',
                      color: const Color(0xFFEF9F27),
                      isSelected: _priority == 'medium',
                      onTap: () => setState(() => _priority = 'medium'),
                    ),
                    const SizedBox(width: 8),
                    _PriorityBtn(
                      value: 'low',
                      label: '🟢  Low',
                      color: const Color(0xFF1D9E75),
                      isSelected: _priority == 'low',
                      onTap: () => setState(() => _priority = 'low'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Save button
                GestureDetector(
                  onTap: _titleCtrl.text.trim().isEmpty ? null : _save,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: _titleCtrl.text.trim().isEmpty
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFFD2915A), Color(0xFFEF9F27)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                      color: _titleCtrl.text.trim().isEmpty
                          ? Colors.white.withOpacity(0.06)
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _titleCtrl.text.trim().isEmpty
                          ? []
                          : [
                              BoxShadow(
                                color:
                                    const Color(0xFFD2915A).withOpacity(0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    child: Text(
                      _isEditing ? 'Update Task' : 'Save Task',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _titleCtrl.text.trim().isEmpty
                            ? Colors.white.withOpacity(0.2)
                            : Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool autofocus;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _GlassField({
    required this.controller,
    required this.label,
    required this.hint,
    this.autofocus = false,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        maxLines: maxLines,
        onChanged: onChanged,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 14, color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.4),
          ),
          hintStyle: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.2),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
        color: Colors.white.withOpacity(0.35),
      ),
    );
  }
}

class _PriorityBtn extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriorityBtn({
    required this.value,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withOpacity(0.2)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? color.withOpacity(0.6)
                  : Colors.white.withOpacity(0.08),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? color : Colors.white.withOpacity(0.35),
            ),
          ),
        ),
      ),
    );
  }
}
