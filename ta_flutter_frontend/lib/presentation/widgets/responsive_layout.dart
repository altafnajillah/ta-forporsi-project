import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget child;
  final Widget drawer;
  final String title;

  const ResponsiveLayout({
    super.key,
    required this.child,
    required this.drawer,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 800) {
          // Desktop View: Sidebar + Content
          return Scaffold(
            // appBar: AppBar(title: Text(title)),
            body: Row(
              children: [
                SizedBox(width: 250, child: drawer),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: child),
              ],
            ),
          );
        } else {
          // Mobile View: AppBar + Drawer + Content
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            drawer: drawer,
            body: child,
          );
        }
      },
    );
  }
}
