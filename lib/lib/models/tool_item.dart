import 'package:flutter/material.dart';

class ToolItem {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  final Widget Function(BuildContext)? builder;

  const ToolItem({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    this.builder,
  });
}
