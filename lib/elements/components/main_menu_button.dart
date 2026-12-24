import 'package:ehr_application/variables/constants.dart';
import 'package:ehr_application/elements/components/mega_menu.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:popover/popover.dart';

class MainMenuButton extends StatelessWidget {
  final Function(Widget) onNavigate; // Callback for navigation

  const MainMenuButton({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    // Figma Flutter Generator HammenuWidget - INSTANCE
    return IconButton(
      onPressed: () => showPopover(
        context: context,
        bodyBuilder: (context) => Material(
          type: MaterialType.transparency,
          child: MegaMenuScreen(onNavigate: onNavigate),
        ),
        direction: PopoverDirection.bottom,
        width: 900,
        height: 474,
        style: const PopoverStyle(
          transition: PopoverTransition.other,
          transitionDuration: Duration(milliseconds: 200),
          backgroundColor: AppColor.secondaryColor,
          arrowHeight: 8, // Set the height of the arrow
          arrowWidth: 16,
          radius: 20,
          barrierColor: Colors.transparent,
          shadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 50,
              offset: Offset(0, 30),
            ),
          ],
        ),
      ),
      icon: SvgPicture.asset(
        'assets/icons/bars-staggered.svg',
        width: 18,
        height: 18,
        colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
      color: Colors.white,
      tooltip: 'Main Menu',
    );
  }
}
