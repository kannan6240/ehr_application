// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class SectionDivider extends StatelessWidget {
  final String? sectionTitle;
  const SectionDivider({super.key, required this.sectionTitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              sectionTitle ?? '',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Expanded(
                child: Divider(
              indent: 24,
              endIndent: 12,
            ))
          ],
        ),
        SizedBox(
          height: 24,
        ),
      ],
    );
  }
}
