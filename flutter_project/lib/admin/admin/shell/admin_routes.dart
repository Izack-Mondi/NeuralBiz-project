import 'package:flutter/material.dart';

enum AdminSection {
  dashboard('Dashboard', Icons.dashboard_outlined),
  users('Users', Icons.people_outlined),
  content('Content', Icons.inventory_2_outlined),
  reports('Reports', Icons.flag_outlined),
  network('Network', Icons.hub_outlined),
  settings('Settings', Icons.settings_outlined);

  const AdminSection(this.label, this.icon);

  final String label;
  final IconData icon;

  bool get isAvailable => this == AdminSection.dashboard;
}
