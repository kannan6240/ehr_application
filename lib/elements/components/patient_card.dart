import 'dart:ui';

import 'package:ehr_application/elements/ui_components/appointment_info_chip.dart';
import 'package:ehr_application/variables/constants.dart';
import 'package:figma_squircle_updated/figma_squircle.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class PatientCard extends StatelessWidget {
  final int? patientId;
  final String patientName;
  final String providerName;
  final String appointmentTime;
  final String appointmentType;
  final String? appointmentDate;
  final String? caseType;
  final String? currentStatus;
  final List<String> availableStatuses;
  final ValueChanged<String>? onMoveToStatus;
  final bool showProvider;
  final bool showDetails;

  const PatientCard({
    super.key,
    this.patientId,
    this.patientName = '',
    this.providerName = '',
    this.appointmentTime = '',
    this.appointmentType = '',
    this.appointmentDate,
    this.caseType,
    this.currentStatus,
    this.availableStatuses = const [],
    this.onMoveToStatus,
    this.showProvider = true,
    this.showDetails = true,
  });

  // =========================================================
  // FORMAT APPOINTMENT TIME
  // Example:
  // 08:13:00 -> 8:13 AM
  // 14:30:00 -> 2:30 PM
  // =========================================================

  String _formatTime(String value) {
    if (value.trim().isEmpty) {
      return 'No time';
    }

    try {
      final parts = value.split(':');

      if (parts.length < 2) {
        return value;
      }

      var hour = int.tryParse(parts[0]) ?? 0;
      final minute = parts[1];

      final period = hour >= 12 ? 'PM' : 'AM';

      if (hour == 0) {
        hour = 12;
      } else if (hour > 12) {
        hour -= 12;
      }

      return '$hour:$minute $period';
    } catch (_) {
      return value;
    }
  }

  void _openEpisodeActivityStatement() {
    if (patientId == null) {
      debugPrint('No patient ID available for this appointment.');
      return;
    }

    Get.toNamed(
      '/episode_activity_statement',
      parameters: {
        'patient_id': patientId.toString(),
        'from': '/office-dashboard',
      },
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String displayPatientName,
    required String displayProviderName,
    required String displayAppointmentTime,
    required String displayAppointmentType,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(displayPatientName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (patientId != null) Text('Patient ID: $patientId'),
            Text('Provider: $displayProviderName'),
            Text('Type: $displayAppointmentType'),
            Text('Time: $displayAppointmentTime'),
            if (appointmentDate != null && appointmentDate!.isNotEmpty)
              Text('Date: $appointmentDate'),
            if (caseType != null && caseType!.isNotEmpty)
              Text('Case Type: $caseType'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _openEpisodeActivityStatement();
            },
            child: const Text('Open EAS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Safe display values
    final displayPatientName =
        patientName.trim().isNotEmpty ? patientName.trim() : 'Unknown Patient';

    final displayProviderName =
        providerName.trim().isNotEmpty ? providerName.trim() : 'No Provider';

    final displayAppointmentType =
        appointmentType.trim().isNotEmpty ? appointmentType.trim() : 'N/A';

    final displayAppointmentTime = _formatTime(
      appointmentTime,
    );

    final moveTargets = availableStatuses
        .where(
          (s) =>
              s.trim().toLowerCase() !=
              (currentStatus ?? '').trim().toLowerCase(),
        )
        .toList();

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.black12,
        ),
        color: Colors.white,
        borderRadius: SmoothBorderRadius.all(
          SmoothRadius(
            cornerRadius: 8,
            cornerSmoothing: .6,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // =================================================
          // CARD INFORMATION
          // =================================================

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =============================================
                // APPOINTMENT TYPE + MENU
                // =============================================

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showDetails)
                      AppointmentInfoChip(
                        variant: displayAppointmentType,
                      )
                    else
                      const SizedBox.shrink(),
                    _FrostedCardMenuButton(
                      moveTargets:
                          onMoveToStatus != null ? moveTargets : const [],
                      onViewDetails: () => _showInfoDialog(
                        context,
                        displayPatientName: displayPatientName,
                        displayProviderName: displayProviderName,
                        displayAppointmentTime: displayAppointmentTime,
                        displayAppointmentType: displayAppointmentType,
                      ),
                      onOpenEas: _openEpisodeActivityStatement,
                      onMoveToStatus: onMoveToStatus,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 4,
                ),

                // =============================================
                // PATIENT NAME
                // =============================================

                SizedBox(
                  width: double.infinity,
                  child: Text(
                    displayPatientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (showProvider || showDetails) ...[
                  const SizedBox(
                    height: 12,
                  ),

                  // =============================================
                  // PROVIDER + APPOINTMENT TIME
                  // =============================================

                  Row(
                    children: [
                      if (showProvider)
                        Expanded(
                          child: Text(
                            displayProviderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (showDetails) ...[
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          displayAppointmentTime,
                          style: const TextStyle(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],

                const SizedBox(
                  height: 8,
                ),
              ],
            ),
          ),

          const Divider(
            color: AppColor.uiLightGrey,
            thickness: 1,
            height: 1,
          ),

          // =================================================
          // CARD ACTION BUTTONS
          // =================================================

          Row(
            children: [
              // MESSAGE
              Expanded(
                child: IconButton(
                  tooltip: 'Send message',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Messaging $displayPatientName...'),
                      ),
                    );
                  },
                  icon: const Icon(
                    IconsaxPlusLinear.sms_tracking,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // WEB / PORTAL
              Expanded(
                child: IconButton(
                  tooltip: 'Patient portal',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Patient portal status for $displayPatientName',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    IconsaxPlusLinear.global,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // PATIENT INFO
              Expanded(
                child: IconButton(
                  tooltip: 'Appointment info',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: () => _showInfoDialog(
                    context,
                    displayPatientName: displayPatientName,
                    displayProviderName: displayProviderName,
                    displayAppointmentTime: displayAppointmentTime,
                    displayAppointmentType: displayAppointmentType,
                  ),
                  icon: const Icon(
                    IconsaxPlusLinear.info_circle,
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 40,
                color: AppColor.uiLightGrey,
              ),

              // OPEN APPOINTMENT
              Expanded(
                child: IconButton(
                  tooltip: 'Open Episode Activity Statement',
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                          Radius.zero,
                        ),
                      ),
                    ),
                  ),
                  iconSize: 20,
                  onPressed: _openEpisodeActivityStatement,
                  icon: const Icon(
                    IconsaxPlusLinear.arrow_right,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FrostedCardMenuButton extends StatelessWidget {
  final List<String> moveTargets;
  final VoidCallback onViewDetails;
  final VoidCallback onOpenEas;
  final ValueChanged<String>? onMoveToStatus;

  const _FrostedCardMenuButton({
    required this.moveTargets,
    required this.onViewDetails,
    required this.onOpenEas,
    required this.onMoveToStatus,
  });

  void _openMenu(BuildContext context) {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) return;

    final topLeft = renderBox.localToGlobal(Offset.zero);
    final buttonRect = topLeft & renderBox.size;

    Navigator.of(context, rootNavigator: true).push(
      _FrostedCardMenuRoute(
        buttonRect: buttonRect,
        moveTargets: moveTargets,
        onViewDetails: onViewDetails,
        onOpenEas: onOpenEas,
        onMoveToStatus: onMoveToStatus,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color.fromRGBO(219, 219, 219, 0.14),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openMenu(context),
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            Icons.more_vert,
            size: 20,
            color: AppColor.menuIconColor,
          ),
        ),
      ),
    );
  }
}

class _FrostedCardMenuRoute extends PopupRoute<void> {
  final Rect buttonRect;
  final List<String> moveTargets;
  final VoidCallback onViewDetails;
  final VoidCallback onOpenEas;
  final ValueChanged<String>? onMoveToStatus;

  _FrostedCardMenuRoute({
    required this.buttonRect,
    required this.moveTargets,
    required this.onViewDetails,
    required this.onOpenEas,
    required this.onMoveToStatus,
  });

  @override
  Color? get barrierColor => Colors.transparent;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => 'Dismiss menu';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 140);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: _FrostedCardMenuOverlay(
        buttonRect: buttonRect,
        moveTargets: moveTargets,
        onViewDetails: onViewDetails,
        onOpenEas: onOpenEas,
        onMoveToStatus: onMoveToStatus,
        onClose: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _FrostedCardMenuOverlay extends StatefulWidget {
  final Rect buttonRect;
  final List<String> moveTargets;
  final VoidCallback onViewDetails;
  final VoidCallback onOpenEas;
  final ValueChanged<String>? onMoveToStatus;
  final VoidCallback onClose;

  const _FrostedCardMenuOverlay({
    required this.buttonRect,
    required this.moveTargets,
    required this.onViewDetails,
    required this.onOpenEas,
    required this.onMoveToStatus,
    required this.onClose,
  });

  @override
  State<_FrostedCardMenuOverlay> createState() =>
      _FrostedCardMenuOverlayState();
}

class _FrostedCardMenuOverlayState extends State<_FrostedCardMenuOverlay> {
  bool _showMoveSubmenu = false;

  Widget _buildFrostedPanel({
    required double width,
    required List<Widget> children,
  }) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color.fromARGB(172, 243, 243, 243),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color.fromARGB(217, 254, 254, 254),
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    const double menuWidth = 230;
    const double submenuWidth = 230;
    const double margin = 12;

    final int mainCount = widget.moveTargets.isNotEmpty ? 3 : 2;
    final double estimatedMainHeight = mainCount * 42 + 18;
    final double estimatedSubHeight = widget.moveTargets.length * 42 + 18;

    double mainLeft = widget.buttonRect.right - menuWidth;
    if (mainLeft < margin) mainLeft = widget.buttonRect.left;
    if (mainLeft + menuWidth > screen.width - margin) {
      mainLeft = screen.width - menuWidth - margin;
    }

    double mainTop = widget.buttonRect.bottom + 4;
    if (mainTop + estimatedMainHeight > screen.height - margin) {
      mainTop = (widget.buttonRect.top - estimatedMainHeight - 4)
          .clamp(margin, screen.height - estimatedMainHeight - margin);
    }

    double subLeft = mainLeft + menuWidth + 8;
    if (subLeft + submenuWidth > screen.width - margin) {
      subLeft = (mainLeft - submenuWidth - 8).clamp(margin, screen.width - submenuWidth - margin);
    }

    double subTop = mainTop + (mainCount - 1) * 40;
    if (subTop + estimatedSubHeight > screen.height - margin) {
      subTop = (screen.height - estimatedSubHeight - margin)
          .clamp(margin, screen.height - estimatedSubHeight - margin);
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.onClose,
            ),
          ),
          Positioned(
            left: mainLeft,
            top: mainTop,
            child: _buildFrostedPanel(
              width: menuWidth,
              children: [
                _FrostedMenuItem(
                  icon: IconsaxPlusLinear.info_circle,
                  label: 'View Details',
                  onHoverChanged: (hovering) {
                    if (hovering && _showMoveSubmenu) {
                      setState(() => _showMoveSubmenu = false);
                    }
                  },
                  onTap: () {
                    widget.onClose();
                    widget.onViewDetails();
                  },
                ),
                _FrostedMenuItem(
                  icon: Icons.open_in_new,
                  label: 'Open EAS',
                  onHoverChanged: (hovering) {
                    if (hovering && _showMoveSubmenu) {
                      setState(() => _showMoveSubmenu = false);
                    }
                  },
                  onTap: () {
                    widget.onClose();
                    widget.onOpenEas();
                  },
                ),
                if (widget.moveTargets.isNotEmpty)
                  _FrostedMenuItem(
                    icon: IconsaxPlusLinear.arrow_swap_horizontal,
                    label: 'Move to',
                    trailingIcon: Icons.chevron_right,
                    isActive: _showMoveSubmenu,
                    onHoverChanged: (hovering) {
                      if (hovering && !_showMoveSubmenu) {
                        setState(() => _showMoveSubmenu = true);
                      }
                    },
                    onTap: () {
                      setState(() => _showMoveSubmenu = !_showMoveSubmenu);
                    },
                  ),
              ],
            ),
          ),
          if (_showMoveSubmenu && widget.moveTargets.isNotEmpty)
            Positioned(
              left: subLeft,
              top: subTop,
              child: _buildFrostedPanel(
                width: submenuWidth,
                children: widget.moveTargets
                    .map(
                      (status) => _FrostedMenuItem(
                        label: status,
                        onTap: () {
                          widget.onClose();
                          widget.onMoveToStatus?.call(status);
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _FrostedMenuItem extends StatefulWidget {
  final IconData? icon;
  final IconData? trailingIcon;
  final String label;
  final bool isActive;
  final ValueChanged<bool>? onHoverChanged;
  final VoidCallback onTap;

  const _FrostedMenuItem({
    this.icon,
    this.trailingIcon,
    required this.label,
    this.isActive = false,
    this.onHoverChanged,
    required this.onTap,
  });

  @override
  State<_FrostedMenuItem> createState() => _FrostedMenuItemState();
}

class _FrostedMenuItemState extends State<_FrostedMenuItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _isHovered || widget.isActive;
    final fgColor = highlighted ? Colors.white : AppColor.textColorDark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_isHovered) setState(() => _isHovered = true);
        widget.onHoverChanged?.call(true);
      },
      onExit: (_) {
        if (_isHovered) setState(() => _isHovered = false);
        widget.onHoverChanged?.call(false);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: highlighted ? AppColor.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 16, color: fgColor),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: fgColor,
                  ),
                ),
              ),
              if (widget.trailingIcon != null)
                Icon(widget.trailingIcon, size: 18, color: fgColor),
            ],
          ),
        ),
      ),
    );
  }
}
