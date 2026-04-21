import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/category_card.dart';
import '../widgets/add_task_sheet.dart';

// widget class
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

//state class for homepage
class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
// task list is in memory for now, but we can replace with DB or API later
//created some dummy task list
//state variables
  final List<Task> _tasks = [
    Task(
        id: '1',
        title: 'Finish design review',
        category: 'Work',
        priority: 'high'),
    Task(
        id: '2',
        title: 'Buy groceries',
        category: 'Shopping',
        priority: 'medium'),
    Task(
        id: '3',
        title: 'Morning run',
        category: 'Health',
        priority: 'low',
        isDone: true),
    Task(
        id: '4',
        title: 'Read Flutter docs',
        category: 'Personal',
        priority: 'low'),
  ];
// category definitions for the horizontal scroll list
// we can easily add more categories here and they will show up in the UI
  final List<Map<String, dynamic>> _categories = [
    {
      'label': 'All',
      'icon': Icons.grid_view_rounded,
      'color': Color.fromARGB(255, 14, 8, 77)
    },
    {
      'label': 'Work',
      'icon': Icons.work_outline_rounded,
      'color': Color.fromARGB(255, 1, 38, 74)
    },
    {
      'label': 'Personal',
      'icon': Icons.person_outline_rounded,
      'color': Color.fromARGB(255, 81, 88, 4)
    },
    {
      'label': 'Shopping',
      'icon': Icons.shopping_bag_outlined,
      'color': Color(0xFF993C1D)
    },
    {
      'label': 'Health',
      'icon': Icons.favorite_outline_rounded,
      'color': Color.fromARGB(255, 2, 49, 38)
    },
  ];
// returns the list of tasks filtered by the selected category
// if "All" is selected, it returns the full list
//fliter logic is used to show only relevant tasks when a category card is tapped
// this is used to show only relevant tasks when a category card is tapped
// computed getters
  List<Task> get _filteredTasks {
    if (_selectedCategory == 'All') return _tasks;
    return _tasks.where((t) => t.category == _selectedCategory).toList();
  }

  int _countFor(String cat) {
    if (cat == 'All') return _tasks.length;
    return _tasks.where((t) => t.category == cat).length;
  }

//Action method
// opens the bottom sheet for adding a new task or editing an existing one
// if a task is passed, it pre-fills the sheet with the task's details for editing
// after saving, it updates the task list and refreshes the UI
  void _openAddSheet({Task? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddTaskSheet(
        existingTask: task,
        onSave: (saved) {
          setState(() {
            if (task != null) {
              final i = _tasks.indexWhere((t) => t.id == saved.id);
              if (i != -1) _tasks[i] = saved;
            } else {
              _tasks.add(saved);
            }
          });
        },
      ),
    );
  }

// toggles the completion status of a task and updates the UI
// when a task is marked as done or undone, this function is called to update its status and refresh the UI
  void _toggleTask(Task task) {
    setState(() => task.isDone = !task.isDone);
  }

// deletes a task from the list and shows a snackbar with an undo option
// when a task is swiped to delete, this function removes it from the list and shows
  void _deleteTask(Task task) {
    setState(() => _tasks.remove(task));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _tasks.add(task)),
        ),
      ),
    );
  }

