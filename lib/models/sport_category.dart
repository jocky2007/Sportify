import 'package:flutter/material.dart';

/// A data model for one sport category (Football, Cricket, ...).
class SportCategory {
  final String name;
  final IconData icon;

  /// Each sport has its own colour so the cards are easy to tell apart.
  final Color color;

  const SportCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}
