import 'package:ehr_application/variables/constants.dart';
import 'package:flutter/material.dart';

class YourDRSCheckboxWithText extends StatefulWidget {
  final String labelText;

  const YourDRSCheckboxWithText({super.key, required this.labelText});

  @override
  YourDRSCheckboxWithTextState createState() => YourDRSCheckboxWithTextState();
}

class YourDRSCheckboxWithTextState extends State<YourDRSCheckboxWithText> {
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isChecked = !isChecked;
        });
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Row(
          children: [
            Checkbox(
              fillColor: WidgetStateProperty.resolveWith(
                (states) {
                  return states.contains(WidgetState.selected)
                      ? AppColor.primaryColor
                      : Colors.white;
                },
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              side: BorderSide(
                color: AppColor.tertiaryColor,
                width: 2,
                style: BorderStyle.solid,
              ),
              value: isChecked,
              onChanged: (bool? value) {
                setState(() {
                  isChecked = value!;
                });
              },
            ),
            Text(widget.labelText),
          ],
        ),
      ),
    );
  }
}

class YourDRSCheckboxOnly extends StatefulWidget {

  const YourDRSCheckboxOnly({super.key});

  @override
  YourDRSCheckboxOnlyState createState() => YourDRSCheckboxOnlyState();
}

class YourDRSCheckboxOnlyState extends State<YourDRSCheckboxOnly> {
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      fillColor: WidgetStateProperty.resolveWith(
        (states) {
          return states.contains(WidgetState.selected)
              ? Colors.blue
              : Colors.white;
        },
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      side: BorderSide(
        color: Colors.grey,
        width: 2,
        style: BorderStyle.solid,
      ),
      value: isChecked,
      onChanged: (bool? value) {
        setState(() {
          isChecked = value!;
        });
      },
    );
  }
}
