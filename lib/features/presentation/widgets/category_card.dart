import 'package:flutter/material.dart';

// widget class for the category cards displayed in the horizontal list on the home screen
class CategoryCard extends StatelessWidget {
  final String label;
  final int taskCount;
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
// constructor for the CategoryCard widget, requires all properties to be provided
  const CategoryCard({
    super.key,
    required this.label,
    required this.taskCount,
    required this.color,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });
// build method to render the UI of the category card, changes appearance based on selection state
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : const Color.fromARGB(0, 5, 5, 5),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon box
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color.fromARGB(255, 51, 49, 49).withOpacity(0.25)
                    : color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: isSelected
                    ? const Color.fromARGB(255, 43, 44, 45)
                    : color,
              ),
            ),
            const SizedBox(height: 10),

            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? const Color.fromARGB(255, 111, 99, 99)
                    : Colors.black87,
              ),
            ),
            const SizedBox(height: 2),

            // Task count
            Text(
              '$taskCount tasks',
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? const Color.fromARGB(255, 54, 53, 53).withOpacity(0.75)
                    : const Color.fromARGB(255, 37, 35, 35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
