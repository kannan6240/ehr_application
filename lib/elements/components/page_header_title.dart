import 'package:ehr_application/elements/ui_components/app_state.dart';
import 'package:flutter/material.dart';

class PageHeaderTitle extends StatefulWidget {
  const PageHeaderTitle({super.key});
  @override
  State<PageHeaderTitle> createState() => _PageHeaderTitleState();
}

class _PageHeaderTitleState extends State<PageHeaderTitle> {
  @override
  Widget build(BuildContext context) {
    final title = AppState.of(context)?.title ?? '';

    return title.isNotEmpty
        ? SizedBox(
          width: 400,
          child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                SizedBox(width: 20),
                VerticalDivider(
                  color: Colors.white54,
                  thickness: 1,
                  width: 20,
                  indent: 16,
                  endIndent: 16,
                ),
                SizedBox(width: 20),
                Text(
                  title,
                  style: TextStyle(color: Colors.white54),
                ),
              ],
            ),
        )
        : SizedBox(
            width: 400,
          );
  }
}