//ui screen for homepage
  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((t) => !t.isDone).length;
    final done = _tasks.where((t) => t.isDone).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      endDrawer: _buildDrawer(),

      body: Stack(
        children: [
          //  Full screen background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/.jpeg',
              fit: BoxFit.cover, // fills the whole screen
            ),
          ),

          //  Blur filter over the image
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 18, // horizontal blur strength
                sigmaY: 18, // vertical blur strength
              ),
              // Semi-transparent dark overlay
              // so text stays readable over any image
              child: Container(
                color: Colors.black.withOpacity(0.55),
              ),
            ),
          ),

          //  All  content on top of the blurred background
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Let’s get started!',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Builder(
                        builder: (context) => GestureDetector(
                          onTap: () => Scaffold.of(context).openEndDrawer(),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: const Text(
                              'MV',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress cards
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      _ProgressCard(
                          label: 'Pending',
                          count: pending,
                          color: const Color.fromARGB(255, 240, 240, 244)),
                      const SizedBox(width: 12),
                      _ProgressCard(
                          label: 'Done',
                          count: done,
                          color: const Color.fromARGB(255, 238, 240, 239)),
                      const SizedBox(width: 12),
                      _ProgressCard(
                          label: 'Total',
                          count: _tasks.length,
                          color: const Color.fromARGB(255, 255, 240, 240)),
                    ],
                  ),
                ),

                // Categories label
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color.fromARGB(255, 241, 236, 236),
                    ),
                  ),
                ),

                // Category cards horizontal scroll
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      return CategoryCard(
                        label: cat['label'],
                        taskCount: _countFor(cat['label']),
                        color: cat['color'],
                        icon: cat['icon'],
                        isSelected: _selectedCategory == cat['label'],
                        onTap: () =>
                            setState(() => _selectedCategory = cat['label']),
                      );
                    },
                  ),
                ),

                // Tasks header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedCategory == 'All'
                            ? 'All tasks'
                            : '$_selectedCategory tasks',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${_filteredTasks.length} items',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),

                // Task list
                Expanded(
                  child: _filteredTasks.isEmpty
                      ? const Center(
                          child: Text(
                            'No tasks here yet.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          itemCount: _filteredTasks.length,
                          itemBuilder: (_, i) {
                            final task = _filteredTasks[i];
                            return TaskTile(
                              task: task,
                              onToggle: () => _toggleTask(task),
                              onDelete: () => _deleteTask(task),
                              onEdit: () => _openAddSheet(task: task),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),

      // Floating action button to add new tasks
      // when pressed, it opens the bottom sheet for adding a new task
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddSheet(),
        backgroundColor: Colors.white.withOpacity(0.9),
        child: const Icon(
          Icons.add,
          color: Color(0xFF534AB7),
        ),
      ),
    );
  }

  // Drawer widget that slides from the right with a blurred background
  // it contains user profile info, stats, and navigation options
  Widget _buildDrawer() {
    return Drawer(
      width: 280,
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40.5, sigmaY: 40.5),
          child: Container(
            color: Colors.black.withOpacity(0.55),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile section
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Text(
                            'MV',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mirthavarshine',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'mirtha@email.com',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Divider(color: Colors.white.withOpacity(0.15)),

                  // Stats row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _drawerStat('${_tasks.length}', 'Total'),
                        _drawerStat('${_tasks.where((t) => !t.isDone).length}',
                            'Pending'),
                        _drawerStat(
                            '${_tasks.where((t) => t.isDone).length}', 'Done'),
                      ],
                    ),
                  ),

                  Divider(color: Colors.white.withOpacity(0.15)),

                  // Menu items
                  const SizedBox(height: 8),
                  _drawerItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerItem(
                    icon: Icons.check_circle_outline,
                    label: 'Completed tasks',
                    onTap: () {
                      Navigator.pop(context);
                      // filter to completed
                    },
                  ),
                  _drawerItem(
                    icon: Icons.category_outlined,
                    label: 'Categories',
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerItem(
                    icon: Icons.notifications_outlined,
                    label: 'Reminders',
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerItem(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => Navigator.pop(context),
                  ),

                  const Spacer(),

                  Divider(color: Colors.white.withOpacity(0.15)),

                  // Logout
                  _drawerItem(
                    icon: Icons.logout_outlined,
                    label: 'Log out',
                    color: const Color(0xFFE24B4A),
                    onTap: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

// Small stat column used inside the drawer
  Widget _drawerStat(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 50,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

// Reusable drawer menu row
  Widget _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color, size: 20),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      horizontalTitleGap: 8,
      minLeadingWidth: 20,
    );
  }
}

// Progress card — white glass style to sit over the image
class _ProgressCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _ProgressCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          // Glass blur effect on each card too
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color,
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
