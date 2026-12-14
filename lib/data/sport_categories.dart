import 'package:flutter/material.dart';

import '../models/sport_category.dart';

/// The six sport categories shown in the app.
/// The `name` values must match the `category` field of each VideoModel.
const List<SportCategory> sportCategories = [
  SportCategory(
    name: 'Football',
    icon: Icons.sports_soccer,
    color: Color(0xFF00E676),
  ),
  SportCategory(
    name: 'Basketball',
    icon: Icons.sports_basketball,
    color: Color(0xFFFF9100),
  ),
  SportCategory(
    name: 'Cricket',
    icon: Icons.sports_cricket,
    color: Color(0xFF00B4FF),
  ),
  SportCategory(
    name: 'Tennis',
    icon: Icons.sports_tennis,
    color: Color(0xFFC6FF00),
  ),
  SportCategory(
    name: 'Formula 1',
    icon: Icons.sports_motorsports,
    color: Color(0xFFFF1744),
  ),
  SportCategory(
    name: 'UFC',
    icon: Icons.sports_mma,
    color: Color(0xFFD500F9),
  ),
];

/// A special "All" option used on the Home screen to show every video.
const SportCategory allCategory = SportCategory(
  name: 'All',
  icon: Icons.apps_rounded,
  color: Color(0xFF00E676),
);

/// Finds the SportCategory for a name, e.g. 'Cricket'.
/// Returns [allCategory] if the name is not found, so the app never crashes.
SportCategory categoryByName(String name) {
  for (final SportCategory category in sportCategories) {
    if (category.name == name) {
      return category;
    }
  }
  return allCategory;
}
