import 'package:ehr_application/variables/constants.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class YourDRSCheckboxWithText extends StatefulWidget {
  final String labelText;
  final bool? value;
  final ValueChanged<bool>? onChanged;

  const YourDRSCheckboxWithText({
    super.key,
    required this.labelText,
    this.value,
    this.onChanged,
  });

  @override
  YourDRSCheckboxWithTextState createState() => YourDRSCheckboxWithTextState();
}

class YourDRSCheckboxWithTextState extends State<YourDRSCheckboxWithText> {
  bool _internalChecked = false;

  bool get _effectiveValue => widget.value ?? _internalChecked;

  void _handleChanged(bool nextValue) {
    if (widget.value == null) {
      setState(() {
        _internalChecked = nextValue;
      });
    }
    widget.onChanged?.call(nextValue);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _handleChanged(!_effectiveValue),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Row(
          mainAxisSize: MainAxisSize.min,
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
              value: _effectiveValue,
              onChanged: (bool? value) {
                if (value != null) {
                  _handleChanged(value);
                }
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
  final bool? value;
  final ValueChanged<bool>? onChanged;

  const YourDRSCheckboxOnly({
    super.key,
    this.value,
    this.onChanged,
  });

  @override
  YourDRSCheckboxOnlyState createState() => YourDRSCheckboxOnlyState();
}

class YourDRSCheckboxOnlyState extends State<YourDRSCheckboxOnly> {
  bool _internalChecked = false;

  bool get _effectiveValue => widget.value ?? _internalChecked;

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
      side: const BorderSide(
        color: Colors.grey,
        width: 2,
        style: BorderStyle.solid,
      ),
      value: _effectiveValue,
      onChanged: (bool? value) {
        if (value == null) return;
        if (widget.value == null) {
          setState(() {
            _internalChecked = value;
          });
        }
        widget.onChanged?.call(value);
      },
    );
  }
}
