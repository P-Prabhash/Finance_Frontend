import 'package:flutter/material.dart';
import 'web_layout.dart';

class TabletLayout extends StatelessWidget {
  final String title;
  final String currentRoute;
  final Widget child;

  const TabletLayout({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return WebLayout(
      title: title,
      currentRoute: currentRoute,
      child: child,
    );
  }
}
