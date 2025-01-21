import 'package:flutter/material.dart';

class AppointmentInfoChip extends StatelessWidget {
  final String variant;

  const AppointmentInfoChip({
    super.key,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    // Define styles for each variant
    final styles = {
      'FUP': {
        'labelStyleColor': Color(0xFFFF8000),
        'chipColor': Color(0xFFFFF3E6),
        'labelText': 'FUP',
      },
      'TEL': {
        'labelStyleColor': Color(0xFF5A8CFF),
        'chipColor': Color(0xFFDEE8FF),
        'labelText': 'TEL',
      },
      'IE': {
        'labelStyleColor': Color(0xFFD456FD),
        'chipColor': Color(0xFFF6DDFF),
        'labelText': 'IE',
      },
    };

    // Get the current variant's styles
    final selectedStyle = styles[variant]!;

    return Chip(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      labelStyle: TextStyle(color: selectedStyle['labelStyleColor'] as Color),
      color: WidgetStatePropertyAll(selectedStyle['chipColor'] as Color),
      side: BorderSide(
        style: BorderStyle.none,
      ),
      label: Text(
        selectedStyle['labelText'] as String,
        style: TextStyle(
          fontSize: 12,
        ),
      ),
      visualDensity: VisualDensity.compact,
      labelPadding: EdgeInsets.fromLTRB(4, -4, 4, -4),
      padding: EdgeInsets.symmetric(
        horizontal: 4, vertical: 0,
      ),
    );
  }
}
