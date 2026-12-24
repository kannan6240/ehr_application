// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class HoverProfileImage extends StatefulWidget {
  const HoverProfileImage({super.key});

  @override
  HoverProfileImageState createState() => HoverProfileImageState();
}

class HoverProfileImageState extends State<HoverProfileImage> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Handle image click action
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) {
          if (!isHovered) {
            setState(() {
              isHovered = true;
            });
          }
        },
        onExit: (_) {
          if (isHovered) {
            setState(() {
              isHovered = false;
            });
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Profile Image
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/user-profile.png'),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    color: Color(0x54000000),
                    offset: Offset(0, 5),
                  ),
                ],
                border: Border.all(color: Colors.white, width: 4),
              ),
            ),
            // Hover Overlay
            AnimatedOpacity(
              duration: Duration(milliseconds: 200),
              opacity: isHovered ? 1.0 : 0.0,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: .6),
                ),
                child: Icon(
                  Icons.upload,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
