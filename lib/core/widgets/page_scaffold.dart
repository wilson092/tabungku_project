import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class PageScaffold extends StatelessWidget {
  const PageScaffold(
      {super.key,
      required this.title,
      required this.child,
      this.floatingActionButton,
      this.actions});
  final String title;
  final Widget child;
  final Widget? floatingActionButton;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: actions),
        floatingActionButton: floatingActionButton,
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                child: child)),
      );
}
