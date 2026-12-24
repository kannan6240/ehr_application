import 'package:ehr_application/elements/ui_components/app_state.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class PageHeaderTitle extends StatelessWidget {
  const PageHeaderTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final title = AppState.of(context)?.title ?? '';

    if (title.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const VerticalDivider(
          color: Colors.white54,
          thickness: 1,
          width: 32,
          indent: 16,
          endIndent: 16,
        ),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white54,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
