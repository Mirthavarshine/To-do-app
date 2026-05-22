import 'package:flutter/material.dart';

import 'task_colors.dart';

class TaskHelpers {

  static Color getCategoryColor(
    String category,
  ) {
    switch (category) {

      case 'Work':
        return TaskColors.work;

      case 'Shopping':
        return TaskColors.shopping;

      case 'Health':
        return TaskColors.health;

      default:
        return TaskColors.personal;
    }
  }

  static Color getPriorityColor(
    String priority,
  ) {
    switch (priority) {

      case 'high':
        return TaskColors.high;

      case 'medium':
        return TaskColors.medium;

      default:
        return TaskColors.low;
    }
  }
}