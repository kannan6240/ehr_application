// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppointmentTypeStyle {
  final String label;
  final Color textColor;
  final Color chipColor;

  const AppointmentTypeStyle({
    required this.label,
    required this.textColor,
    required this.chipColor,
  });
}

class AppointmentInfoChip extends StatelessWidget {
  final String variant;

  const AppointmentInfoChip({
    super.key,
    required this.variant,
  });

  /// Master list of appointment types
  static const Map<String, AppointmentTypeStyle> appointmentTypes = {
    // New Patient
    'NP': AppointmentTypeStyle(
      label: 'NP',
      textColor: Color(0xFF0F8B5F),
      chipColor: Color(0xFFDDF8ED),
    ),

    // Follow Up
    'FUP': AppointmentTypeStyle(
      label: 'FUP',
      textColor: Color(0xFFFF8000),
      chipColor: Color(0xFFFFF3E6),
    ),

    // Telephone
    'TEL': AppointmentTypeStyle(
      label: 'TEL',
      textColor: Color(0xFF5A8CFF),
      chipColor: Color(0xFFDEE8FF),
    ),

    // Initial Evaluation
    'IE': AppointmentTypeStyle(
      label: 'IE',
      textColor: Color(0xFFD456FD),
      chipColor: Color(0xFFF6DDFF),
    ),

    // Workers Compensation
    'WC': AppointmentTypeStyle(
      label: 'WC',
      textColor: Color(0xFFB26A00),
      chipColor: Color(0xFFFFF5DD),
    ),

    // Personal Injury
    'PI': AppointmentTypeStyle(
      label: 'PI',
      textColor: Color(0xFFE53935),
      chipColor: Color(0xFFFFE5E5),
    ),

    // Re-Evaluation
    'RE': AppointmentTypeStyle(
      label: 'RE',
      textColor: Color(0xFF795548),
      chipColor: Color(0xFFF1E7E2),
    ),

    // Consultation
    'CONSULT': AppointmentTypeStyle(
      label: 'CONSULT',
      textColor: Color(0xFF3949AB),
      chipColor: Color(0xFFE8ECFF),
    ),

    // Long version maps to same style
    'FOLLOW UP': AppointmentTypeStyle(
      label: 'FOLLOW UP',
      textColor: Color(0xFFFF8000),
      chipColor: Color(0xFFFFF3E6),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final lookupKey = variant.trim().toUpperCase();

    final style = appointmentTypes[lookupKey] ??
        AppointmentTypeStyle(
          label: variant.trim().isEmpty ? 'N/A' : variant,
          textColor: Colors.grey.shade700,
          chipColor: Colors.grey.shade200,
        );

    return Chip(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      side: BorderSide.none,
      backgroundColor: style.chipColor,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 0,
      ),
      labelPadding: const EdgeInsets.fromLTRB(
        4,
        -4,
        4,
        -4,
      ),
      label: Text(
        style.label,
        style: TextStyle(
          color: style.textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}