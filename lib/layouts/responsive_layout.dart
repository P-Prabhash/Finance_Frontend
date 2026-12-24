import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget body;
  final String title;
  final String currentRoute;

  const ResponsiveLayout({
    super.key,
    required this.body,
    required this.title,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return body;
  }
}
