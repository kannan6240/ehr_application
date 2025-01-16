import 'package:flutter/material.dart';

class AppState extends InheritedWidget {
  final String title;
  final Function(String) updateTitle;

  const AppState({
    Key? key,
    required this.title,
    required this.updateTitle,
    required Widget child,
  }) : super(key: key, child: child);

  static AppState? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppState>();
  }

  @override
  bool updateShouldNotify(AppState oldWidget) {
    return title != oldWidget.title;
  }
}
