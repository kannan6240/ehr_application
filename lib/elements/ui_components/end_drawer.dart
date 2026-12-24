// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class EndDrawer extends StatelessWidget {
  const EndDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width.clamp(280.0, 380.0),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              "Notifications",
              style: TextStyle(
                fontSize: 20,
              ),
            ),
            Divider(
              indent: 10,
              thickness: 1,
            )
          ],
        ),
      ),
    );
  }
}
