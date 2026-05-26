import 'package:flutter/material.dart';

class AdminLayout extends StatelessWidget {
  final Widget child;

  const AdminLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    if (!isDesktop) return child;

    return Center(
      child: SizedBox(width: 960, child: child),
    );
  }
}
