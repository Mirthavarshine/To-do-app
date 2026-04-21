import 'package:flutter/material.dart';
import '../models/task.dart';

// widget class for the bottom sheet to add/edit tasks
class AddTaskSheet extends StatefulWidget {
  final Function(Task) onSave;
  final Task? existingTask; // non-null means edit mode

  const AddTaskSheet({super.key, required this.onSave, this.existingTask});
// class for the state of the AddTaskSheet widget
  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

// state class for AddTaskSheet, manages form fields and saving logic
class _AddTaskSheetState extends State<AddTaskSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  late String _category;
  late String _priority;
// predefined categories with their associated colors for selection in the UI
  final List<Map<String, dynamic>> _categories = [
    {'label': 'Personal', 'color': Color(0xFF534AB7)},
    {'label': 'Work', 'color': Color(0xFF185FA5)},
    {'label': 'Shopping', 'color': Color(0xFF993C1D)},
    {'label': 'Health', 'color': Color(0xFF0F6E56)},
  ];
// initialize form fields, pre-filling them if editing an existing task
  @override
  void initState() {
    super.initState();
    // Pre-fill if editing an existing task
    _titleCtrl = TextEditingController(text: widget.existingTask?.title ?? '');
    _noteCtrl = TextEditingController(text: widget.existingTask?.note ?? '');
    _category = widget.existingTask?.category ?? 'Personal';
    _priority = widget.existingTask?.priority ?? 'medium';
  }

// dispose controllers to free resources when the widget is removed from the widget tree
  @override
  void dispose() {
    _titleCtrl.dispose(); // Dispose controllers to free resources
    _noteCtrl.dispose();
    super
        .dispose(); // Always call super.dispose() at the end of the dispose method
  }

// method to save the task, either creating a new one or updating an existing one based on the presence of existingTask
  void _save() {
    if (_titleCtrl.text.trim().isEmpty) return;
    widget.onSave(
      Task(
        id: widget.existingTask?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
        category: _category,
        priority: _priority,
        isDone: widget.existingTask?.isDone ?? false,
      ),
    );
    Navigator.of(context).pop(); // Close the sheet after saving
  }

// helper getter to determine if the sheet is in edit mode based on whether an existing task was passed in
  bool get _isEditing => widget.existingTask != null;
// build method to construct the UI of the bottom sheet, including form fields for task details and save button
  @override
  Widget build(BuildContext context) {
    return Padding(
      // Shift sheet up when keyboard opens
      padding: EdgeInsets.only(
        //edgeInsets defines the padding around the content of the bottom sheet, specifically adjusting for the on-screen keyboard
        bottom: MediaQuery.of(context)
            .viewInsets
            .bottom, //mediaQuery is used to get the current view insets, which includes the area taken up by the keyboard when it's open. This ensures that the bottom sheet content is not obscured by the keyboard and remains accessible to the user.
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Color.fromARGB(255, 220, 230, 228),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              _isEditing ? 'Edit task' : 'New task',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            // Task name field
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Task name',
                hintText: 'e.g. Buy groceries',
              ),
            ),
            const SizedBox(height: 12),

            // Note field
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Add details…',
              ),
            ),
            const SizedBox(height: 20),

            // Category
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color.fromARGB(255, 28, 27, 27),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final selected = _category == cat['label'];
                final color = cat['color'] as Color;
                return GestureDetector(
                  onTap: () => setState(() => _category = cat['label']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? color : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      cat['label'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: selected ? Colors.white : color,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Priority
            const Text(
              'Priority',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color.fromARGB(255, 16, 16, 15),
              ),
            ),
            const SizedBox(height: 4),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'high', label: Text('High')),
                ButtonSegment(value: 'medium', label: Text('Medium')),
                ButtonSegment(value: 'low', label: Text('Low')),
              ],
              selected: {_priority},
              onSelectionChanged: (val) =>
                  setState(() => _priority = val.first),
            ),
            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _titleCtrl.text.trim().isEmpty ? null : _save,
                child: Text(_isEditing ? 'Update task' : 'Save task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
