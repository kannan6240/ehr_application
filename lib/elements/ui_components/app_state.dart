// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppState extends InheritedWidget {
  final String title;
  final Function(String) updateTitle;

  const AppState({
    super.key,
    required this.title,
    required this.updateTitle,
    required super.child,
  });

  static AppState? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppState>();
  }

  @override
  bool updateShouldNotify(AppState oldWidget) {
    return title != oldWidget.title;
  }
}
