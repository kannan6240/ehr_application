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
        ? Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.max,
              children: [
                VerticalDivider(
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
                    style: TextStyle(
                      color: Colors.white54,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          )
        : SizedBox();
  }
}
